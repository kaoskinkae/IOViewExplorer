import Foundation
import IOKit

enum HardwareAudit {
    typealias Map = [String:Any]
    static func sys(_ key:String)->String {
        var count = 0
        guard sysctlbyname(key,nil,&count,nil,0)==0,count>0 else { return "" }
        var bytes = [CChar](repeating:0,count:count)
        guard sysctlbyname(key,&bytes,&count,nil,0)==0 else { return "" }
        return String(cString:bytes)
    }
    static let cpu = sys("machdep.cpu.brand_string")
    static func label(_ brand:String,arm:Bool)->String {
        if brand.contains("Intel") { return "Intel" }
        if brand.contains("AMD") { return "AMD" }
        if brand.hasPrefix("Apple ") { return brand.components(separatedBy:CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator:"-")+"-ARM64" }
        return arm ? "ARM64" : "x86_64"
    }
    static var platform:String {
        var arm:Int32 = 0
        var size = MemoryLayout<Int32>.size
        _ = sysctlbyname("hw.optional.arm64",&arm,&size,nil,0)
        return label(cpu,arm:arm==1)
    }
    static func run(_ tool:String,_ args:[String],_ folder:URL) throws -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath:tool)
        task.arguments = args
        task.currentDirectoryURL = folder
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        try task.run()
        task.waitUntilExit()
        return task.terminationStatus == 0
    }
    static func acpi(_ folder:URL) throws -> String {
        let h = IOServiceGetMatchingService(kIOMainPortDefault,IOServiceMatching("AppleACPIPlatformExpert"))
        guard h != 0 else { return "DSDT unavailable: no ACPI platform" }
        defer { IOObjectRelease(h) }
        guard let tables = IORegistryEntryCreateCFProperty(h,"ACPI Tables" as CFString,kCFAllocatorDefault,0)?.takeRetainedValue() as? Map,
              let dsdt = tables["DSDT"] as? Data,dsdt.count>=36,dsdt.prefix(4)==Data("DSDT".utf8) else { return "DSDT unavailable" }
        try dsdt.write(to:folder.appendingPathComponent("DSDT.aml"))
        let tools = ["/Applications/MaciASL.app/Contents/MacOS/iasl-stable","/Applications/Hackintool.app/Contents/Resources/Utilities/iasl","/opt/homebrew/bin/iasl","/usr/local/bin/iasl"]
        for tool in tools where FileManager.default.isExecutableFile(atPath:tool) {
            if (try? run(tool,["-d","DSDT.aml"],folder)) == true,
               let data = try? Data(contentsOf:folder.appendingPathComponent("DSDT.dsl")),!data.isEmpty {
                try data.write(to:folder.appendingPathComponent("DSDT.dst"))
                return "DSDT.aml + DSDT.dsl (DSDT.dst = DSL text copy)"
            }
        }
        return "DSDT.aml only: iASL missing or disassembly failed"
    }
    static func database()->[String:String] {
        let paths = ["/Applications/Hackintool.app/Contents/Resources/PCI/pci.ids","/usr/local/share/pci.ids","/opt/homebrew/share/pci.ids"]
        guard let file = paths.first(where:FileManager.default.fileExists(atPath:)),let db = try? String(contentsOfFile:file,encoding:.utf8) else { return [:] }
        var names = [String:String](), group = ""
        for line in db.split(separator:"\n") where !line.hasPrefix("#") && !line.hasPrefix("\t\t") {
            let parts = line.split(separator:" ",maxSplits:1)
            guard parts.count==2 else { continue }
            let value = parts[1].trimmingCharacters(in:.whitespaces)
            if line.hasPrefix("C ") {
                group = "C"+value.prefix(2).lowercased()
                names[group] = String(value.dropFirst(2)).trimmingCharacters(in:.whitespaces)
            } else if line.hasPrefix("\t") {
                names[group+parts[0].dropFirst().lowercased()] = value
            } else { group = parts[0].lowercased(); names[group] = value }
        }
        return names
    }
    static func pci(_ folder:URL, privateMode:Bool = false) throws -> Int {
        let names = privateMode ? [:] : database()
        var records = [Map](), add = Map(), scopes = [String]()
        func visit(_ row:Entry,_ parent:String,_ slot:String,_ deviceNames:String,_ bundle:String) {
            var path = parent, location = slot, registry = deviceNames, driver = bundle
            if row.name.hasPrefix("PCI"), let uid = row.name.split(separator:"@").dropFirst().first,let id = Int(uid,radix:16),slot.isEmpty {
                path = String(format:"PciRoot(0x%X)",id)
                registry = "/"+row.name
            }
            if case .live(let h) = row.ref,IOObjectConformsTo(h.value,"IOPCIDevice") != 0,
               let bytes = propertyData(row.ref),let props = try? PropertyListSerialization.propertyList(from:bytes,format:nil) as? Map {
                func number(_ key:String)->Int {
                    if let data = props[key] as? Data { return data.prefix(4).reversed().reduce(0){ $0*256+Int($1) } }
                    return (props[key] as? NSNumber)?.intValue ?? 0
                }
                func text(_ key:String)->String? {
                    if let data = props[key] as? Data { return String(decoding:data.prefix { $0 != 0 },as:UTF8.self) }
                    return props[key] as? String
                }
                let vid = number("vendor-id"),did = number("device-id"),code = number("class-code")
                let debug = (text("pcidebug") ?? "").prefix { $0 != "(" }.split(separator:":").compactMap { Int($0) }
                let reg = number("reg")
                let (bus,dev,fn) = debug.count==3 ? (debug[0],debug[1],debug[2]) : ((reg>>16)&255,(reg>>11)&31,(reg>>8)&7)
                path += String(format:"/Pci(0x%X,0x%X)",dev,fn)
                location += (slot.isEmpty ? "Internal@\(bus)," : "/")+"\(dev),\(fn)"
                registry += "/"+row.name
                let v = String(format:"%04x",vid), d = String(format:"%04x",did)
                let cls = String(format:"C%02x",(code>>16)&255)
                let sub = cls+String(format:"%02x",(code>>8)&255)
                let model = text("model") ?? "???"
                let title = names[v+d] ?? text("model") ?? text("IOName") ?? v+":"+d
                let type = names[sub] ?? names[cls] ?? sub
                let addr = (dev<<16)|fn
                let ioPath = "IOService:/"+row.path.split(separator:"/").dropFirst(2).joined(separator:"/")
                driver = row.children.compactMap { child -> String? in
                    guard case .live(let service) = child.ref else { return nil }
                    return IORegistryEntryCreateCFProperty(service.value,"CFBundleIdentifier" as CFString,kCFAllocatorDefault,0)?.takeRetainedValue() as? String
                }.first ?? text("CFBundleIdentifier") ?? ""
                let aspm = props["pci-aspm-default"] == nil ? "N/A" : ([0:"Disabled",1:"L0s",2:"L1",3:"L0s + L1"][number("pci-aspm-default")] ?? "N/A")
                var r:Map = ["Address":addr,"ASPM":aspm,"BundleID":driver,"ClassCode":code,"ClassName":names[cls] ?? cls,"DeviceID":did,"DeviceName":title,"DevicePath":path,"IORegIOName":text("IOName") ?? row.name,"IORegName":registry,"IORegPath":ioPath,"Model":model,"PCIDebug":String(format:"%02X:%02X.%X",bus,dev,fn),"SlotName":location,"SubClassName":type,"SubDeviceID":number("subsystem-id"),"SubVendorID":number("subsystem-vendor-id"),"VendorID":vid,"VendorName":names[v] ?? v]
                if let original = text("name"),original.hasPrefix("pci") {
                    let ids = original.dropFirst(3).split(separator:",").compactMap { Int($0,radix:16) }
                    if ids.count == 2 { r["ShadowVendor"] = ids[0]; r["ShadowDevice"] = ids[1] }
                }
                records.append(r)
                let values = ["AAPL,slot-name":location,"device_type":type,"model":title]
                add[path] = values
                if let acpi = text("acpi-path") {
                    let parts = acpi.split(separator:"/").dropFirst().map { String($0.prefix { $0 != "@" }) }
                    if !parts.isEmpty && parts.allSatisfy({ $0.range(of:"^[A-Z_][A-Z_0-9]{0,3}$",options:.regularExpression) != nil }) {
                        let name = "\\"+parts.joined(separator:".")
                        let pairs = values.keys.sorted().map { key in
                            let val = values[key]!.replacingOccurrences(of:"\"",with:"'").replacingOccurrences(of:"\\",with:"/")
                            return "            \"\(key)\", Buffer () { \"\(val)\" }"
                        }.joined(separator:",\n")
                        scopes.append("""
                            External (\(name), DeviceObj)
                            Scope (\(name)) // _ADR \(String(format:"0x%08X",addr))
                            {
                                Method (_DSM, 4, NotSerialized)
                                {
                                    If (LEqual (Arg2, Zero)) { Return (Buffer () { 0x03 }) }
                                    Return (Package () {
                        \(pairs)
                                    })
                                }
                            }
                        """)
                    }
                }
            }
            for child in row.children { visit(child,path,location,registry,driver) }
        }
        guard let root = readTree("IOService") else { throw Archive.Failure.invalid }
        visit(root,"PciRoot(0x0)","","","")
        records.sort { ($0["PCIDebug"] as! String) < ($1["PCIDebug"] as! String) }
        let safeKeys = ["PCIDebug","VendorID","DeviceID","SubVendorID","SubDeviceID","ClassCode"]
        if privateMode {
            records = records.map { row in row.filter { safeKeys.contains($0.key) } }
        }
        let columns = privateMode ? safeKeys : ["PCIDebug","VendorID","DeviceID","SubVendorID","SubDeviceID","ASPM","VendorName","DeviceName","ClassName","SubClassName","IORegName","IORegIOName","DevicePath"]
        var txt = "DEBUG\tVID\tDID\tSVID\tSDID\t"+columns.dropFirst(5).joined(separator:"\t")+"\n"
        for record in records {
            txt += columns.map { key -> String in
                if let n = record[key] as? Int { return String(format:"%04X",n) }
                return record[key] as? String ?? ""
            }.joined(separator:"\t")+"\n"
        }
        func url(_ ext:String)->URL { folder.appendingPathComponent("pcidevices."+ext) }
        try txt.write(to:url("txt"),atomically:true,encoding:.utf8)
        try JSONSerialization.data(withJSONObject:records,options:[.prettyPrinted,.sortedKeys]).write(to:url("json"))
        if privateMode { return records.count }
        try PropertyListSerialization.data(fromPropertyList:["DeviceProperties":["Add":add]],format:.xml,options:0).write(to:url("plist"))
        let dsl = "// Reference only. Check existing _DSM methods before use.\nDefinitionBlock (\"\", \"SSDT\", 2, \"IOVIEW\", \"PCIAUDIT\", 0)\n{\n"+scopes.joined(separator:"\n")+"\n}\n"
        try dsl.write(to:url("dsl"),atomically:true,encoding:.utf8)
        return records.count
    }
}
extension HardwareAudit {
    static func includeConfig(_ file:URL,in folder:URL) throws {
        let data=try Data(contentsOf:file)
        guard file.lastPathComponent.lowercased()=="config.plist",
              try PropertyListSerialization.propertyList(from:data,format:nil) is [String:Any] else {
            throw CocoaError(.fileReadCorruptFile,userInfo:[NSFilePathErrorKey:file.path,NSLocalizedDescriptionKey:"EFI/OC/config.plist ⚠︎ "+file.lastPathComponent])
        }
        try data.write(to:folder.appendingPathComponent("config.plist"),options:.withoutOverwriting)
    }
    static func export(to destination:URL,privateMode:Bool = false,community:Int? = nil,keepFolder:Bool = false,textOnly:Bool = false,config:URL? = nil) throws -> String {
        let fm = FileManager.default
        let base = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let folder = base.appendingPathComponent(community != nil ? "IOViewExplorer-Community" : privateMode ? "IOViewExplorer-PCI" : "IOViewExplorer-"+platform)
        try fm.createDirectory(at:folder,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        defer { try? fm.removeItem(at:base) }
        var status:String
        if let lang = community {
            let count = try pci(folder,privateMode:true)
            try Report13.community(folder,count:count,language:lang)
            status = "Community"
        } else if privateMode {
            _ = try pci(folder,privateMode:true)
            status = "PCI"
        } else {
            if !textOnly, let config {
                try includeConfig(config,in:folder)
            }
            let snapshot = folder.appendingPathComponent("IOViewExplorer.ioreg")
            try SavedStore.capture().write(to:snapshot)
            let count = try pci(folder)
            status = try acpi(folder)
            if !textOnly && config != nil { status += "\nconfig.plist · ⚠︎ UUID · Serial · MLB · ROM" }
            let report = """
            IOViewExplorer · \(platform)
            \(cpu) · \(ProcessInfo.processInfo.operatingSystemVersionString)
            \(ISO8601DateFormatter().string(from:Date()))
            PCI: \(count)
            \(status)
            PCI paths are inferred. Shadow IDs, when present, come from the registry name. ASPM reflects pci-aspm-default when reported.
            PCI information is derived from IOService. Unknown values may be absent.
            Review PCI paths and existing _DSM methods before using these reference files.
            This archive may contain private hardware identifiers.
            """
            try report.write(to:folder.appendingPathComponent("Audit.txt"),atomically:true,encoding:.utf8)
        }
        if textOnly {
            let names=privateMode ? ["pcidevices.txt"] : ["Audit.txt","pcidevices.txt"]
            let report=try names.map{try String(contentsOf:folder.appendingPathComponent($0),encoding:.utf8)}.joined(separator:"\n\n")
            try report.write(to:destination,atomically:true,encoding:.utf8)
            return status
        }
        let zip = base.appendingPathComponent("Audit.zip")
        guard try run("/usr/bin/ditto",["-c","-k","--norsrc","--keepParent",folder.path,zip.path],base) else { throw Archive.Failure.invalid }
        let sibling=destination.deletingPathExtension()
        if keepFolder {
            guard !fm.fileExists(atPath:sibling.path) else {throw CocoaError(.fileWriteFileExists)}
            try fm.copyItem(at:folder,to:sibling)
        }
        try Data(contentsOf:zip).write(to:destination,options:.atomic)
        return status
    }
}

let reportTerms = [
"Protected community report|Compare snapshots|USB audit|Excluded|Serial numbers, UUIDs, MAC addresses, user and computer names|Hardware combinations may identify your computer. Review before sharing.|Before|After|Property|Private report. May contain personal data.|Ambiguous path|Search",
"Informe protegido para la comunidad|Comparar capturas|Auditoría USB|Datos excluidos|Números de serie, UUID, direcciones MAC, nombres de usuario y del equipo|La combinación de componentes puede identificar tu equipo. Revisa antes de compartir.|Antes|Después|Propiedad|Informe privado. Puede incluir datos personales.|Ruta ambigua|Buscar",
"Rapport protégé pour la communauté|Comparer les captures|Audit USB|Données exclues|Numéros de série, UUID, adresses MAC, noms d’utilisateur et de machine|Le matériel peut identifier votre Mac. Vérifiez avant de partager.|Avant|Après|Propriété|Rapport privé. Données personnelles possibles.|Chemin ambigu|Rechercher",
"Rapporto protetto per la comunità|Confronta istantanee|Audit USB|Dati esclusi|Numeri di serie, UUID, indirizzi MAC, nomi utente e computer|I componenti possono identificare il Mac. Verifica prima di condividere.|Prima|Dopo|Proprietà|Rapporto privato. Possibili dati personali.|Percorso ambiguo|Cerca",
"Geschützter Community-Bericht|Momentaufnahmen vergleichen|USB-Prüfung|Ausgeschlossen|Seriennummern, UUIDs, MAC-Adressen, Benutzer- und Gerätenamen|Hardware kann den Mac identifizieren. Vor Weitergabe prüfen.|Vorher|Nachher|Eigenschaft|Privater Bericht. Kann persönliche Daten enthalten.|Mehrdeutiger Pfad|Suchen",
"Relatório protegido para a comunidade|Comparar capturas|Auditoria USB|Dados excluídos|Números de série, UUID, endereços MAC, nomes de utilizador e computador|O hardware pode identificar o Mac. Reveja antes de partilhar.|Antes|Depois|Propriedade|Relatório privado. Pode incluir dados pessoais.|Caminho ambíguo|Pesquisar"
].map{$0.components(separatedBy:"|")}

enum Report13 {
    static func esc(_ value:String)->String {
        value.replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;")
    }
    static func page(_ title:String,_ info:String,_ body:String,_ terms:[String])->String {
        """
        <!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
        <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'">
        <title>IOViewExplorer 1.8.11</title><style>
        body{font:16px system-ui;color:#172e46;max-width:1180px;margin:4% auto;padding:16px}
        header{background:#092443;color:#63efda;padding:24px;border-radius:16px}
        h1{color:white;font-size:26px}input{font:inherit;padding:10px;width:90%;margin:16px 0}
        table{width:100%;border-collapse:collapse;table-layout:fixed}td,th{padding:10px;overflow-wrap:anywhere;text-align:left;border-bottom:1px solid #ccd}
        td,pre{white-space:pre-wrap;overflow-wrap:anywhere}tr:nth-child(even),pre{background:#eff6fc}pre{padding:16px;overflow:auto}
        </style><header>IOViewExplorer 1.8.11<h1>\(esc(title))</h1></header><pre>\(esc(info))</pre>
        <input type=search placeholder="\(terms[11])" oninput="document.querySelectorAll('tbody tr,pre.item').forEach(e=>e.hidden=!e.textContent.toLowerCase().includes(this.value.toLowerCase()))">
        \(body)
        """
    }
    static func community(_ dir:URL,count:Int,language:Int)throws {
        let t=reportTerms[language]
        let usb=readTree("IOUSB")?.all.compactMap(USBTrace.row) ?? []
        let notice=[t[0],t[3]+" · "+t[4],t[3]+" · .ioreg, DSDT, ACPI, .plist, .dsl",t[5],"PCI · \(count)    USB · \(usb.count)"].joined(separator:"\n")
        let data=([USBTrace.columns]+usb).joined(separator:"\n")
        try (notice+"\n\n"+data).write(to:dir.appendingPathComponent("Audit.txt"),atomically:true,encoding:.utf8)
        let pci=try String(contentsOf:dir.appendingPathComponent("pcidevices.txt"),encoding:.utf8)
        let body=["USB", "PCI"].enumerated().map { i,name in
            "<h2>"+name+"</h2><pre class=item>"+esc(i==0 ? data : pci)+"</pre>"
        }.joined()
        try page(t[0],notice,body,t).write(to:dir.appendingPathComponent("Report.html"),atomically:true,encoding:.utf8)
    }
}
extension Report13 {
    static func compare(_ before:URL,_ after:URL,plane:String,language:Int,plain:Bool=false)throws -> String {
        let a=try Archive(url:before), b=try Archive(url:after)
        guard a.planes.contains(plane),b.planes.contains(plane),let left=a.tree(plane),let right=b.tree(plane) else { throw Archive.Failure.invalid }
        let info=reportTerms[language]
        let x=Dictionary(grouping:left.all,by:{$0.path})
        let y=Dictionary(grouping:right.all,by:{$0.path})
        var html="<table><thead><tr><th>Δ · "+esc(plane)+"</th><th>"+info[8]+"</th><th>"+info[6]+"</th><th>"+info[7]+"</th></tr></thead><tbody>"
        var text=[[plane,info[8],info[6],info[7]].joined(separator:"\t")]
        var counts=[0,0,0,0]
        let symbols=["🟢 +","🔴 −","🟠 Δ","⚪ ?"]
        func row(_ n:Int,_ path:String,_ key:String,_ old:String,_ new:String) {
            counts[n]+=1
            if plain {
                text.append([symbols[n],path,key,old,new].map{$0.components(separatedBy:.controlCharacters).joined(separator:" ")}.joined(separator:"\t"))
                return
            }
            html+="<tr><td>"+symbols[n]+" "+esc(path)+"</td><td>"+esc(key)+"</td><td>"+esc(old)+"</td><td>"+esc(new)+"</td></tr>"
        }
        func map(_ entry:Entry)throws -> NSDictionary {
            guard let data=propertyData(entry.ref),let dict=try PropertyListSerialization.propertyList(from:data,format:nil) as? NSDictionary else { throw Archive.Failure.invalid }
            return dict
        }
        func display(_ v:Any?) -> String {
            guard let v else { return "—" }
            if let d=v as? Data { return d.map{String(format:"%02X",$0)}.joined(separator:" ") }
            return String(describing:v)
        }
        for path in Set(x.keys).union(y.keys).sorted() {
            let l=x[path] ?? [],r=y[path] ?? []
            if l.count>1 || r.count>1 { row(3,path,info[10],String(l.count),String(r.count));continue }
            guard let old=l.first else { row(0,path,"+","—",r.first?.kind ?? "");continue }
            guard let new=r.first else { row(1,path,"−",old.kind,"—");continue }
            if old.kind != new.kind { row(2,path,"IOClass",old.kind,new.kind) }
            let m=try map(old),n=try map(new)
            for key in Set(m.allKeys.compactMap{$0 as? String}).union(n.allKeys.compactMap{$0 as? String}).sorted() {
                let v=m[key] as? NSObject,w=n[key] as? NSObject
                if v != w { row(2,path,key,display(v),display(w)) }
            }
        }
        let summary=counts.indices.map{symbols[$0]+" "+String(counts[$0])}.joined(separator:"    ")
        if plain {return ([info[9],summary]+text).joined(separator:"\n")}
        return page(info[1]+" · "+plane,[info[9],info[6]+" · "+before.lastPathComponent,info[7]+" · "+after.lastPathComponent,summary].joined(separator:"\n"),html+"</tbody></table>",info)
    }
}
