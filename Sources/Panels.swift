import CoreWLAN
import AppKit
import SwiftUI
import UniformTypeIdentifiers
import SystemConfiguration

let panelText = [
"Connected USB devices|Network|Bluetooth|Storage|Sound|Hackintosh kexts|Export TXT|Refresh|Device|Port|Connection|Details|No data available|Make primary|Set this service first in macOS? This may interrupt the connection.|Cancel|Accept|Review this report before sharing. It can contain private information.|Free|Loaded|Installed|Primary|Controller|No connected devices|Optional|Folder|Unavailable|Version|Priority|Input|Output",
"USB conectados|Red|Bluetooth|Almacenamiento|Sonido|Kexts de Hackintosh|Exportar TXT|Actualizar|Dispositivo|Puerto|Conexión|Detalles|Sin datos disponibles|Poner como principal|¿Poner este servicio en primer lugar en macOS? Puede interrumpir la conexión.|Cancelar|Acepto|Revisa el informe antes de compartirlo. Puede incluir información privada.|Libre|Cargado|Instalado|Principal|Controlador|Sin dispositivos conectados|Opcional|Carpeta|No disponible|Versión|Prioridad|Entrada|Salida",
"USB connectés|Réseau|Bluetooth|Stockage|Son|Kexts Hackintosh|Exporter TXT|Actualiser|Appareil|Port|Connexion|Détails|Aucune donnée|Définir en priorité|Placer ce service en premier dans macOS ? La connexion peut être interrompue.|Annuler|Accepter|Vérifiez les données privées avant de partager.|Libre|Chargé|Installé|Principal|Contrôleur|Aucun appareil connecté|Facultatif|Dossier|Indisponible|Version|Priorité|Entrée|Sortie",
"USB collegati|Rete|Bluetooth|Archiviazione|Audio|Kext Hackintosh|Esporta TXT|Aggiorna|Dispositivo|Porta|Connessione|Dettagli|Dati assenti|Imposta principale|Dare priorità al servizio in macOS? La connessione potrebbe interrompersi.|Annulla|Accetto|Verifica i dati privati prima di condividere.|Libero|Caricato|Installato|Principale|Controller|Nessun dispositivo collegato|Facoltativo|Cartella|Non disponibile|Versione|Priorità|Ingresso|Uscita",
"USB-Geräte|Netzwerk|Bluetooth|Speicher|Ton|Hackintosh-Kexts|TXT exportieren|Aktualisieren|Gerät|Port|Verbindung|Details|Keine Daten|Priorisieren|Diesen Dienst in macOS priorisieren? Die Verbindung kann abbrechen.|Abbrechen|Zustimmen|Vor dem Teilen auf private Daten prüfen.|Frei|Geladen|Installiert|Primär|Controller|Keine Geräte verbunden|Optional|Ordner|Nicht verfügbar|Version|Priorität|Eingang|Ausgang",
"USB ligados|Rede|Bluetooth|Armazenamento|Som|Kexts Hackintosh|Exportar TXT|Atualizar|Dispositivo|Porta|Ligação|Detalhes|Sem dados|Definir principal|Dar prioridade ao serviço no macOS? A ligação pode ser interrompida.|Cancelar|Aceito|Verifique os dados privados antes de partilhar.|Livre|Carregado|Instalado|Principal|Controlador|Sem dispositivos ligados|Opcional|Pasta|Indisponível|Versão|Prioridade|Entrada|Saída"
].map{$0.components(separatedBy:"|")}

enum PanelKind:Int,CaseIterable {
    case usb,network,bluetooth,storage,audio,kext,thunderbolt,rootPorts
    func title(_ w:[String])->String { self == .rootPorts ? rpWords[panelText.firstIndex(of:w) ?? 0][0] : self == .thunderbolt ? "Thunderbolt / USB4" : w[rawValue] }
    var icon:String { ["cable.connector","network","antenna.radiowaves.left.and.right","internaldrive","speaker.wave.2","puzzlepiece.extension","bolt.horizontal.circle","point.3.connected.trianglepath.dotted"][rawValue] }
}
struct PanelRow:Identifiable {
    let id:String
    var name:String
    var a:String
    var b:String
    var c:String
    var detail:[String]
    var symbol:String = ""
    var priority = false
    var linkFields:[(String,String)]=[]
    var privateAddress:String?
    var specs:[String] = []
    var releaseState=0
    var releaseURL:URL?
    var bootDisk = false
    var fraction:Double?
}
struct PanelData {
    var headers:[String]
    var rows:[PanelRow]
    var note:String = ""
    var rpDetected=Set<String>()
    var rpScale:[String] {
        let last=rpDetected.compactMap{Int($0.dropFirst(2))}.max() ?? 0
        let numbered=(0..<last).map{String(format:"RP%02d",$0+1)}
        return numbered + rpDetected.subtracting(numbered).sorted()
    }
    var usbPorts=[USBPortInfo]()
    var usbLanguage=0
    var report:String {
        var lines = [note]
        if !usbPorts.isEmpty {
            let labels=hsLabels[usbLanguage]
            lines.append("\(usbPorts.filter(\.occupied).count) \(labels[0]) · \(usbPorts.count) \(labels[1])")
            for p in usbPorts {
                lines.append(p.description+"\t"+labels[p.occupied ? 0 : 2])
            }
            lines.append("")
        }
        lines.append(headers.joined(separator:"\t"))
        for row in rows {
            lines.append([row.name,row.a,row.b,row.c].joined(separator:"\t"))
            lines += (row.specs.isEmpty ? row.detail : row.specs).map{"    "+$0}
        }
        return lines.joined(separator:"\n")
    }
    static func usb(_ w:[String]) throws -> PanelData {
        guard let root = readTree("IOService") else { throw Archive.Failure.invalid }
        return usb(w,root:root,property:FBPort.prop)
    }
    static func usb(_ w:[String],root:Entry,property:(Entry?,String)->Any?) -> PanelData {
        var rows = [PanelRow]()
        var ports = [USBPortInfo]()
        func visit(_ entry:Entry,_ parent:Entry?,_ source:Entry?,_ sourceIndex:Int?) {
            let base = String(entry.name.prefix(while:{$0 != "@"}))
            var port=source
            var index=sourceIndex
            // A hub and all its children occupy a single upstream port.
            if source == nil && entry.kind.contains("USB") && entry.kind.hasSuffix("Port") && !entry.kind.contains("HubPort") {
                port=entry
                let properties=property(entry,"device-properties") as? [String:Any]
                let path=FBPort.text(properties?["acpi-path"]) ?? FBPort.text(property(entry,"acpi-path"))
                let number=FBPort.number(property(entry,"port")) ?? FBPort.number(property(entry,"usb-port-number"))
                let name=USBPortInfo.label(base,path,number)
                index=ports.count
                ports.append(USBPortInfo(id:entry.id,controller:parent?.name ?? "USB",name:name,original:base,
                                         number:number,location:FBPort.hex(FBPort.number(property(entry,"locationID")),8)))
            }
            if entry.kind == "IOUSBHostDevice" || entry.kind == "IOUSBDevice" {
                func prop(_ k:String)->Any? { property(entry,k) }
                let name = FBPort.text(prop("USB Product Name")) ?? base
                let maker = FBPort.text(prop("USB Vendor Name")) ?? "—"
                let location = FBPort.hex(FBPort.number(prop("locationID")),8)
                let vid = FBPort.hex(FBPort.number(prop("idVendor")))
                let pid = FBPort.hex(FBPort.number(prop("idProduct")))
                if let index {ports[index].occupied=true}
                let label=index.map{ports[$0].name} ?? "—"
                let usb = FBPort.hex(FBPort.number(prop("bcdUSB")))
                let kind = FBPort.number(property(port,"UsbConnector")).map(String.init) ?? "—"
                let speed = FBPort.number(prop("Device Speed")).map(String.init) ?? "—"
                let sym = name.lowercased().contains("keyboard") ? "keyboard" : name.lowercased().contains("bluetooth") ? PanelKind.bluetooth.icon : "cable.connector"
                let details = [maker+"   ·   "+entry.kind,"bcdUSB  "+usb+"     ·     Device Speed  "+speed+"     ·     UsbConnector  "+kind,entry.path]
                rows.append(PanelRow(id:entry.id,name:name,a:label,b:location,c:vid+" / "+pid,detail:details,symbol:sym))
            }
            for child in entry.children { visit(child,entry,port,index) }
        }
        visit(root,nil,nil,nil)
        return PanelData(headers:[w[8],w[9],"Location ID","VID / PID"],rows:rows,note:"HS  ·  USB 2.0      SS  ·  USB 3.x",usbPorts:ports,usbLanguage:panelText.firstIndex(of:w) ?? 0)
    }
    static func load(_ kind:PanelKind,_ w:[String]) throws -> PanelData {
        switch kind {
        case .rootPorts: return rootPorts(readTree("IOService")?.all ?? [],w)
        case .thunderbolt: return thunderbolt(try profile("SPThunderboltDataType"),w)
        case .usb: return try usb(w)
        case .bluetooth: return try bluetooth(w)
        case .network: return try NetworkOrder.rows(w)
        case .storage: return try disks(w)
        case .audio: return try sound(w)
        case .kext: return try kexts(w)
        }
    }
}
@MainActor func saveAuditText(_ content:String,_ title:String,_ lang:Int) {
    let panel=NSSavePanel()
    panel.allowedContentTypes=[.plainText]
    panel.nameFieldStringValue="IOViewExplorer-"+title+".txt"
    panel.message=panelText[lang][17]
    guard panel.runModal() == .OK,let url=panel.url else { return }
    let report="IOViewExplorer "+appVersion+" · "+title+"\n"+ISO8601DateFormatter().string(from:Date())+"\n\n"+content+"\n"
    do { try report.write(to:url,atomically:true,encoding:.utf8) }
    catch { NSApp.presentError(error) }
}
struct TXTButton:View {
    let lang:Int
    let action:()->Void
    var body:some View {
        Button(action:action) { Label("TXT",systemImage:"square.and.arrow.up").labelStyle(.titleAndIcon) }
            .help(panelText[lang][6]).accessibilityLabel(panelText[lang][6])
    }
}
struct AuditPanel:View {
    let kind:PanelKind
    let lang:Int
    var w:[String] { panelText[lang] }
    @State var data = PanelData(headers:[],rows:[])
    @State var selected = 0
    @State var expanded:String?
    @State var inspected:PanelRow?
    @State var checking=false
    @State var busy = false
    @State var message = ""
    var size:Int { kind == .kext ? 12 : kind == .network ? 2 : 5 }
    var page:Int { selected / size }
    var body:some View {
        VStack(spacing:10) {
            HStack {
                Label(kind.title(w),systemImage:kind.icon).font(.headline)
                Text(String(data.rows.count)).foregroundStyle(.secondary).monospacedDigit()
                if (kind == .usb || kind == .rootPorts) && !busy {
                    Spacer()
                    let words=hsLabels[lang]
                    let occupied=kind == .usb ? data.usbPorts.filter(\.occupied).count : Set(data.rows.map{$0.name}).count
                    let total=kind == .usb ? data.usbPorts.count : data.rpDetected.count
                    Text(String(occupied)+" "+words[0]+" · "+String(total)+" "+words[1])
                        .font(.callout).monospacedDigit()
                }
                Spacer()
                if kind == .storage && !data.note.isEmpty {
                    Circle().fill(Color.green).frame(width:8,height:8)
                }
                Text(kind == .thunderbolt && data.rows.isEmpty ? "" : data.note).font(.callout).foregroundColor(kind == .audio && data.note.contains(".kext") ? .red : .secondary).help(data.note).lineLimit(1)
                Button { refresh() } label:{ Image(systemName:"arrow.clockwise") }.disabled(busy || checking).help(w[7])
            }
            if kind == .usb && !busy && !data.usbPorts.isEmpty { USBOverview(ports:data.usbPorts,lang:lang) }
            if kind == .rootPorts && !busy && !data.rpDetected.isEmpty {
                PortOverview(detected:data.rpDetected,active:Set(data.rows.map{$0.name}),scale:data.rpScale,lang:lang)
            }
            if kind != .network && data.headers.count == 4 { line(data.headers).font(.caption).foregroundStyle(.secondary) }
            Divider()
            VStack(spacing:2) {
                if busy && kind == .storage && data.rows.isEmpty {
                    HStack {
                        ProgressView().controlSize(.small)
                        Text(["Reading physical disks…","Leyendo discos físicos…","Lecture des disques physiques…","Lettura dei dischi fisici…","Physische Laufwerke werden gelesen…","Lendo discos físicos…"][lang])
                    }.frame(height:100)
                } else if busy && kind != .storage { ProgressView().controlSize(.small) }
                else if data.rows.isEmpty { Text(message.isEmpty ? (kind == .thunderbolt ? data.note : w[12]) : message).foregroundStyle(.secondary) }
                else {
                    ForEach(Array(data.rows.indices.dropFirst(page*size).prefix(size)),id:\.self) { i in
                        let r=data.rows[i]
                        Button {
                            selected=i
                            if kind == .network { expanded = expanded == r.id ? nil : r.id }
                            else if !r.specs.isEmpty { inspected=r }
                        } label:{
                            VStack(spacing:2) {
                                if kind == .network {
                                    NetworkHeader(row:r,lang:lang,open:expanded==r.id)
                                } else {line([r.name,r.a,r.b,r.c],boot:r.bootDisk || kind == .rootPorts || (kind == .bluetooth && r.a==netWords[lang][2]),release:r.releaseState)}
                                if let fraction = r.fraction {
                                    GeometryReader { geo in
                                        Capsule().fill(Color.secondary.opacity(0.18))
                                            .overlay(alignment:.leading) {
                                                Capsule().fill(fraction > 0.90 ? Color.red : fraction >= 0.75 ? Color.orange : Color.green)
                                                    .frame(width:geo.size.width * fraction)
                                            }
                                    }.frame(height:3).padding(.horizontal,7)
                                }
                            }.frame(height:kind == .rootPorts ? 34 : kind == .kext ? 18 : kind == .network ? 46 : 24).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        .background(selected==i ? Color.accentColor.opacity(0.16) : Color.primary.opacity(i%2==0 ? 0.045 : 0),in:RoundedRectangle(cornerRadius:5))
                        .contextMenu {
                            if kind == .network {
                                Button(w[13]) { makePrimary(r) }.disabled(!r.priority || busy)
                            }
                        }
                        if kind == .network && expanded == r.id { LinkDetails(row:r,lang:lang).id(r.id) }
                    }
                }
            }.frame(maxWidth:.infinity,minHeight:kind == .kext ? 238 : 128,alignment:.top)
            Divider()
            if kind != .network && data.rows.indices.contains(selected) {
                let r=data.rows[selected]
                HStack(spacing:18) {
                    VStack(spacing:7) {
                        Image(systemName:r.symbol.isEmpty ? kind.icon : r.symbol).font(.system(size:36,weight:.light))
                        Text(r.a).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.7)
                    }.padding(8).frame(width:138,height:94).foregroundStyle(.white)
                     .background(LinearGradient(colors:[.teal,Color(red:0.03,green:0.14,blue:0.32)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:10))
                    VStack(alignment:.leading,spacing:6) {
                        Text(r.name).bold()
                        ForEach(r.detail.indices,id:\.self) { i in Text(r.detail[i]).lineLimit(1).truncationMode(.middle).help(r.detail[i]) }
                        if let value=r.fraction { Text(value,format:.percent.precision(.fractionLength(1))).monospacedDigit() }
                    }.frame(maxWidth:.infinity,alignment:.leading).textSelection(.enabled)
                }
            }
            Spacer(minLength:0)
            Divider()
            HStack {
                if data.rows.count > size {
                    Button { selected=(page-1)*size } label:{Image(systemName:"chevron.left")}.disabled(page==0)
                    Text("\(page+1) / \((data.rows.count+size-1)/size)").monospacedDigit()
                    Button { selected=(page+1)*size } label:{Image(systemName:"chevron.right")}.disabled((page+1)*size>=data.rows.count)
                }
                Spacer()
                if kind == .kext {
                    Button(updateWords[lang][0]) { checkVersions() }.disabled(checking || busy || data.rows.isEmpty)
                    if checking { ProgressView().controlSize(.small) }
                    if data.rows.indices.contains(selected),let url=data.rows[selected].releaseURL {
                        Button(updateWords[lang][5]) { NSWorkspace.shared.open(url) }.disabled(checking)
                    }
                }
                TXTButton(lang:lang) { saveAuditText(data.report,kind == .rootPorts ? "PCIe-RP" : kind.title(w),lang) }.disabled(checking || busy || (data.rows.isEmpty && data.note.isEmpty))
            }
        }.font(.system(size:12)).controlSize(.small).padding(14).frame(width:766,height:kind == .usb ? 494 : kind == .rootPorts ? 450 : kind == .kext ? 498 : kind == .network ? 458 : 398)
        .sheet(item:$inspected) { row in
            VStack(alignment:.leading,spacing:12) {
                Label(row.name,systemImage:row.symbol.isEmpty ? kind.icon : row.symbol).font(.headline)
                Divider()
                ForEach(row.specs.indices,id: \.self) { i in
                    let pair=row.specs[i].components(separatedBy:"   ")
                    HStack(alignment:.top) {
                        Text(pair[0]).foregroundStyle(.secondary).frame(width:128,alignment:.leading)
                        if pair[0]=="MAC" { PrivateMAC(value:row.privateAddress,lang:lang) } else { Text(pair.dropFirst().joined(separator:" ")).textSelection(.enabled).lineLimit(4) }
                    }
                }
                HStack { Spacer(); Button(auditTerms18[lang][10]) { inspected=nil }.keyboardShortcut(.defaultAction) }
            }.font(.system(size:12)).padding(20).frame(width:465)
        }
        .background(Color(nsColor:.windowBackgroundColor)).onAppear { refresh() }
    }
    func line(_ cells:[String],boot:Bool=false,release:Int=0)->some View {
        HStack(spacing:8) {
            ForEach(0..<4,id:\.self) { i in
                Text(cells[i]).foregroundColor(release==0 || i != 0 ? nil : release==1 ? Color.green : release==2 ? Color.red : Color.secondary).lineLimit(kind == .rootPorts && i == 2 ? 2 : 1).truncationMode(.middle).help(cells[i])
                    .padding(.leading,(kind == .storage || kind == .bluetooth || kind == .rootPorts) && i == 0 ? 14 : 0)
                    .overlay(alignment:.leading) {
                        if boot && i == 0 {
                            Circle().fill(Color.green).frame(width:8,height:8).help(data.note)
                        }
                    }
                    .frame(width:(kind == .kext ? [180,90,110,314] : kind == .rootPorts ? [85,112,357,140] : [239,108,166,181])[i],alignment:.leading)
            }
        }.padding(.horizontal,7)
    }
    func checkVersions() {
        checking=true
        Task { @MainActor in
            let tags=await KextRelease.fetch(data.rows.map{$0.name})
            let labels=updateWords[lang]
            for i in data.rows.indices {
                var row=data.rows[i]
                let repo=KextRelease.sources[row.name.lowercased()] ?? ""
                let remote=tags[repo] ?? ""
                row.releaseState=KextRelease.status(row.a,remote)
                row.releaseURL=remote.isEmpty ? nil : URL(string:"https://github.com/"+repo+"/releases/tag/"+remote)
                row.b=labels[row.releaseState]
                row.detail[2]=w[27]+"   "+row.a+"   ·   GitHub   "+(remote.isEmpty ? "—":remote)
                data.rows[i]=row
            }
            data.note="GitHub · "+String(tags.count)+"   ·   "+labels[3]+" "+String(data.rows.filter{$0.releaseState==3}.count)
            checking=false
        }
    }
    func makePrimary(_ r:PanelRow) {
        guard r.priority else {return}
        let alert=NSAlert()
        alert.messageText=w[13]+" · "+r.name
        alert.informativeText=w[14]
        alert.addButton(withTitle:w[15])
        alert.addButton(withTitle:w[16])
        if alert.runModal() == .alertSecondButtonReturn {
            do {try NetworkOrder.setFirst(r.id)} catch { NSApp.presentError(error) }
            refresh()
        }
    }
    func refresh() {
        guard !busy else {return}
        expanded=nil
        busy=true
        let k=kind, words=w
        DispatchQueue.global(qos:.userInitiated).async {
            let result=Result { try PanelData.load(k,words) }
            DispatchQueue.main.async {
                busy=false
                switch result {
                case .success(let value):
                    let old=data.rows.indices.contains(selected) ? data.rows[selected].id : ""
                    selected=value.rows.firstIndex(where:{$0.id==old}) ?? 0
                    data=value
                    message=""
                case .failure(let e): data=PanelData(headers:[],rows:[]); message=e.localizedDescription
                }
            }
        }
    }
}
extension Explorer {
    @MainActor @objc func showPanel(_ sender:NSMenuItem) {
        guard let kind=PanelKind(rawValue:sender.tag-1700) else {return}
        if let win=panelWindows[kind] { win.makeKeyAndOrderFront(nil);return }
        let win=NSWindow(contentRect:NSMakeRect(0,0,766,kind == .usb ? 494 : kind == .rootPorts ? 450 : kind == .kext ? 498 : kind == .network ? 458 : 398),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
        win.title=kind.title(panelText[index])+" · IOViewExplorer "+appVersion
        win.contentView=NSHostingView(rootView:AuditPanel(kind:kind,lang:index))
        win.isReleasedWhenClosed=false
        win.delegate=self
        panelWindows[kind]=win
        win.center()
        win.makeKeyAndOrderFront(nil)
    }
}

extension PanelData {
    typealias Map = [String:Any]
    static func command(_ executable:String,_ args:[String]) throws -> Data {
        let p=Process(),pipe=Pipe()
        p.executableURL=URL(fileURLWithPath:executable)
        p.arguments=args
        p.standardOutput=pipe
        p.standardError=FileHandle.nullDevice
        try p.run()
        let bytes=pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        guard p.terminationStatus==0 else {throw Archive.Failure.invalid}
        return bytes
    }
    static func profile(_ key:String)throws -> [Map] {
        let raw=try command("/usr/sbin/system_profiler",["-json","-timeout","12",key])
        guard let dict=try JSONSerialization.jsonObject(with:raw) as? Map,let list=dict[key] as? [Map] else {throw Archive.Failure.invalid}
        return list
    }
    static func str(_ d:Map,_ k:String)->String {
        if let n=d[k] as? NSNumber {return n.stringValue}
        if let s=d[k] as? String {return s.components(separatedBy:.controlCharacters).joined(separator:" ")}
        return "—"
    }
    static func masked(_ value:String)->String {
        value.replacingOccurrences(of:#"(?i)(?<![0-9a-f])(?:[0-9a-f]{2}[:-]){5}[0-9a-f]{2}(?![0-9a-f])|\b[0-9a-f]{12}\b"#,with:"••:••:••:••:••:••",options:.regularExpression)
    }
    static let hiddenMAC="MAC   ••:••:••:••:••:••"
    static func disks(_ w:[String])throws -> PanelData {
        func query(_ args:[String]) throws -> Map {
            let bytes = try command("/usr/sbin/diskutil",args)
            guard let map = try PropertyListSerialization.propertyList(from:bytes,format:nil) as? Map else { throw Archive.Failure.invalid }
            return map
        }
        let root = (try? query(["info","-plist","/"])) ?? [:]
        let stores = (root["APFSPhysicalStores"] as? [Map] ?? []).compactMap { $0["APFSPhysicalStore"] as? String }
        let inventory = try query(["list","-plist","physical"])
        guard let disks = inventory["AllDisksAndPartitions"] as? [Map] else { throw Archive.Failure.invalid }
        let containers = (try? query(["apfs","list","-plist"]))?["Containers"] as? [Map] ?? []
        let volumes = (try? profile("SPStorageDataType")) ?? []
        let lang = panelText.firstIndex(of:w) ?? 0
        let active = ["Disk in use by macOS","Disco en uso por macOS","Disque utilisé par macOS","Disco in uso da macOS","Von macOS verwendetes Laufwerk","Disco em uso pelo macOS"][lang]
        let format = ["Format","Formato","Format","Formato","Format","Formato"][lang]
        let usedTitle = ["Used","Ocupado","Utilisé","Usato","Belegt","Ocupado"][lang]
        let totalTitle = ["Total","Total","Total","Totale","Gesamt","Total"][lang]
        var rows = [PanelRow]()
        for disk in disks {
            guard let id = disk["DeviceIdentifier"] as? String, let size = disk["Size"] as? Int64, size > 0 else { continue }
            let info = (try? query(["info","-plist",id])) ?? [:]
            let model = info["MediaName"] as? String ?? id
            let bus = info["BusProtocol"] as? String ?? "—"
            let medium = (info["SolidState"] as? Bool).map { $0 ? "SSD" : "HDD" } ?? "—"
            let parts = disk["Partitions"] as? [Map] ?? []
            var formats = [String](), used:Int64 = 0, measured = false, complete = true
            for part in parts.isEmpty ? [disk] : parts {
                guard let key = part["DeviceIdentifier"] as? String else { complete=false; continue }
                if ["EFI","Microsoft Reserved","Windows Recovery","Apple_Boot","Apple_APFS_ISC","Apple_APFS_Recovery"].contains(str(part,"Content")) { continue }
                let capacity:Int64?, free:Int64?
                if let container = containers.first(where:{ c in
                    (c["PhysicalStores"] as? [Map] ?? []).contains { str($0,"DeviceIdentifier") == key }
                }) {
                    formats.append("APFS")
                    guard (container["PhysicalStores"] as? [Map])?.count == 1 else { complete=false; continue }
                    capacity = container["CapacityCeiling"] as? Int64
                    free = container["CapacityFree"] as? Int64
                } else if let volume = volumes.first(where:{str($0,"bsd_name") == key}) {
                    let fs = str(volume,"file_system")
                    formats.append(fs.lowercased()=="exfat" ? "exFAT" : fs)
                    capacity = volume["size_in_bytes"] as? Int64
                    free = volume["free_space_in_bytes"] as? Int64
                } else { complete=false; continue }
                guard let cap=capacity, let avail=free, cap>0, avail>=0, avail<=cap, cap-avail<=size-used else { complete=false; continue }
                used += cap-avail
                measured=true
            }
            let fs = formats.isEmpty ? "—" : Set(formats).sorted().joined(separator:" / ")
            let total = ByteCountFormatter.string(fromByteCount:size,countStyle:.file)
            let amount = measured && complete ? ByteCountFormatter.string(fromByteCount:used,countStyle:.file) : "—"
            let details = [id+"   ·   "+medium+"   ·   "+bus+"   ·   "+fs, totalTitle+"  "+total+"     ·     "+usedTitle+"  "+amount]
            var row = PanelRow(id:id,name:model,a:fs,b:total,c:amount,detail:details,symbol:info["Internal"] as? Bool == true ? "internaldrive" : "externaldrive")
            row.bootDisk = stores.contains(id) || parts.contains { stores.contains(str($0,"DeviceIdentifier")) } || root["ParentWholeDisk"] as? String == id
            if row.bootDisk { row.detail[0] += "   ·   "+active }
            if measured && complete { row.fraction=Double(used)/Double(size) }
            rows.append(row)
        }
        return PanelData(headers:[w[8],format,totalTitle,usedTitle],rows:rows,note:rows.contains(where:{$0.bootDisk}) ? active : "")
    }
    static func thunderbolt(_ buses:[Map],_ w:[String])->PanelData {
        let lang=panelText.firstIndex(of:w) ?? 0
        let t=auditTerms18[lang]
        let absent=["No Thunderbolt or USB4 buses","Sin buses Thunderbolt ni USB4","Aucun bus Thunderbolt ou USB4","Nessun bus Thunderbolt o USB4","Keine Thunderbolt- oder USB4-Busse","Sem barramentos Thunderbolt ou USB4"][lang]
        let speed=["Speed","Velocidad","Vitesse","Velocità","Tempo","Velocidade"][lang]
        var rows=[PanelRow]()
        func visit(_ entry:Map,_ bus:String,_ parent:String) {
            guard entry["Thunderbolt"] as? String != "no_hardware" else {return}
            func value(_ d:Map,_ keys:[String])->String {
                for key in keys where str(d,key) != "—" {return masked(str(d,key))}
                return "—"
            }
            let name=value(entry,["device_name_key","_name","device_name"])
            let ports=entry.keys.sorted().filter{$0.hasPrefix("receptacle_") && entry[$0] is Map}
            let firmware=value(entry,["firmware_version_key","firmware_version","device_firmware_version_key"])
            let manufacturer=value(entry,["vendor_name_key","vendor_name"])
            let rates=ports.compactMap { key -> String? in
                guard let port=entry[key] as? Map else {return nil}
                let rate=value(port,["current_speed_key","link_speed_key"])
                return rate == "—" ? nil : rate
            }
            let rate=rates.first ?? value(entry,["current_speed_key","link_speed_key","speed"])
            let details=["Bus   "+bus+" · "+parent,t[0]+"   "+manufacturer,t[15]+"   "+firmware]
            var row=PanelRow(id:String(rows.count),name:name,a:bus,b:rate,c:firmware,detail:details)
            row.specs=details+[speed+"   "+rate]
            for key in ports {
                guard let p=entry[key] as? Map else {continue}
                let status=value(p,["receptacle_status_key","status"])
                let portRate=value(p,["current_speed_key","link_speed_key"])
                let index=key.components(separatedBy:"_").dropFirst().first ?? "—"
                row.specs.append(w[9]+" "+index+"   "+status+" · "+portRate)
            }
            rows.append(row)
            for child in entry["_items"] as? [Map] ?? [] {visit(child,bus,name)}
        }
        for (i,bus) in buses.enumerated() {visit(bus,String(i+1),w[22])}
        return PanelData(headers:[w[8],"Bus",speed,t[15]],rows:rows,note:rows.isEmpty ? absent : "")
    }
    static func bluetooth(_ w:[String])throws -> PanelData {
        let t=auditTerms18[panelText.firstIndex(of:w) ?? 0]
        let report=try profile("SPBluetoothDataType").first ?? [:]
        let d=report["controller_properties"] as? Map ?? [:]
        var list=[PanelRow]()
        let connected=report["device_connected"] as? [Map] ?? []
        let usbPort=(try? usb(w))?.rows.first(where:{$0.name.lowercased().contains("bluetooth")})?.a ?? "—"
        let driver=(try? loaded())?.keys.filter{$0.lowercased().contains("bluetooth") || $0.contains("BlueTool")}.sorted().map{String($0.split(separator:".").last ?? "")}.joined(separator:" · ") ?? ""
        if !d.isEmpty {
            let transport=str(d,"controller_transport")
            let state=["attrib_on":t[8],"attrib_off":t[9]][str(d,"controller_state")] ?? "—"
            let via=transport == "USB" ? "USB · "+usbPort : transport
            let detail=["Chipset   "+str(d,"controller_chipset")+"   ·   VID   "+str(d,"controller_vendorID"),t[15]+"   "+str(d,"controller_firmwareVersion"),driver]
            list.append(PanelRow(id:"controller",name:w[22],a:state,b:via,c:"—",detail:detail))
        }
        if !list.isEmpty {
            list[0].privateAddress=address(d["controller_address"] as? String)
            list[0].specs=[w[22]+"   "+list[0].a,w[10]+"   "+list[0].b,hiddenMAC,"Chipset   "+str(d,"controller_chipset"),t[15]+"   "+str(d,"controller_firmwareVersion"),t[1]+"   "+driver]
        }
        let lang=panelText.firstIndex(of:w) ?? 0
        let live=["Connected","Conectado","Connecté","Connesso","Verbunden","Ligado"][lang]
        let known=["Disconnected","Desconectado","Déconnecté","Disconnesso","Getrennt","Desligado"][lang]
        let services=["Services","Servicios","Services","Servizi","Dienste","Serviços"][lang]
        let levels=connected.isEmpty ? [:] : readTree("IOService").map(batteryIndex) ?? [:]
        let offline=report["device_not_connected"] as? [Map] ?? []
        var seen=Set<String>()
        for (group,status) in [(connected,live),(offline,known)] {
            for item in group {
                for name in item.keys.sorted() {
                    guard let info=item[name] as? Map else {continue}
                    if let key=info["device_address"] as? String,!key.isEmpty,!seen.insert(key.lowercased()).inserted {continue}
                    let battery=batteryText(info,connected:status==live,levels:levels)
                    let rawType=str(info,"device_minorType")
                    let kind=["Mouse":t[4],"Keyboard":t[5],"Video Display":t[6],"Mobile Phone":t[7]][rawType] ?? rawType
                    let firmware=str(info,"device_firmwareVersion")
                    let ids=str(info,"device_vendorID")+" / "+str(info,"device_productID")
                    let signal=str(info,info["device_rssi"] == nil ? "device_RSSI" : "device_rssi")
                    let features=(info["device_services"] as? [String])?.joined(separator:", ") ?? str(info,"device_services")
                    let details=["VID / PID   "+ids,t[15]+"   "+firmware,"RSSI   "+signal]
                    var row=PanelRow(id:String(list.count),name:masked(name),a:status,b:masked(kind),c:battery,detail:([t[11]+"   "+battery]+details).map(masked))
                    row.privateAddress=address(info["device_address"] as? String)
                    row.specs=([t[14]+"   "+status,t[12]+"   "+kind,hiddenMAC]+details+[t[11]+"   "+battery,services+"   "+features]).map(masked)
                    list.append(row)
                }
            }
        }
        return PanelData(headers:[w[8],t[14],t[12],t[11]],rows:list,note:connected.isEmpty ? w[23] : live+" · "+String(list.filter{$0.a == live}.count))
    }
    static func loaded() throws -> [String:String] {
        let raw=try command("/usr/bin/kmutil",["showloaded","--list-only"])
        var ids=[String:String]()
        for line in String(decoding:raw,as:UTF8.self).split(separator:"\n") {
            let fields=line.split(whereSeparator:{$0.isWhitespace})
            guard fields.count>6,Int(fields[0]) != nil,!fields[5].hasPrefix("com.apple.") else {continue}
            ids[String(fields[5])]=String(fields[6]).trimmingCharacters(in:CharacterSet(charactersIn:"()"))
        }
        return ids
    }
    static func kexts(_ w:[String])throws -> PanelData {
        let active=try loaded()
        var installed=[String:(String,String)]()
        let fm=FileManager.default
        let directories=["/Library/Extensions"]+((try? fm.contentsOfDirectory(atPath:"/Volumes")) ?? []).map{"/Volumes/"+$0+"/EFI/OC/Kexts"}
        for path in directories {
            for file in (try? fm.contentsOfDirectory(atPath:path)) ?? [] where file.hasSuffix(".kext") {
                let base=path+"/"+file
                guard let bundle=Bundle(path:base),let id=bundle.bundleIdentifier,!id.hasPrefix("com.apple.") else {continue}
                installed[id]=(bundle.object(forInfoDictionaryKey:"CFBundleVersion") as? String ?? "—",base)
            }
        }
        let local = URL(fileURLWithPath:"/Applications/Hackintool.app/Contents/Resources/Kexts/kexts.plist")
        var catalog=[String:String]()
        if let bytes=try? Data(contentsOf:local),let items=try? PropertyListSerialization.propertyList(from:bytes,format:nil) as? [Map] {
            for item in items {
                if let name=item["Name"] as? String {catalog[name.lowercased()]=name}
            }
        }
        let external = !catalog.isEmpty
        if !external {
            for name in "Lilu AppleALC AirportItlwm CpuTscSync IntelBluetoothFirmware NVMeFix RealtekRTL8111 RestrictEvents SimpleHDA VirtualSMC WhateverGreen VoodooPS2Controller VoodooI2C VoodooHDA IntelMausi AppleIGB itlwm USBInjectAll USBToolBox FeatureUnlock ECEnabler HibernationFixup BrightnessKeys BrcmPatchRAM3 AirportBrcmFixup AtherosE2200Ethernet LucyRTL8125Ethernet RadeonSensor NootedRed NootRX CpuFriend FakeSMC".split(separator:" ") {catalog[name.lowercased()]=String(name)}
        }
        var rows=[PanelRow]()
        for id in Set(active.keys).union(installed.keys) {
            let suffix=String(id.split(separator:".").last ?? "")
            let file=installed[id].map{URL(fileURLWithPath:$0.1).deletingPathExtension().lastPathComponent} ?? suffix
            guard let title=catalog[file.lowercased()] ?? catalog[suffix.lowercased()] else {continue}
            let status=active[id] == nil ? w[20] : w[19]
            rows.append(PanelRow(id:id,name:title,a:active[id] ?? installed[id]?.0 ?? "—",b:status,c:id,detail:[id,installed[id]?.1 ?? "kmutil · "+w[19],w[27]+"   "+(active[id] ?? installed[id]?.0 ?? "—")]))
        }
        rows.sort{$0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending}
        let source = external ? "Hackintool" : "IOViewExplorer"
        return PanelData(headers:["Kext",w[27],auditTerms18[panelText.firstIndex(of:w) ?? 0][14],["Bundle ID","Identificador","Identifiant","Identificatore","Kennung","Identificador"][panelText.firstIndex(of:w) ?? 0]],rows:rows,note:source+" · "+w[20])
    }
    static func sound(_ w:[String])throws -> PanelData {
        var rows=[PanelRow]()
        let tree=readTree("IOService")?.all ?? []
        let hdef=tree.first{$0.name.hasPrefix("HDEF")}
        let audio=(try? loaded()) ?? [:]
        let drivers=audio.keys.sorted().compactMap { key -> String? in
            guard let name=key.split(separator:".").last, ["simplehda","applealc","voodoohda","applealcu"].contains(name.lowercased()),let version=audio[key] else {return nil}
            return String(name)+".kext v"+version
        }.joined(separator:" · ")
        func number(_ entry:Entry?,_ k:String)->Int? { FBPort.number(FBPort.prop(entry,k)) }
        for codec in tree where codec.kind == "IOHDACodecDevice" {
            let id=FBPort.hex(number(codec,"IOHDACodecVendorID"),8)
            let rev=FBPort.hex(number(codec,"IOHDACodecRevisionID"),8)
            let parent=tree.last{codec.id.hasPrefix($0.id+"/") && $0.depth == codec.depth-1}
            let device=tree.first{codec.id.hasPrefix($0.id+"/") && ($0.name.hasPrefix("HDEF") || $0.name.hasPrefix("HDAU"))}
            let layout=number(device,"layout-id").map(String.init) ?? "—"
            let alc=number(device,"alc-layout-id").map(String.init) ?? "—"
            let title=id.hasPrefix("0x10EC") ? "Realtek ALC"+String(id.suffix(3)) : id.hasPrefix("0x8086") ? "Intel HDA" : codec.name
            rows.append(PanelRow(id:codec.id,name:title,a:"Codec",b:id,c:"Rev. "+rev,detail:[(parent?.name ?? "HDA")+"   ·   layout-id  "+layout+"   ·   alc-layout-id  "+alc,drivers,codec.path],symbol:"cpu"))
        }
        let groups=try profile("SPAudioDataType")
        for group in groups {
            for item in group["_items"] as? [Map] ?? [] {
                let input=item["coreaudio_device_input"] != nil
                let route=input ? "input" : "output"
                let star=str(item,"coreaudio_default_audio_"+route+"_device")=="spaudio_yes" ? "★ " : ""
                let transport=str(item,"coreaudio_device_transport").replacingOccurrences(of:"coreaudio_device_type_",with:"")
                let rate=str(item,"coreaudio_device_srate")+" Hz"
                let channel=str(item,"coreaudio_device_"+route)
                let detail=[str(item,"coreaudio_device_manufacturer")+"   ·   "+transport+"   ·   "+channel+" ch",str(item,"coreaudio_"+route+"_source")+"   ·   "+rate,drivers]
                rows.append(PanelRow(id:String(rows.count),name:star+str(item,"_name"),a:w[input ? 29:30],b:transport,c:rate,detail:detail,symbol:input ? "mic":"speaker.wave.2"))
            }
        }
        return PanelData(headers:[w[8],"I/O",w[10]+" / Codec","Hz / Rev."],rows:rows,note:drivers.isEmpty ? (hdef?.name ?? "Core Audio") : auditTerms18[panelText.firstIndex(of:w) ?? 0][16]+" · "+drivers)
    }
}

enum NetworkOrder {
    static func preferred(_ id:String,_ current:[String])->[String] {
        guard current.contains(id) else {return current}
        return [id]+current.filter{$0 != id}
    }
    static func setFirst(_ id:String) throws {
        var authorization:AuthorizationRef?
        guard AuthorizationCreate(nil,nil,[],&authorization)==errAuthorizationSuccess,let auth=authorization else {throw Archive.Failure.invalid}
        defer { AuthorizationFree(auth,[]) }
        guard let prefs=SCPreferencesCreateWithAuthorization(nil,"IOViewExplorer" as CFString,nil,auth),
              SCPreferencesLock(prefs,false) else {throw NSError(domain:NSOSStatusErrorDomain,code:Int(SCError()))}
        defer {SCPreferencesUnlock(prefs)}
        guard let set=SCNetworkSetCopyCurrent(prefs),let ids=SCNetworkSetGetServiceOrder(set) as? [String],
              ids.contains(id),let service=SCNetworkServiceCopy(prefs,id as CFString),SCNetworkServiceGetEnabled(service),
              SCNetworkSetSetServiceOrder(set,preferred(id,ids) as CFArray),
              SCPreferencesCommitChanges(prefs),SCPreferencesApplyChanges(prefs) else {throw NSError(domain:NSOSStatusErrorDomain,code:Int(SCError()))}
    }
    static func rows(_ w:[String])throws -> PanelData {
        guard let prefs=SCPreferencesCreate(nil,"IOViewExplorer" as CFString,nil),
              let set=SCNetworkSetCopyCurrent(prefs),
              let order=SCNetworkSetGetServiceOrder(set) as? [String] else {throw Archive.Failure.invalid}
        let t=auditTerms18[panelText.firstIndex(of:w) ?? 0]
        let nw=netWords[panelText.firstIndex(of:w) ?? 0]
        let nodes=readTree("IOService")?.all ?? []
        let global=SCDynamicStoreCopyValue(nil,"State:/Network/Global/IPv4" as CFString) as? [String:Any]
        var list=[PanelRow]()
        for (i,key) in order.enumerated() {
            guard let s=SCNetworkServiceCopy(prefs,key as CFString),let iface=SCNetworkServiceGetInterface(s) else {continue}
            let bsd=SCNetworkInterfaceGetBSDName(iface) as String? ?? "—"
            let name=SCNetworkServiceGetName(s) as String? ?? bsd
            let active=global?["PrimaryService"] as? String == key
            let state=SCDynamicStoreCopyValue(nil,("State:/Network/Service/"+key+"/IPv4") as CFString) as? [String:Any] ?? [:]
            let ip=(state["Addresses"] as? [String])?.first ?? "—"
            let router=state["Router"] as? String ?? "—"
            let dns=SCDynamicStoreCopyValue(nil,("State:/Network/Service/"+key+"/DNS") as CFString) as? [String:Any]
            let servers=(dns?["ServerAddresses"] as? [String])?.joined(separator:", ") ?? "—"
            let detail=["IPv4   "+ip+"   ·   "+t[3]+"   "+router,"DNS   "+servers,w[28]+"   "+String(i+1)]
            let wifi=SCNetworkInterfaceGetInterfaceType(iface) == kSCNetworkInterfaceTypeIEEE80211
            let type=wifi ? "Wi-Fi" : (SCNetworkInterfaceGetInterfaceType(iface) as String? ?? "—")
            let state6=SCDynamicStoreCopyValue(nil,("State:/Network/Service/"+key+"/IPv6") as CFString) as? [String:Any]
            let ip6=(state6?["Addresses"] as? [String])?.first ?? "—"
            var linkActive:Bool?
            var media="—"
            var mac=SCNetworkInterfaceGetHardwareAddressString(iface) as String?
            if bsd.hasPrefix("en"),let raw=try? PanelData.command("/sbin/ifconfig",[bsd]) {
                let lines=String(decoding:raw,as:UTF8.self).components(separatedBy:"\n")
                if let status=lines.first(where:{$0.contains("status:")}) {linkActive=status.trimmingCharacters(in:.whitespaces)=="status: active"}
                if let ether=lines.first(where:{$0.trimmingCharacters(in:.whitespaces).hasPrefix("ether ")}) {
                    mac=ether.split(whereSeparator:{$0.isWhitespace}).dropFirst().first.map(String.init)
                }
                if let line=lines.first(where:{$0.contains("media:")}) {
                    media=line.components(separatedBy:"media:").last?.trimmingCharacters(in:.whitespaces) ?? "—"
                }
            }
            var row=PanelRow(id:key,name:PanelData.masked(name),a:bsd,b:ip,c:active ? "★ "+w[21] : String(i+1),detail:detail.map(PanelData.masked),symbol:wifi ? "wifi":"network",priority:i>0 && SCNetworkServiceGetEnabled(s))
            row.specs=([w[10]+"   "+type,"BSD   "+bsd,PanelData.hiddenMAC,"IPv4   "+ip,"IPv6   "+ip6,t[3]+"   "+router,"DNS   "+servers,t[2]+"   "+media.replacingOccurrences(of:"autoselect",with:t[13]),w[28]+"   "+String(i+1)]).map(PanelData.masked)
            row.privateAddress=PanelData.address(mac)
            row.b=nw[(ip != "—" || ip6 != "—") ? 2 : 3]
            let interface=nodes.first{$0.name==bsd}
            let ancestors=nodes.filter{interface?.id.hasPrefix($0.id+"/")==true}.reversed()
            let model=ancestors.compactMap{FBPort.text(FBPort.prop($0,"IOModel"))}.first ?? ancestors.compactMap{FBPort.text(FBPort.prop($0,"model"))}.first ?? ancestors.first?.kind ?? "—"
            let driver=ancestors.compactMap{FBPort.text(FBPort.prop($0,"CFBundleIdentifier"))}.first ?? "—"
            row.specs.insert(nw[4]+"   "+PanelData.masked(model),at:2)
            row.specs.insert(nw[5]+"   "+PanelData.masked(driver.components(separatedBy:".").last ?? driver),at:3)
            let labels=linkLabels[panelText.firstIndex(of:w) ?? 0]
            let driverName=driver.components(separatedBy:".").last ?? driver
            row.linkFields=[(labels[0],type),(labels[1],bsd),(nw[4],model),(nw[5],driverName)]
            if wifi {
                let radio=CWWiFiClient.shared().interface(withName:bsd)
                let channel=radio?.wlanChannel().map { ch -> String in
                    let band=[1:"2.4 GHz",2:"5 GHz",3:"6 GHz"][Int(ch.channelBand.rawValue)]
                    let width=[1:"20 MHz",2:"40 MHz",3:"80 MHz",4:"160 MHz"][Int(ch.channelWidth.rawValue)]
                    let info=[band,width].compactMap{$0}.joined(separator:", ")
                    return String(ch.channelNumber)+(info.isEmpty ? "" : " ("+info+")")
                } ?? "—"
                let rate=radio?.transmitRate() ?? 0
                let ssid=PanelData.masked(radio?.ssid() ?? "—")
                let phy=radio?.activePHYMode().rawValue ?? 0
                let modes=[0:"—",1:"802.11a",2:"802.11b",3:"802.11g",4:"802.11n",5:"802.11ac",6:"802.11ax",7:"802.11be"]
                let speed=rate>0 ? String(format:"%g Mbps",rate):"—"
                row.linkFields += [(labels[2],modes[Int(phy)] ?? "—"),(nw[6],channel),(labels[3],speed)]
                row.specs += [nw[8]+"   "+ssid,nw[6]+"   "+channel,"PHY   "+(modes[Int(phy)] ?? "—"),nw[7]+"   "+(rate>0 ? String(format:"%g Mbps",rate):"—")]
            }
            if type=="Ethernet" {
                let key=["Link speed","Velocidad del enlace","Vitesse de liaison","Velocità del collegamento","Verbindungsgeschwindigkeit","Velocidade da ligação"][panelText.firstIndex(of:w) ?? 0]
                let bits=ancestors.compactMap{FBPort.number(FBPort.prop($0,"IOLinkSpeed"))}.first
                let speed=PanelData.linkSpeed(bits,media,active:linkActive ?? (row.b==nw[2]))
                row.linkFields.append((key,speed))
                row.specs.append(key+"   "+speed)
            }
            row.linkFields += [(labels[4],ip),(labels[5],router)]
            row.linkFields=row.linkFields.map{($0.0,PanelData.masked($0.1))}
            list.append(row)
        }
        return PanelData(headers:[w[8],"BSD",t[14],w[28]],rows:list)
    }
}


let updateWords = [
"Check updates|Current|Update available|Unverified|Local version newer|Downloads",
"Buscar actualizaciones|Al día|Actualizar|Sin verificar|Versión local superior|Descargas",
"Vérifier les mises à jour|À jour|Mise à jour|Non vérifié|Version locale supérieure|Téléchargements",
"Cerca aggiornamenti|Aggiornato|Aggiornare|Non verificato|Versione locale superiore|Download",
"Updates suchen|Aktuell|Update verfügbar|Ungeprüft|Lokale Version neuer|Downloads",
"Procurar atualizações|Atualizado|Atualizar|Não verificado|Versão local superior|Transferências"].map{$0.components(separatedBy:"|")}

enum KextRelease {
    static let sources = [
        "lilu":"acidanthera/Lilu","applealc":"acidanthera/AppleALC",
        "whatevergreen":"acidanthera/WhateverGreen","restrictevents":"acidanthera/RestrictEvents",
        "virtualsmc":"acidanthera/VirtualSMC","nvmefix":"acidanthera/NVMeFix",
        "cputscsync":"acidanthera/CpuTscSync","intelmausi":"acidanthera/IntelMausi",
        "brcmpatchram3":"acidanthera/BrcmPatchRAM","simplehda":"laobamac/SimpleHDA",
        "airportitlwm":"OpenIntelWireless/itlwm","itlwm":"OpenIntelWireless/itlwm",
        "intelbluetoothfirmware":"OpenIntelWireless/IntelBluetoothFirmware",
        "realtekrtl8111":"Mieze/RTL8111_driver_for_OS_X"
    ]
    static func version(_ raw:String)->[Int]? {
        let v=raw.first?.lowercased()=="v" ? String(raw.dropFirst()) : raw
        let fields=v.components(separatedBy:".")
        guard (2...4).contains(fields.count),fields.allSatisfy({!$0.isEmpty && $0.allSatisfy{$0.isNumber} && Int($0) != nil}) else {return nil}
        return fields.compactMap{Int($0)} + Array(repeating:0,count:4-fields.count)
    }
    static func status(_ local:String,_ remote:String)->Int {
        guard let a=version(local),let b=version(remote) else {return 3}
        return a==b ? 1 : a.lexicographicallyPrecedes(b) ? 2 : 4
    }
    static func fetch(_ names:[String]) async -> [String:String] {
        let projects=Set(names.compactMap{sources[$0.lowercased()]})
        return await withTaskGroup(of:(String,String?).self) { group in
            for repo in projects {
                group.addTask {
                    let url=URL(string:"https://api.github.com/repos/"+repo+"/releases/latest")!
                    var req=URLRequest(url:url,timeoutInterval:12)
                    req.setValue("IOViewExplorer",forHTTPHeaderField:"User-Agent")
                    guard let (bytes,response)=try? await URLSession.shared.data(for:req),
                          (response as? HTTPURLResponse)?.statusCode == 200,
                          let json=try? JSONSerialization.jsonObject(with:bytes) as? [String:Any],
                          json["draft"] as? Bool == false,json["prerelease"] as? Bool == false,
                          let tag=json["tag_name"] as? String,version(tag) != nil else {return (repo,nil)}
                    return (repo,tag)
                }
            }
            var result=[String:String]()
            for await (key,value) in group {result[key]=value}
            return result
        }
    }
}

let auditTerms18 = [
"Vendor|Driver|Link|Router|Mouse|Keyboard|Display|Phone|On|Off|OK|Battery|Type|Automatic|State|Firmware|Loaded",
"Fabricante|Controlador|Enlace|Puerta de enlace|Ratón|Teclado|Pantalla|Teléfono|Activado|Desactivado|Aceptar|Batería|Tipo|Automático|Estado|Firmware|En memoria",
"Fabricant|Pilote|Liaison|Passerelle|Souris|Clavier|Écran|Téléphone|Activé|Désactivé|OK|Batterie|Type|Automatique|État|Micrologiciel|En mémoire",
"Produttore|Driver|Collegamento|Gateway|Mouse|Tastiera|Schermo|Telefono|Attivo|Disattivo|OK|Batteria|Tipo|Automatico|Stato|Firmware|In memoria",
"Hersteller|Treiber|Verbindung|Gateway|Maus|Tastatur|Bildschirm|Telefon|Ein|Aus|OK|Batterie|Typ|Automatisch|Status|Firmware|Geladen",
"Fabricante|Controlador|Ligação|Gateway|Rato|Teclado|Ecrã|Telefone|Ativo|Inativo|OK|Bateria|Tipo|Automático|Estado|Firmware|Em memória"
].map{$0.components(separatedBy:"|")}

let netWords = [
"Show MAC|Hide MAC|Connected|Disconnected|Controller|Driver|Channel|Transmit rate|Network name|Details",
"Mostrar MAC|Ocultar MAC|Conectado|No conectado|Controlador|Driver|Canal|Transmisión|Nombre de red|Detalles",
"Afficher la MAC|Masquer la MAC|Connecté|Déconnecté|Contrôleur|Pilote|Canal|Débit|Nom du réseau|Détails",
"Mostra MAC|Nascondi MAC|Connesso|Disconnesso|Controller|Driver|Canale|Trasmissione|Nome rete|Dettagli",
"MAC anzeigen|MAC ausblenden|Verbunden|Getrennt|Controller|Treiber|Kanal|Datenrate|Netzwerkname|Details",
"Mostrar MAC|Ocultar MAC|Ligado|Desligado|Controlador|Driver|Canal|Transmissão|Nome da rede|Detalhes"
].map{$0.components(separatedBy:"|")}

struct PrivateMAC:View {
    let value:String?
    let lang:Int
    @State private var visible=false
    var body:some View {
        HStack(spacing:6) {
            if let value {
                Text(visible ? value : "••:••:••:••:••:••").monospaced()
                Button {visible.toggle()} label:{
                    Image(systemName:visible ? "eye":"eye.slash")
                }.buttonStyle(.plain).help(netWords[lang][visible ? 1:0]).accessibilityLabel(netWords[lang][visible ? 1:0])
            } else {Text("—")}
        }.onDisappear {visible=false}.onReceive(NotificationCenter.default.publisher(for:NSApplication.didResignActiveNotification)) { _ in visible=false }
    }
}

private let linkLabels=[
"Connection|BSD name|PHY mode|Transmit rate|IPv4 address|Router|MAC address|Primary connection",
"Conexión|Nombre BSD|Modo PHY|Velocidad de transmisión|Dirección IPv4|Router|Dirección MAC|Conexión principal",
"Connexion|Nom BSD|Mode PHY|Débit de transmission|Adresse IPv4|Routeur|Adresse MAC|Connexion principale",
"Connessione|Nome BSD|Modalità PHY|Velocità di trasmissione|Indirizzo IPv4|Router|Indirizzo MAC|Connessione principale",
"Verbindung|BSD-Name|PHY-Modus|Übertragungsrate|IPv4-Adresse|Router|MAC-Adresse|Primäre Verbindung",
"Conexão|Nome BSD|Modo PHY|Taxa de transmissão|Endereço IPv4|Roteador|Endereço MAC|Conexão principal"
].map{$0.components(separatedBy:"|")}

struct NetworkHeader:View {
    let row:PanelRow
    let lang:Int
    let open:Bool
    var body:some View {
        let connected=row.b==netWords[lang][2]
        HStack(spacing:10) {
            Image(systemName:row.symbol).foregroundStyle(.white).frame(width:24,height:24)
                .background(connected ? Color.blue : Color.gray,in:RoundedRectangle(cornerRadius:6))
            VStack(alignment:.leading,spacing:3) {
                HStack { Text(row.name).bold(); Text("("+row.a+")").font(.caption) }
                HStack(spacing:5) {
                    Circle().fill(connected ? Color.green : Color.secondary).frame(width:7,height:7)
                    Text(row.b).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if row.c.hasPrefix("★") {Text(linkLabels[lang][7]).font(.caption).foregroundStyle(.secondary)}
            Image(systemName:open ? "chevron.down":"chevron.right").foregroundStyle(.secondary)
        }.padding(.horizontal,12)
    }
}
struct LinkDetails:View {
    let row:PanelRow
    let lang:Int
    var body:some View {
        let labels=linkLabels[lang]
        VStack(alignment:.leading,spacing:6) {
            ForEach(row.linkFields.indices,id:\.self) { i in
                HStack(alignment:.top,spacing:8) {
                    Text(row.linkFields[i].0).foregroundStyle(.secondary).frame(width:185,alignment:.leading)
                    Text(row.linkFields[i].1).lineLimit(2).textSelection(.enabled)
                    Spacer()
                }
            }
            HStack(spacing:8) {
                Text(labels[6]).foregroundStyle(.secondary).frame(width:185,alignment:.leading)
                PrivateMAC(value:row.privateAddress,lang:lang)
            }
        }.padding(.leading,46).padding(.vertical,9).background(Color.secondary.opacity(0.06),in:RoundedRectangle(cornerRadius:8))
    }
}
extension PanelData {
    static func address(_ raw:String?)->String? {
        guard let raw else {return nil}
        let clean=raw.replacingOccurrences(of:"-",with:"").replacingOccurrences(of:":",with:"").uppercased()
        guard clean.count==12,clean.allSatisfy({$0.isHexDigit}),clean != "000000000000",clean != "FFFFFFFFFFFF" else {return nil}
        let chars=Array(clean)
        return stride(from:0,to:12,by:2).map{String(chars[$0...($0+1)])}.joined(separator:":")
    }
}

private let rpWords=[
"PCIe ports (RP)|Port ID|Device ID|No device detected|PCIe root port|Network|Audio|Storage|PCIe device|No RP ports found",
"Puertos PCIe (RP)|ID del puerto|ID del dispositivo|Sin dispositivo detectado|Puerto raíz PCIe|Red|Audio|Almacenamiento|Dispositivo PCIe|No se encontraron puertos RP",
"Ports PCIe (RP)|ID du port|ID du périphérique|Aucun périphérique détecté|Port racine PCIe|Réseau|Audio|Stockage|Périphérique PCIe|Aucun port RP trouvé",
"Porte PCIe (RP)|ID porta|ID dispositivo|Nessun dispositivo rilevato|Porta radice PCIe|Rete|Audio|Archiviazione|Dispositivo PCIe|Nessuna porta RP trovata",
"PCIe-Ports (RP)|Port-ID|Geräte-ID|Kein Gerät erkannt|PCIe-Root-Port|Netzwerk|Audio|Speicher|PCIe-Gerät|Keine RP-Ports gefunden",
"Portas PCIe (RP)|ID da porta|ID do dispositivo|Nenhum dispositivo detetado|Porta raiz PCIe|Rede|Áudio|Armazenamento|Dispositivo PCIe|Nenhuma porta RP encontrada"
].map{$0.components(separatedBy:"|")}

extension PanelData {
    static func rootPorts(_ nodes:[Entry],_ w:[String])->PanelData {
        let t=rpWords[panelText.firstIndex(of:w) ?? 0]
        var rows=[PanelRow]()
        func isRP(_ n:Entry)->Bool {
            let base=n.name.prefix(while:{$0 != "@"})
            return base.count==4 && base.hasPrefix("RP") && base.suffix(2).allSatisfy{$0.isHexDigit}
        }
        func pciID(_ n:Entry)->String? {
            guard let vendor=FBPort.number(FBPort.prop(n,"vendor-id")),let device=FBPort.number(FBPort.prop(n,"device-id")) else {return nil}
            return String(format:"%04X:%04X",vendor & 65535,device & 65535)
        }
        let active=nodes.filter(isRP)
        func base(_ port:Entry)->String {String(port.name.prefix{$0 != "@"})}
        for port in active {
            let pid=pciID(port) ?? ""
            func visit(_ n:Entry) {
                guard !isRP(n) else {return}
                let code=(FBPort.number(FBPort.prop(n,"class-code")) ?? 0) >> 8
                if let id=pciID(n),code != 0x0604,n.kind=="IOPCIDevice" || code>0 {
                    let disk = code == 0x0108 ? n.all.lazy.compactMap { child -> String? in
                        let characteristics=FBPort.prop(child,"Device Characteristics") as? [String:Any]
                        return characteristics?["Product Name"] as? String
                    }.first : nil
                    let model=disk ?? FBPort.text(FBPort.prop(n,"model")) ?? n.name
                    let label:String
                    switch code {
                    case 0x0108: label="NVMe"
                    case 0x0106: label="SATA"
                    case 0x0200: label="Ethernet"
                    case 0x0280:
                        let wifi=(model+" "+n.all.map{$0.kind}.joined(separator:" ")).lowercased()
                        label=["wireless","80211","802.11","airport","wi-fi","wifi"].contains(where:wifi.contains) ? "Wi-Fi" : t[5]
                    case 0x0300,0x0302,0x0380: label="GPU"
                    case 0x0401,0x0403: label=t[6]
                    case 0x0c03: label="USB"
                    default: label=code>>8==1 ? t[7] : t[8]
                    }
                    let acpi=FBPort.text(FBPort.prop(n,"acpi-path")) ?? "—"
                    let details=[port.name+" · "+model,"ACPI   "+acpi,n.path]
                    var row=PanelRow(id:n.id,name:base(port),a:pid,b:label+" · "+model,c:id,detail:details)
                    row.specs=[t[4]+"   "+port.name,t[1]+"   "+pid,w[8]+"   "+label+" · "+model,t[2]+"   "+id,"ACPI   "+acpi,"IOService   "+n.path]
                    rows.append(row)
                    return
                }
                for child in n.children {visit(child)}
            }
            for child in port.children {visit(child)}
        }
        rows.sort{$0.name.localizedStandardCompare($1.name) == .orderedAscending}
        let acpiPorts=readTree("IOACPIPlane")?.all.filter(isRP) ?? []
        let declared=Set((active+acpiPorts).map(base))
        return PanelData(headers:[w[9],t[1],w[8],t[2]],rows:rows,note:rows.isEmpty ? t[3] : "",rpDetected:declared)
    }

    static func percent(_ value:Any?)->Int? {
        let n:Int?
        if let s=value as? String { n=Int(s.trimmingCharacters(in:CharacterSet(charactersIn:" %\t\n"))) }
        else {n=FBPort.number(value)}
        guard let n,(0...100).contains(n) else {return nil}
        return n
    }
    static func batteryIndex(_ root:Entry)->[String:Int] {
        var levels=[String:Int]()
        func visit(_ n:Entry,_ parents:[Entry]) {
            if let level=percent(FBPort.prop(n,"BatteryPercent")) ?? percent(FBPort.prop(n,"BatteryLevel")) {
                for candidate in [n]+parents.prefix(3) {
                    var found=false
                    for key in ["DeviceAddress","BluetoothDeviceAddress","BD_ADDR","SerialNumber","Address"] {
                        let value=FBPort.prop(candidate,key)
                        let raw:String?
                        if let bytes=value as? Data,bytes.count==6 {raw=bytes.map{String(format:"%02X",$0)}.joined()}
                        else {raw=FBPort.text(value)}
                        if let mac=address(raw) {levels[mac]=level;found=true;break}
                    }
                    if found {break}
                }
            }
            for child in n.children {visit(child,[n]+parents.prefix(2))}
        }
        visit(root,[])
        return levels
    }
    static func batteryText(_ info:Map,connected:Bool,levels:[String:Int])->String {
        guard connected else {return "—"}
        let values=info.keys.filter{$0.hasPrefix("device_battery")}.sorted().compactMap{percent(info[$0])}
        if !values.isEmpty {return values.map{String($0)+"%"}.joined(separator:" / ")}
        guard let mac=address(info["device_address"] as? String),let level=levels[mac] else {return "—"}
        return String(level)+"%"
    }
    static func linkSpeed(_ bits:Int?,_ media:String,active:Bool)->String {
        guard active else {return "—"}
        var mbps=Double(bits ?? 0)/1_000_000
        if let range=media.range(of:#"[0-9]+(?:\.[0-9]+)?[gG]?(?=[bB][aA][sS][eE])"#,options:.regularExpression) {
            let rate=String(media[range]).lowercased()
            if let parsed=Double(rate.replacingOccurrences(of:"g",with:"")) {mbps=parsed*(rate.hasSuffix("g") ? 1000 : 1)}
        }
        guard mbps>0 else {return "—"}
        return mbps>=1000 ? String(format:"%g Gbps",mbps/1000) : String(format:"%g Mbps",mbps)
    }
}

private let hsLabels=[
"occupied|detected|No device|Not reported",
"ocupados|detectados|Sin dispositivo|Sin datos",
"occupés|détectés|Sans périphérique|Non signalé",
"occupati|rilevati|Senza dispositivo|Non rilevato",
"belegt|erkannt|Ohne Gerät|Keine Daten",
"ocupados|detetados|Sem dispositivo|Sem dados"
].map{$0.components(separatedBy:"|")}

private struct PortOverview:View {
    let detected,active:Set<String>
    let scale:[String]
    let lang:Int
    var body:some View {
        let labels=hsLabels[lang]
        VStack(spacing:4) {
            ScrollView(.horizontal,showsIndicators:scale.count>20) {
                HStack(spacing:2) {
                    ForEach(scale,id:\.self) { name in
                        let state=active.contains(name) ? 0 : detected.contains(name) ? 2 : 3
                        PortIndicator(name:name,status:state,caption:labels[state])
                    }
                }.padding(1)
            }.frame(height:scale.count>20 ? 33 : 21)
            PortLegend(labels:labels)
        }
    }
}

private struct PortLegend:View {
    let labels:[String]
    var showMissing=true
    var body:some View {
        HStack(spacing:6) {
            Circle().fill(Color.green).frame(width:7,height:7)
            Text(labels[0].capitalized)
            RoundedRectangle(cornerRadius:2).stroke(Color.secondary).frame(width:10,height:8).padding(.leading,10)
            Text(labels[2])
            if showMissing {
                RoundedRectangle(cornerRadius:2).fill(Color.secondary.opacity(0.22)).frame(width:10,height:8).padding(.leading,10)
                Text(labels[3])
            }
        }.font(.caption).foregroundStyle(.secondary)
    }
}

struct USBPortInfo:Identifiable {
    let id,controller,name,original:String
    let number:Int?
    let location:String
    var occupied=false
    var description:String {
        let alias=name==original ? "" : " (IORegistry: "+original+")"
        return [controller,name+alias,FBPort.hex(number,2),location].joined(separator:" · ")
    }
    static func normalized(_ raw:String)->String? {
        let upper=raw.uppercased()
        for prefix in ["SSP","SS","HS"] where upper.hasPrefix(prefix) {
            let suffix=upper.dropFirst(prefix.count)
            guard !suffix.isEmpty,suffix.count<=3,suffix.allSatisfy({$0.isHexDigit}) else {return nil}
            if let n=Int(suffix) {return prefix+String(format:"%02d",n)}
            return upper
        }
        return nil
    }
    static func label(_ base:String,_ path:String?,_ number:Int?)->String {
        let fallback=normalized(base) ?? base
        guard let leaf=path?.split(separator:"/").last else {return fallback}
        let parts=leaf.split(separator:"@")
        guard let raw=parts.first,let acpi=normalized(String(raw)) else {return fallback}
        if parts.count>1,let number,let address=Int(parts[1],radix:16),address != number {return fallback}
        return acpi
    }
    var family:String {
        guard Self.normalized(name) != nil else {return "USB"}
        return name.hasPrefix("HS") ? "HS" : "SS"
    }
}

private struct USBOverview:View {
    let ports:[USBPortInfo]
    let lang:Int
    var body:some View {
        let labels=hsLabels[lang]
        let multiple=Set(ports.map(\.controller)).count>1
        VStack(alignment:.leading,spacing:4) {
            ForEach(["HS","SS","USB"],id:\.self) { family in
                let group=ports.filter{$0.family==family}
                if !group.isEmpty {
                    ScrollView(.horizontal,showsIndicators:true) {
                        HStack(spacing:3) {
                            ForEach(group) { port in
                                let state=port.occupied ? 0 : 2
                                let title=multiple ? port.controller+" · "+port.name : port.name
                                PortIndicator(name:title,status:state,caption:labels[state]+" · "+port.description)
                            }
                        }.padding(1)
                    }.frame(height:26)
                }
            }
            PortLegend(labels:labels,showMissing:false).frame(maxWidth:.infinity)
        }
    }
}

private struct PortIndicator:View {
    let name:String
    let status:Int
    let caption:String
    var body:some View {
        let fill:Color = status == 0 ? Color.green.opacity(0.35) : Color.secondary.opacity(0.06)
        let stroke:Color = status == 2 ? Color.secondary : Color.clear
        let color:Color = status == 3 ? Color.secondary : Color.primary
        let label=name+" · "+caption
        return Text(name).font(.system(size:10,weight:.medium,design:.monospaced))
            .foregroundColor(color).padding(.horizontal,4).frame(minWidth:34,minHeight:19)
            .background(RoundedRectangle(cornerRadius:4).fill(fill))
            .overlay(RoundedRectangle(cornerRadius:4).stroke(stroke))
            .help(Text(label)).accessibilityLabel(Text(label))
    }
}
