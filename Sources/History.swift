import Foundation
import IOKit

struct Record {
    let date:Date
    let path:String
    let number:UInt64
    let added:Bool
    var keys:[String] = []
}

func propertyData(_ source:Source) -> Data? {
    if case .saved(let data) = source { return data }
    guard case .live(let h) = source else { return nil }
    var dict:Unmanaged<CFMutableDictionary>?
    guard IORegistryEntryCreateCFProperties(h.value,&dict,kCFAllocatorDefault,0) == KERN_SUCCESS,
          let raw = dict?.takeRetainedValue() else { return nil }
    return try? PropertyListSerialization.data(fromPropertyList:raw,format:.binary,options:0)
}

struct History {
    var previous:Entry?
    var events = [Record]()
    mutating func update(_ node:Entry, now:Date = Date()) -> Entry {
        let baseline = previous
        func merge(_ current:Entry?,_ old:Entry?) -> Entry {
            var result = current ?? old!
            result.changed = []
            result.inserted = false
            if let current {
                result.removed = nil
                if let data = propertyData(current.ref) { result.ref = .saved(data) }
                else if let old { result.ref = old.ref }
                if baseline != nil && (old == nil || old?.removed != nil) {
                    result.inserted = true
                    events.append(Record(date:now,path:result.path,number:result.number,added:true))
                } else if let old, case .saved(let a) = old.ref, case .saved(let b) = result.ref {
                    result.changed = changedProperties(a,b)
                    if !result.changed.isEmpty {
                        events.append(Record(date:now,path:result.path,number:result.number,added:false,keys:result.changed.sorted()))
                    }
                }
            } else if result.removed == nil {
                result.removed = now
                result.inserted = false
                events.append(Record(date:now,path:result.path,number:result.number,added:false))
            }
            let prior = old?.children ?? []
            let fresh = current?.children ?? []
            let known = Dictionary(prior.map { ($0.id,$0) },uniquingKeysWith:{ a,_ in a })
            let ids = Set(fresh.map(\.id))
            result.children = fresh.map { merge($0,known[$0.id]) }
            for child in prior where !ids.contains(child.id) {
                result.children.append(merge(nil,child))
            }
            return result
        }
        let root = merge(node,baseline)
        previous = root
        return root
    }
    mutating func clear() {
        previous = previous?.pruned(reset:true)
        events.removeAll()
    }
}
extension Entry {
    func pruned(reset:Bool = false) -> Entry {
        var copy = self
        if reset { copy.inserted = false; copy.changed = [] }
        copy.children = children.filter { $0.removed == nil }.map { $0.pruned(reset:reset) }
        return copy
    }
}

struct AuditLog {
    let plane:String
    let start:Date
    let duration:Int
    var usbTrace:USBTrace? = nil
    var seen = [String:Date]()
    var rows = [String]()
    var samples = 0
    var failures = 0
    mutating func sample(_ entries:[Entry],at time:Date) {
        let clock = ISO8601DateFormatter()
        usbTrace?.sample(entries,time:time)
        for e in entries {
            if e.removed == nil {
                if seen[e.id] == nil { seen[e.id] = time }
            } else if let since = seen.removeValue(forKey:e.id) {
                let elapsed = max(0,Int(time.timeIntervalSince(since)))
                let path = e.path.components(separatedBy:.controlCharacters).joined(separator:" ")
                rows.append([clock.string(from:time),String(elapsed),String(e.number,radix:16),path].joined(separator:"\t"))
            }
        }
        samples += 1
    }
    func report(end:Date,labels:[String]) -> String {
        let clock = ISO8601DateFormatter()
        if let trace = usbTrace {
            let title = "IOViewExplorer · IOUSB · "+labels[0]+" · "+trace.label
            let stats = labels[4]+" "+String(samples)+" · "+labels[5]+" "+String(failures)
            return ([title,clock.string(from:start)+" — "+clock.string(from:end),stats,
                "= "+clock.string(from:start)+"   + USB   − USB   ~ Δ",labels[6]+"\tΔ\tHS/SS\tUSB\t"+USBTrace.columns] + trace.lines).joined(separator:"\n")+"\n"
        }
        return (["IOViewExplorer · "+plane+" · "+labels[0],clock.string(from:start)+" — "+clock.string(from:end),
                 labels[3]+" \(rows.count) · "+labels[4]+" \(samples) · "+labels[5]+" \(failures)","",labels[6]+"\t"+labels[7]+" (s)\tID (hex)\t"+labels[8]]+rows).joined(separator:"\n")+"\n"
    }
}

let auditLabels = [
"Timed audit|Stop and save|Duration|Terminated|Samples|Read failures|Detected (UTC)|Observed|Path",
"Auditoría temporizada|Detener y guardar|Duración|Bajas|Lecturas|Fallos de lectura|Detección (UTC)|Tiempo observado|Ruta",
"Audit minuté|Arrêter et enregistrer|Durée|Retraits|Lectures|Erreurs|Détection (UTC)|Temps observé|Chemin",
"Audit a tempo|Ferma e salva|Durata|Rimozioni|Letture|Errori|Rilevamento (UTC)|Tempo osservato|Percorso",
"Zeitprüfung|Stoppen und sichern|Dauer|Entfernt|Messungen|Lesefehler|Erkannt (UTC)|Beobachtet|Pfad",
"Auditoria temporizada|Parar e salvar|Duração|Remoções|Leituras|Erros|Deteção (UTC)|Tempo observado|Caminho"
].map { $0.components(separatedBy:"|") }

let modifiedLabels = ["Modified","Modificado","Modifié","Modificato","Geändert","Modificado"]

func changedProperties(_ old:Data,_ new:Data) -> Set<String> {
    guard old != new,
          let a = try? PropertyListSerialization.propertyList(from:old,format:nil) as? [String:Any],
          let b = try? PropertyListSerialization.propertyList(from:new,format:nil) as? [String:Any] else { return [] }
    var changes = Set<String>()
    func compare(_ left:Any?,_ right:Any?,_ path:String) {
        let prefix = path.isEmpty ? "" : path+"/"
        let count = changes.count
        if let l = left as? [String:Any],let r = right as? [String:Any] {
            for key in Set(l.keys).union(r.keys) {
                let escaped = key.replacingOccurrences(of:"~",with:"~0").replacingOccurrences(of:"/",with:"~1")
                compare(l[key],r[key],prefix+escaped)
            }
        } else if let l = left as? [Any],let r = right as? [Any] {
            for i in 0..<max(l.count,r.count) {
                compare(i<l.count ? l[i] : nil,i<r.count ? r[i] : nil,prefix+"[\(i)]")
            }
        } else if let l = left as? NSObject,let r = right as? NSObject,CFGetTypeID(l) == CFGetTypeID(r),l.isEqual(r) {
            return
        } else { changes.insert(path) }
        if !path.isEmpty && count != changes.count { changes.insert(path) }
    }
    compare(a,b,"")
    return changes
}

struct USBTrace {
    var label = ""
    var last = [String:String]()
    var lines = [String]()
    var started = false
    static let columns = "locationID\tVID\tPID\tPortNum\tDevice Speed (code)\tbcdUSB"
    static func row(_ node:Entry) -> String? {
        guard node.depth > 0, let data = propertyData(node.ref),
              let p = try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:Any],
              p["locationID"] != nil || p["idVendor"] != nil || p["PortNum"] != nil else { return nil }
        return ["locationID","idVendor","idProduct","PortNum","Device Speed","bcdUSB"].enumerated().map { i,key in
            guard let n = p[key] as? NSNumber else { return "—" }
            return String(format:i == 0 ? "0x%08X" : (i == 3 || i == 4 ? "%u" : "0x%04X"),n.uint32Value)
        }.joined(separator:"\t")
    }
    static func physicalPort(_ node:Entry)->String {
        guard case .live(let h)=node.ref else {return "—"}
        var current=h.value
        IOObjectRetain(current)
        defer {IOObjectRelease(current)}
        for _ in 0..<24 {
            var name=[CChar](repeating:0,count:128)
            if IORegistryEntryGetNameInPlane(current,"IOService",&name)==KERN_SUCCESS {
                let key=String(cString:name).components(separatedBy:"@")[0]
                if (key.hasPrefix("HS") || key.hasPrefix("SS")) && key.count>2 && key.dropFirst(2).allSatisfy({$0.isNumber}) {return key}
            }
            var parent:io_registry_entry_t=0
            guard IORegistryEntryGetParentEntry(current,"IOService",&parent)==KERN_SUCCESS else {break}
            IOObjectRelease(current)
            current=parent
        }
        return "—"
    }
    mutating func sample(_ entries:[Entry],time:Date) {
        let stamp = ISO8601DateFormatter().string(from:time)
        var current = [String:String]()
        for e in entries where e.removed == nil {
            if let value = Self.row(e) {
                let name=e.name.components(separatedBy:.controlCharacters).joined(separator:" ")
                current[e.id] = [Self.physicalPort(e),name,value].joined(separator:"\t")
            }
            else { current[e.id] = last[e.id] }
        }
        for id in last.keys.sorted() where current[id] == nil {
            lines.append(stamp+"\t−\t"+(last[id] ?? ""))
        }
        for id in current.keys.sorted() where last[id] != current[id] {
            let mark = !started ? "=" : (last[id] == nil ? "+" : "~")
            lines.append(stamp+"\t"+mark+"\t"+(current[id] ?? ""))
        }
        last = current
        started = true
    }
}
