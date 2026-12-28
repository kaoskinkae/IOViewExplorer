import Combine
import AppKit
import SwiftUI
import IOKit
import UniformTypeIdentifiers

let fbWords = [
"Displays and framebuffer|Framebuffer audit|Port|Type|Name|Built-in|Aspect|Physical label|Connect or disconnect one display at a time, then label the port that changed.|Export ZIP|Include raw EDID (may contain serial numbers)|No display detected|Unknown|Changes|Yes|No|Unable to read IOService|Manual label|No framebuffer or display found|Connected|Disconnected|Modified|Refresh|Monitor|The report includes display names, paths and manual labels.|External",
"Monitores y framebuffer|Auditoría de framebuffer|Puerto|Tipo|Nombre|Interno|Aspecto|Nombre físico|Conecta o desconecta un monitor cada vez y nombra el puerto que cambie.|Exportar ZIP|Incluir EDID original (puede contener números de serie)|Sin monitor detectado|Desconocido|Cambios|Sí|No|No se pudo leer IOService|Nombre manual|No se detectaron pantallas ni framebuffers|Conectado|Desconectado|Modificado|Actualizar|Monitor|El informe incluye nombres de pantalla, rutas y etiquetas manuales.|Externo",
"Écrans et framebuffer|Audit du framebuffer|Port|Type|Nom|Interne|Format|Nom physique|Branchez ou débranchez un écran à la fois et nommez le port qui change.|Exporter ZIP|Inclure les EDID bruts (numéros de série possibles)|Aucun écran détecté|Inconnu|Changements|Oui|Non|Lecture IOService impossible|Nom manuel|Aucun écran ni framebuffer|Connecté|Déconnecté|Modifié|Actualiser|Écran|Le rapport inclut les noms, chemins et étiquettes.|Externe",
"Monitor e framebuffer|Audit framebuffer|Porta|Tipo|Nome|Interno|Formato|Nome fisico|Collega o scollega un monitor alla volta e assegna un nome alla porta che cambia.|Esporta ZIP|Includi EDID originale (possibili numeri di serie)|Nessun monitor rilevato|Sconosciuto|Modifiche|Sì|No|Lettura IOService fallita|Nome manuale|Nessun monitor o framebuffer|Connesso|Disconnesso|Modificato|Aggiorna|Monitor|Il rapporto include nomi, percorsi ed etichette.|Esterno",
"Monitore und Framebuffer|Framebuffer-Prüfung|Port|Typ|Name|Intern|Format|Anschlussname|Jeweils einen Monitor anschließen oder trennen und den geänderten Port benennen.|ZIP exportieren|EDID einschließen (evtl. Seriennummern)|Kein Monitor erkannt|Unbekannt|Änderungen|Ja|Nein|IOService nicht lesbar|Manueller Name|Kein Monitor oder Framebuffer|Verbunden|Getrennt|Geändert|Aktualisieren|Monitor|Der Bericht enthält Namen, Pfade und Beschriftungen.|Extern",
"Monitores e framebuffer|Auditoria de framebuffer|Porta|Tipo|Nome|Interno|Proporção|Nome físico|Ligue ou desligue um monitor de cada vez e identifique a porta que mudou.|Exportar ZIP|Incluir EDID original (pode conter números de série)|Sem monitor detetado|Desconhecido|Alterações|Sim|Não|Falha ao ler IOService|Nome manual|Sem monitores nem framebuffers|Ligado|Desligado|Modificado|Atualizar|Monitor|O relatório inclui nomes, caminhos e etiquetas.|Externo"
].map { $0.components(separatedBy:"|") }

private let fbTabs = [
    ["Displays","Connectors","Index","Patch","Reported by macOS","Injected settings","No signal detected"],
    ["Monitores","Conectores","Índice","Parche","Datos de macOS","Configuración inyectada","Sin señal detectada"],
    ["Écrans","Connecteurs","Indice","Correctif","Données macOS","Configuration injectée","Aucun signal détecté"],
    ["Monitor","Connettori","Indice","Patch","Dati macOS","Configurazione iniettata","Nessun segnale rilevato"],
    ["Monitore","Anschlüsse","Index","Patch","macOS-Daten","Injizierte Einstellungen","Kein Signal erkannt"],
    ["Monitores","Conectores","Índice","Patch","Dados do macOS","Configuração injetada","Sem sinal detetado"]
]

// WhateverGreen kern_fb.hpp: only decode a single, unambiguous connector record.
struct FBInjection:Equatable {
    var index = "—", bus = "—", pipe = "—", flags = "—", type = "—"
    var source = "—"
    init(slot:Int,wide:Bool,read:(String)->Any?) {
        let prefix = "framebuffer-con"+String(slot)+"-"
        guard FBPort.number(read("framebuffer-patch-enable")) == 1,
              FBPort.number(read(prefix+"enable")) == 1 else { return }
        let bytes = read(prefix+"alldata") as? Data
        let width = wide ? 4 : 1
        let valid = bytes?.count == 4*width+8
        func field(_ key:String,_ offset:Int,_ length:Int) -> Int? {
            if let bytes {
                guard valid else { return nil }
                return FBPort.number(bytes.subdata(in:offset..<(offset+length)))
            }
            return FBPort.number(read(prefix+key))
        }
        if let n = field("index",0,width) {
            index = String(wide ? Int(Int32(truncatingIfNeeded:n)) : Int(Int8(truncatingIfNeeded:n)))
        }
        bus = FBPort.hex(field("busid",width,width),2)
        pipe = FBPort.hex(field("pipe",2*width,width),2)
        type = FBPort.hex(field("type",4*width,4),8)
        flags = FBPort.hex(field("flags",4*width+4,4),8)
        source = prefix+(bytes == nil ? "*" : "alldata")
    }
    init() {}
}

struct FBPort: Identifiable, Equatable {
    let id:String
    var gpu = "—", driver = "—", pci = "—", acpi = "—", platform = "—", gpuIDs = "—"
    var patch = FBInjection()
    var typeSource = "—"
    // The EDID describes the display input, possibly beyond an adapter.
    static func inputType(_ data:Data?) -> String? {
        guard let d=data.map({Array($0.prefix(128))}), d.count==128,
              d.prefix(8).elementsEqual([0,255,255,255,255,255,255,0]),
              d.reduce(UInt8(0),&+)==0, d[18]==1 else {return nil}
        if d[20]&128==0 {return "Analog"}
        guard d[19]==4 else {return "Digital"}
        return [1:"DVI",2:"HDMI-A",3:"HDMI-B",4:"MDDI",5:"DisplayPort"][Int(d[20]&15)] ?? "Digital"
    }
    mutating func resolveType(_ sources:[(String,Int?)]) {
        for (key,value) in sources {
            guard let code=value,code>0,code != 0xffffffff else {continue}
            raw=Self.hex(code,8)
            typeSource=key
            type=[2:"LVDS / eDP",4:"DVI",8:"S-Video",8192:"DVI-A",16:"VGA",1024:"DisplayPort",2048:"HDMI"][code] ?? raw
            return
        }
        if let signal=Self.inputType(edid) {
            typeSource="EDID"
            type=signal+" (EDID)"
        }
    }
    var displayPipe = "—"
    var fb = "—", port = "—", bus = "—", type = "—", raw = "—"
    var name = "—", vendor = "—", product = "—", mode = "—", aspect = "—"
    var internalPanel:Bool?
    var displayID:CGDirectDisplayID?
    var connected = false
    var edid:Data?
    var removed = false
    var changed = false
    var summary:String { [name,mode,shortName,port,type].joined(separator:"   ·   ") }
    func location(_ w:[String]) -> String {
        internalPanel.map { w[$0 ? 5 : 25] } ?? "—"
    }
    var shortName:String { fb == "—" ? "—" : "Framebuffer@"+fb }
    var framebuffer:String {
        guard driver != "—" else { return "—" }
        return id.split(separator:"/").last.map(String.init) ?? driver
    }
    static func number(_ value:Any?) -> Int? {
        if let n = value as? NSNumber { return n.intValue }
        guard let d = value as? Data, !d.isEmpty, d.count <= 4 else { return nil }
        return d.reversed().reduce(0){ $0*256 + Int($1) }
    }
    static func hex(_ value:Int?,_ digits:Int = 4) -> String {
        guard let value else { return "—" }
        return String(format:"0x%0*X",Int32(digits),Int32(truncatingIfNeeded:value))
    }
    static func text(_ v:Any?) -> String? {
        let s = (v as? String) ?? (v as? Data).flatMap {String(data:$0,encoding:.utf8)}
        return s?.trimmingCharacters(in:.controlCharacters)
    }
    static func edidName(_ data:Data?) -> String? {
        guard let data, data.count >= 128 else { return nil }
        for start in stride(from:54,through:108,by:18) {
            if data[start..<start+5].elementsEqual([0,0,0,252,0]) {
                let name = String(decoding:data[start+5..<start+18],as:UTF8.self).trimmingCharacters(in:.whitespacesAndNewlines.union(.controlCharacters))
                if !name.isEmpty { return name }
            }
        }
        return nil
    }
    static func prop(_ e:Entry?,_ key:String) -> Any? {
        guard let e, case .live(let h) = e.ref else { return nil }
        return IORegistryEntryCreateCFProperty(h.value,key as CFString,kCFAllocatorDefault,0)?.takeRetainedValue()
    }
    static func scan() -> [FBPort]? {
        guard let root = readTree("IOService") else { return nil }
        var ports = [FBPort]()
        func visit(_ entry:Entry,_ parent:Entry?,_ gpu:Entry?) {
            guard case .live(let h) = entry.ref else { return }
            let device = IOObjectConformsTo(h.value,"IOPCIDevice") != 0 ? entry : gpu
            if IOObjectConformsTo(h.value,"IOFramebuffer") != 0 {
                let g = device ?? parent
                func num(_ key:String)->Int? { number(prop(entry,key)) }
                var row = FBPort(id:entry.path)
                row.driver = entry.kind
                row.gpu = text(prop(g,"model")) ?? g?.name ?? "—"
                row.pci = g?.path ?? "—"
                row.acpi = text(prop(g,"acpi-path")) ?? "—"
                row.platform = hex(number(prop(g,"AAPL,ig-platform-id")),8)
                row.gpuIDs = hex(number(prop(g,"vendor-id")))+" / "+hex(number(prop(g,"device-id")))
                row.fb = num("IOFBDependentIndex").map(String.init) ?? (entry.name.contains("@") ? String(entry.name.split(separator:"@").last ?? "—") : "—")
                row.port = hex(num("port-number"),2)
                row.bus = hex(num("bus-id"),2)
                if let n = num("AAPL,DisplayPipe"), n != 0xffff && n != 0xffffffff {
                    row.displayPipe = hex(n,2)
                }
                if entry.kind.contains("IntelFramebuffer"), let slot = Int(row.fb) {
                    let platform = number(prop(g,"AAPL,ig-platform-id")) ?? 0
                    row.patch = FBInjection(slot:slot,wide:(platform >> 24) == 0x8a) { prop(g,$0) }
                }
                // Radeon exposes a separate ATY provider for each AMDFramebufferVIB.
                let aty = parent?.name.hasPrefix("ATY,") == true ? parent : nil
                let slot = aty?.name.split(separator:"@").dropFirst().last.flatMap { Int($0,radix:16) }
                if row.fb=="—",let slot {row.fb=String(slot)}
                if row.port=="—" {row.port=hex(number(prop(aty,"port-number")),2)}
                if row.bus=="—" {row.bus=hex(number(prop(aty,"bus-id")),2)}
                let display = entry.all.first { node in
                    guard case .live(let link) = node.ref else { return false }
                    return IOObjectConformsTo(link.value,"IODisplay") != 0
                }
                row.connected = display != nil || num("IOFBOnline") == 1
                row.edid = prop(display,"IODisplayEDID") as? Data
                let indexed = slot.map { "@"+String($0)+",connector-type" }
                row.resolveType([("IOFramebuffer",num("connector-type")),
                                 ("ATY",number(prop(aty,"connector-type"))),
                                 (indexed ?? "",indexed.flatMap{number(prop(g,$0))}),
                                 ("IODisplay",number(prop(display,"connector-type")))])
                row.name = edidName(row.edid) ?? text(prop(display,"DisplayProductName")) ?? display?.name ?? "—"
                row.vendor = hex(number(prop(display,"DisplayVendorID")))
                row.product = hex(number(prop(display,"DisplayProductID")))
                ports.append(row)
            }
            for child in entry.children { visit(child,entry,device) }
        }
        visit(root,nil,nil)
        return ports
    }
    @MainActor static func screens(_ ports:[FBPort]) -> [FBPort] {
        var result = ports
        let screens = NSScreen.screens
        for screen in screens {
            guard let id = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value else { continue }
            let vid = CGDisplayVendorNumber(id), pid = CGDisplayModelNumber(id)
            let candidates = ports.indices.filter { ports[$0].connected && ports[$0].vendor == hex(Int(vid)) && ports[$0].product == hex(Int(pid)) }
            let identical = screens.filter { other in
                guard let n = (other.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value else { return false }
                return CGDisplayVendorNumber(n) == vid && CGDisplayModelNumber(n) == pid
            }
            var row = FBPort(id:"CoreGraphics/"+String(id))
            if candidates.count == 1 && identical.count == 1 { row = ports[candidates[0]] }
            row.connected = true
            row.displayID = id
            row.internalPanel = CGDisplayIsBuiltin(id) != 0
            row.vendor = hex(Int(vid)); row.product = hex(Int(pid))
            row.name = edidName(row.edid) ?? screen.localizedName
            if let mode = CGDisplayCopyDisplayMode(id) {
                let w = mode.pixelWidth, h = mode.pixelHeight
                var a = w, b = h
                while b != 0 { (a,b) = (b,a%b) }
                if a > 0 { row.aspect = "\(w/a):\(h/a)" }
                row.mode = "\(w) × \(h)"
                if mode.refreshRate > 0 { row.mode += String(format:" · %.2f Hz",mode.refreshRate).replacingOccurrences(of:".00 Hz",with:" Hz") }
            }
            if let i = result.firstIndex(where:{$0.id == row.id}) { result[i] = row }
            else { result.append(row) }
        }
        return result
    }
}

struct FBSession {
    var rows = [FBPort]()
    var changes = [String]()
    var started = false
    mutating func update(_ sample:[FBPort]) {
        let stamp = ISO8601DateFormatter().string(from:Date())
        let old = rows
        var next = [FBPort]()
        for var row in sample {
            let previous = old.first { $0.id == row.id }
            let was = previous?.connected ?? false
            if !row.connected && (was || previous?.removed == true) {
                row.removed = true
                row.name = previous?.name ?? "—"
                row.vendor = previous?.vendor ?? "—"
                row.product = previous?.product ?? "—"
                row.mode = previous?.mode ?? "—"
                row.aspect = previous?.aspect ?? "—"
                row.internalPanel = previous?.internalPanel
                row.edid = previous?.edid
            }
            if started {
                if was != row.connected {
                    changes.append([stamp,row.connected ? "+" : "−",row.id,row.summary].joined(separator:"  "))
                } else if was, let previous {
                    if previous.summary != row.summary || previous.edid != row.edid {
                        row.changed = true
                        changes.append([stamp,"~",row.id,previous.summary,"→",row.summary].joined(separator:"  "))
                    } else { row.changed = previous.changed }
                }
            }
            next.append(row)
        }
        for var row in old where !sample.contains(where:{$0.id == row.id}) && (row.connected || row.removed) {
            if row.connected { changes.append(stamp+"  −  "+row.id+"  "+row.summary) }
            row.connected = false; row.removed = true; row.changed = false
            next.append(row)
        }
        rows = next
        started = true
    }

    func export(_ url:URL,_ labels:[String:String],_ includeEDID:Bool) throws {
        let fm = FileManager.default
        let temp = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let dir = temp.appendingPathComponent("Framebuffer-Audit")
        try fm.createDirectory(at:dir,withIntermediateDirectories:true)
        defer { try? fm.removeItem(at:temp) }
        var records = [[String:String]]()
        for (index,r) in rows.enumerated() {
            var fields = ["Framebuffer":r.framebuffer,"IOService":r.id,"GPU":r.gpu,"Driver":r.driver,"GPU IDs":r.gpuIDs,"GPU path":r.pci,"ACPI":r.acpi,"AAPL,ig-platform-id":r.platform,"Framebuffer Index":r.fb,"Port":r.port,"Bus ID":r.bus,"Type":r.type,"connector-type":r.raw,"Display":r.name,"Vendor ID":r.vendor,"Product ID":r.product,"Mode":r.mode,"Aspect":r.aspect,"Internal":r.internalPanel.map { $0 ? "Yes" : "No" } ?? "—","Manual label":labels[r.id] ?? "","Status":r.removed ? "Disconnected (last known)" : r.connected ? "Connected" : "No display detected"]
            fields["Type source"]=r.typeSource
            fields["DisplayPipe"] = r.displayPipe
            fields["Patch source"] = r.patch.source
            fields["Patch index"] = r.patch.index
            fields["Patch Bus ID"] = r.patch.bus
            fields["Patch Pipe"] = r.patch.pipe
            fields["Patch type"] = r.patch.type
            fields["Patch flags"] = r.patch.flags
            if includeEDID, let data = r.edid {
                let folder = dir.appendingPathComponent("EDID")
                try fm.createDirectory(at:folder,withIntermediateDirectories:true)
                let file = "Display-\(index+1).bin"
                try data.write(to:folder.appendingPathComponent(file))
                fields["EDID"] = "EDID/"+file
            }
            records.append(fields)
        }
        func report(_ filename:String,_ keys:[String]) throws {
            let lines = records.map { r in keys.map { r[$0] ?? "—" }.joined(separator:"\t") }
            try ([keys.joined(separator:"\t")]+lines).joined(separator:"\n").write(to:dir.appendingPathComponent(filename),atomically:true,encoding:.utf8)
        }
        try report("GPU-Info.txt",["GPU","GPU IDs","Driver","AAPL,ig-platform-id","GPU path","ACPI"])
        try report("Connectors.txt",["Framebuffer","Framebuffer Index","Port","Bus ID","Type","Type source","connector-type","DisplayPipe","Patch source","Patch index","Patch Bus ID","Patch Pipe","Patch type","Patch flags","Display","Manual label","Status","IOService"])
        try report("Displays.txt",["Display","Vendor ID","Product ID","Mode","Aspect","Internal","Framebuffer Index","Port","Type","Type source","Status","EDID"])
        try (["+ connected | − disconnected | ~ modified | UTC"]+changes).joined(separator:"\n").write(to:dir.appendingPathComponent("Changes.txt"),atomically:true,encoding:.utf8)
        try PropertyListSerialization.data(fromPropertyList:records,format:.xml,options:0).write(to:dir.appendingPathComponent("Framebuffer.plist"))
        let zip = temp.appendingPathComponent("report.zip")
        guard try HardwareAudit.run("/usr/bin/ditto",["-c","-k","--norsrc","--keepParent",dir.path,zip.path],temp) else { throw Archive.Failure.invalid }
        try Data(contentsOf:zip).write(to:url,options:.atomic)
    }
}

@MainActor final class FBMonitor:ObservableObject {
    @Published var session = FBSession()
    @Published var selection:String?
    @Published var labels = UserDefaults.standard.dictionary(forKey:"fbLabels16") as? [String:String] ?? [:]
    @Published var technical = false
    @Published var failed = false
    var busy = false
    func refresh() {
        guard !busy else { return }
        busy = true
        DispatchQueue.global(qos:.utility).async {
            let ports = FBPort.scan()
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.busy = false
                self.failed = ports == nil
                guard let ports else { return }
                var next = self.session
                next.update(FBPort.screens(ports))
                if next.rows != self.session.rows || !self.session.started { self.session = next }
                if !next.rows.contains(where:{$0.id == self.selection}) {
                    self.selection = (next.rows.first(where:{$0.connected}) ?? next.rows.first)?.id
                }
            }
        }
    }
}

private struct FBView:View {
    @StateObject var monitor:FBMonitor
    let w:[String]
    let tabs:[String]
    let lang:Int
    @State private var edid = false
    @State private var history = false
    let timer = Timer.publish(every:2,on:.main,in:.common).autoconnect()
    var body: some View {
        VStack(alignment:.leading,spacing:10) {
            HStack {
                Picker("",selection:$monitor.technical) {
                    Text(tabs[0]).tag(false)
                    Text(tabs[1]).tag(true)
                }.labelsHidden().pickerStyle(.segmented).frame(width:205)
                Divider().frame(height:16)
                Text(w[8]).font(.callout)
                Spacer()
                Button { monitor.refresh() } label: { Image(systemName:"arrow.clockwise") }.help(w[22])
            }
            if monitor.failed { Text(w[16]).foregroundStyle(.red) }
            if monitor.session.started && monitor.session.rows.isEmpty { Text(w[18]) }
            if monitor.technical {
                connectorTable
            } else {
                displayTable
            }
            if let row = monitor.session.rows.first(where:{$0.id == monitor.selection}) {
                HStack(spacing:18) {
                    if monitor.technical { patchPanel(row) } else { monitorPicture(row) }
                    details(row).frame(maxWidth:.infinity,alignment:.leading)
                }
            }

            DisclosureGroup(w[13]+" (\(monitor.session.changes.count))",isExpanded:$history) {
                ScrollView {
                    Text(monitor.session.changes.reversed().joined(separator:"\n")).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)
                }.frame(height:75)
            }
            Divider()
            HStack {
                Toggle(w[10],isOn:$edid)
                Spacer()
                TXTButton(lang:lang) {
                    var lines = monitor.session.rows.map { r in
                        [r.summary,r.driver,r.gpu,r.gpuIDs,r.platform,r.id,r.acpi,r.vendor,r.product,r.location(w),r.aspect,monitor.labels[r.id] ?? "",w[r.removed ? 20 : r.changed ? 21 : r.connected ? 19 : 11]].joined(separator:"   ·   ")
                        + "\nDisplayPipe "+r.displayPipe+"   ·   "+r.patch.source+"   ·   Bus ID "+r.patch.bus+"   ·   Pipe "+r.patch.pipe+"   ·   Flags "+r.patch.flags
                    }
                    lines += monitor.session.changes
                    saveAuditText(lines.joined(separator:"\n\n"),w[0],lang)
                }.disabled(monitor.session.rows.isEmpty)
                Button(w[9]) { save() }.disabled(monitor.session.rows.isEmpty)
            }
        }.padding(14).frame(minWidth:822,minHeight:418).controlSize(.small)
        .background(Color(nsColor:.windowBackgroundColor))
        .onAppear { monitor.refresh() }.onReceive(timer) { _ in monitor.refresh() }
    }
    var displayTable:some View {
        Table(monitor.session.rows,selection:$monitor.selection) {
                TableColumn(w[23]) { r in
                    HStack(spacing:6) {
                        Image(systemName:r.removed ? "minus.circle.fill" : r.changed ? "pencil.circle.fill" : r.connected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(r.removed ? Color.red : r.changed ? Color.orange : r.connected ? Color.green : Color.secondary)
                            .accessibilityLabel(w[r.removed ? 20 : r.changed ? 21 : r.connected ? 19 : 11])
                        Text(r.name == "—" ? (r.connected ? w[12] : w[11]) : r.name)
                    }
                }.width(min:145,ideal:180)
                TableColumn("Framebuffer",value:\.shortName).width(115)
                TableColumn(w[2],value:\.port).width(56)
                TableColumn(w[3],value:\.type).width(84)
                TableColumn("px · Hz",value:\.mode).width(min:145,ideal:178)
                TableColumn(w[7]) { r in Text(monitor.labels[r.id] ?? "—") }.width(min:100,ideal:140)
            }.frame(minHeight:110,idealHeight:136)
    }
    var connectorTable:some View {
        VStack(alignment:.leading,spacing:4) {
            HStack {
                Text(tabs[4]+"  ·  IOService").foregroundStyle(.secondary)
                Spacer()
                Text(tabs[5]+"  ·  framebuffer-conX").foregroundStyle(.tint)
            }.font(.caption)
            Table(monitor.session.rows,selection:$monitor.selection) {
                TableColumn("Framebuffer",value:\.shortName).width(111)
                TableColumn(w[2],value:\.port).width(55)
                TableColumn(w[3],value:\.type).width(78)
                TableColumn("DisplayPipe",value:\.displayPipe).width(78)
                TableColumn(tabs[2]) { r in Text(r.patch.index).foregroundStyle(.tint) }.width(55)
                TableColumn("Bus ID") { r in Text(r.patch.bus).foregroundStyle(.tint) }.width(54)
                TableColumn("Pipe") { r in Text(r.patch.pipe).foregroundStyle(.tint) }.width(44)
                TableColumn("Flags") { r in Text(r.patch.flags).foregroundStyle(.tint).monospacedDigit() }.width(min:92,ideal:115)
            }.frame(minHeight:94,idealHeight:116)
        }
    }
    func patchPanel(_ r:FBPort) -> some View {
        VStack(alignment:.leading,spacing:6) {
            Label(tabs[3],systemImage:"cpu").font(.headline)
            Text(r.patch.source).font(.system(size:10,design:.monospaced)).lineLimit(1).minimumScaleFactor(0.8)
            Divider()
            Text(w[3]+"   "+r.patch.type)
            Text("Bus ID   "+r.patch.bus+"   ·   Pipe   "+r.patch.pipe)
            Text("Flags   "+r.patch.flags)
        }.font(.system(size:11)).padding(10).frame(width:193,alignment:.leading)
            .background(Color.accentColor.opacity(0.08),in:RoundedRectangle(cornerRadius:9)).textSelection(.enabled)
    }
    func monitorPicture(_ r:FBPort) -> some View {
        let tone:Color = r.removed ? .red : r.connected ? .teal : .secondary
        return VStack(spacing:0) {
            ZStack {
                RoundedRectangle(cornerRadius:7).fill(Color(white:0.14))
                RoundedRectangle(cornerRadius:4)
                    .fill(LinearGradient(colors:[tone,Color(red:0.03,green:0.14,blue:0.32)],startPoint:.topLeading,endPoint:.bottomTrailing))
                    .padding(5)
                VStack(spacing:6) {
                    if r.connected || r.removed {
                        Text(r.name).font(.system(size:16,weight:.semibold)).lineLimit(1).minimumScaleFactor(0.7)
                        Text(r.mode).font(.system(size:11,weight:.medium))
                    } else { Image(systemName:"display").font(.title2); Text(w[11]).font(.caption) }
                }.foregroundStyle(.white).padding(10)
            }.frame(width:180,height:101)
            if r.internalPanel == true {
                Capsule().fill(.secondary).frame(width:192,height:5)
            } else {
                Rectangle().fill(.secondary).frame(width:25,height:12)
                Capsule().fill(.secondary).frame(width:66,height:4)
            }
        }.frame(width:193).accessibilityElement(children:.combine)
    }
    func details(_ r:FBPort) -> some View {
        VStack(alignment:.leading,spacing:6) {
            HStack {
                Image(systemName:"display").font(.title2)
                Text(r.gpu).bold()
                Spacer()
                Text(w[r.removed ? 20 : r.changed ? 21 : r.connected ? 19 : 11])
            }
            HStack(spacing:14) {
                Text(r.shortName).bold().help(r.framebuffer)
                Text("\(w[2])   \(r.port)")
                Text("\(w[3])   \(r.type)")
                Text(r.location(w))
            }.lineLimit(1)
            Text("GPU VID / PID   "+r.gpuIDs+"     ·     AAPL,ig-platform-id   "+r.platform)
            Text("\(w[23]) VID / PID   \(r.vendor) / \(r.product)     ·     \(r.name)     ·     \(w[6])   \(r.aspect)")
            Text("Bus ID   "+r.bus+"     ·     connector-type   "+r.raw+"     ·     ACPI   "+r.acpi)
            Text(r.id).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle).help(r.id)
            HStack {
                Text(w[17])
                TextField(w[7],text:Binding(get:{monitor.labels[r.id] ?? ""},set:{ value in
                    let clean = String(value.prefix(80)).components(separatedBy:.controlCharacters).joined(separator:" ")
                    monitor.labels[r.id] = clean
                    if !r.id.hasPrefix("CoreGraphics/") {
                        UserDefaults.standard.set(monitor.labels.filter{!$0.key.hasPrefix("CoreGraphics/")},forKey:"fbLabels16")
                    }
                })).id(r.id)
            }
        }.font(.system(size:11)).textSelection(.enabled)
    }
    func save() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.zip]
        panel.nameFieldStringValue = "Framebuffer-Audit.zip"
        panel.message = w[24]+(edid ? "\n"+w[10] : "")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { try monitor.session.export(url,monitor.labels,edid) }
        catch { NSAlert(error:error).runModal() }
    }
}

extension Explorer {
    @MainActor @objc func showFB(_ sender:NSMenuItem) {
        let selected = sender.representedObject as? String
        if let monitorWindow {
            fbMonitor?.technical = sender.tag == 1602
            if let selected { fbMonitor?.selection = selected }
            monitorWindow.makeKeyAndOrderFront(nil)
            return
        }
        let monitor = FBMonitor()
        fbMonitor = monitor
        monitor.technical = sender.tag == 1602
        monitor.selection = selected
        let w = fbWords[model.language]
        let win = NSWindow(contentRect:NSMakeRect(0,0,900,474),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
        win.title = w[1]+" · IOViewExplorer "+appVersion
        win.contentView = NSHostingView(rootView:FBView(monitor:monitor,w:w,tabs:fbTabs[model.language],lang:model.language))
        win.isReleasedWhenClosed = false
        win.delegate = self
        win.center()
        monitorWindow = win
        win.makeKeyAndOrderFront(nil)
    }
}
