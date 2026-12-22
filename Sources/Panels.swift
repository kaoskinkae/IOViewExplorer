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
    case usb,network,bluetooth,storage,audio,kext
    var icon:String { ["cable.connector","network","antenna.radiowaves.left.and.right","internaldrive","speaker.wave.2","puzzlepiece.extension"][rawValue] }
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
    var fraction:Double?
}
struct PanelData {
    var headers:[String]
    var rows:[PanelRow]
    var note:String = ""
    var report:String {
        var lines = [note,headers.joined(separator:"\t")]
        for row in rows {
            lines.append([row.name,row.a,row.b,row.c].joined(separator:"\t"))
            lines += row.detail.map{"    "+$0}
        }
        return lines.joined(separator:"\n")
    }
    static func usb(_ w:[String]) throws -> PanelData {
        guard let root = readTree("IOService") else { throw Archive.Failure.invalid }
        var rows = [PanelRow]()
        func visit(_ entry:Entry,_ source:Entry?) {
            let base = String(entry.name.prefix(while:{$0 != "@"}))
            let physical = entry.kind.contains("USB") && entry.kind.hasSuffix("Port") && (base.hasPrefix("HS") || base.hasPrefix("SS") || source == nil)
            let port = physical ? entry : source
            if entry.kind == "IOUSBHostDevice" || entry.kind == "IOUSBDevice" {
                func prop(_ k:String)->Any? { FBPort.prop(entry,k) }
                let name = FBPort.text(prop("USB Product Name")) ?? base
                let maker = FBPort.text(prop("USB Vendor Name")) ?? "—"
                let location = FBPort.hex(FBPort.number(prop("locationID")),8)
                let vid = FBPort.hex(FBPort.number(prop("idVendor")))
                let pid = FBPort.hex(FBPort.number(prop("idProduct")))
                let label = port.map{String($0.name.prefix(while:{$0 != "@"}))} ?? "—"
                let usb = FBPort.hex(FBPort.number(prop("bcdUSB")))
                let kind = FBPort.number(FBPort.prop(port,"UsbConnector")).map(String.init) ?? "—"
                let speed = FBPort.number(prop("Device Speed")).map(String.init) ?? "—"
                let sym = name.lowercased().contains("keyboard") ? "keyboard" : name.lowercased().contains("bluetooth") ? PanelKind.bluetooth.icon : "cable.connector"
                let details = [maker+"   ·   "+entry.kind,"bcdUSB  "+usb+"     ·     Device Speed  "+speed+"     ·     UsbConnector  "+kind,entry.path]
                rows.append(PanelRow(id:entry.id,name:name,a:label,b:location,c:vid+" / "+pid,detail:details,symbol:sym))
            }
            for child in entry.children { visit(child,port) }
        }
        visit(root,nil)
        return PanelData(headers:[w[8],w[9],"Location ID","VID / PID"],rows:rows,note:"HS  ·  USB 2.0      SS  ·  USB 3.x")
    }
    static func load(_ kind:PanelKind,_ w:[String]) throws -> PanelData {
        switch kind {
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
    @State var busy = false
    @State var message = ""
    var size:Int { kind == .kext ? 12 : 5 }
    var page:Int { selected / size }
    var body:some View {
        VStack(spacing:10) {
            HStack {
                Label(w[kind.rawValue],systemImage:kind.icon).font(.headline)
                Text(String(data.rows.count)).foregroundStyle(.secondary).monospacedDigit()
                Spacer()
                Text(data.note).font(.callout).foregroundStyle(.secondary).lineLimit(1)
                Button { refresh() } label:{ Image(systemName:"arrow.clockwise") }.disabled(busy).help(w[7])
            }
            if data.headers.count == 4 { line(data.headers).font(.caption).foregroundStyle(.secondary) }
            Divider()
            VStack(spacing:2) {
                if busy { ProgressView().controlSize(.small) }
                else if data.rows.isEmpty { Text(message.isEmpty ? w[12] : message).foregroundStyle(.secondary) }
                else {
                    ForEach(Array(data.rows.indices.dropFirst(page*size).prefix(size)),id:\.self) { i in
                        let r=data.rows[i]
                        Button { selected=i } label:{
                            line([r.name,r.a,r.b,r.c]).frame(height:kind == .kext ? 18 : 24).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        .background(selected==i ? Color.accentColor.opacity(0.16) : Color.primary.opacity(i%2==0 ? 0.045 : 0),in:RoundedRectangle(cornerRadius:5))
                    }
                }
            }.frame(maxWidth:.infinity,minHeight:kind == .kext ? 238 : 128,alignment:.top)
            Divider()
            if data.rows.indices.contains(selected) {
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
                        if let value=r.fraction { ProgressView(value:value).tint(.teal) }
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
                if kind == .network, data.rows.indices.contains(selected),data.rows[selected].priority {
                    Button(w[13]) {
                        let r=data.rows[selected]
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
                }
                TXTButton(lang:lang) { saveAuditText(data.report,w[kind.rawValue],lang) }.disabled(busy || data.rows.isEmpty)
            }
        }.font(.system(size:12)).controlSize(.small).padding(14).frame(width:766,height:kind == .kext ? 498 : 398)
        .background(Color(nsColor:.windowBackgroundColor)).onAppear { refresh() }
    }
    func line(_ cells:[String])->some View {
        HStack(spacing:8) {
            ForEach(0..<4,id:\.self) { i in
                Text(cells[i]).lineLimit(1).truncationMode(.middle).help(cells[i])
                    .frame(width:(kind == .kext ? [180,90,110,314] : [239,108,166,181])[i],alignment:.leading)
            }
        }.padding(.horizontal,7)
    }
    func refresh() {
        guard !busy else {return}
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
        let win=NSWindow(contentRect:NSMakeRect(0,0,766,kind == .kext ? 498 : 398),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
        win.title=panelText[index][kind.rawValue]+" · IOViewExplorer "+appVersion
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
    static func disks(_ w:[String])throws -> PanelData {
        var list=[PanelRow]()
        for volume in try profile("SPStorageDataType") {
            let drive=volume["physical_drive"] as? Map ?? [:]
            let name=str(volume,"_name"),bsd=str(volume,"bsd_name")
            let bytes=(volume["size_in_bytes"] as? NSNumber)?.int64Value
            let free=(volume["free_space_in_bytes"] as? NSNumber)?.int64Value
            func amount(_ n:Int64?)->String { n.map{ByteCountFormatter.string(fromByteCount:$0,countStyle:.file)} ?? "—" }
            let medium=str(drive,"medium_type").lowercased() == "rotational" ? "HDD" : str(drive,"medium_type").uppercased(),link=str(drive,"protocol")
            let detail=[str(drive,"device_name")+"   ·   "+link+"   ·   SMART  "+str(drive,"smart_status"),str(volume,"file_system")+"   ·   "+str(volume,"mount_point")+"   ·   "+w[18]+"  "+amount(free)+" / "+amount(bytes)]
            var row=PanelRow(id:bsd,name:name,a:medium,b:bsd+" · "+link,c:amount(free)+" / "+amount(bytes),detail:detail,symbol:str(drive,"is_internal_disk")=="yes" ? "internaldrive" : "externaldrive")
            if let bytes,let free,bytes>0 {row.fraction=max(0,min(1,1-Double(free)/Double(bytes)))}
            list.append(row)
        }
        return PanelData(headers:[w[8],"SSD / HDD","BSD · I/O",w[18]+" / Total"],rows:list)
    }
    static func bluetooth(_ w:[String])throws -> PanelData {
        let report=try profile("SPBluetoothDataType").first ?? [:]
        let d=report["controller_properties"] as? Map ?? [:]
        var list=[PanelRow]()
        let connected=report["device_connected"] as? [Map] ?? []
        let usbPort=(try? usb(w))?.rows.first(where:{$0.name.lowercased().contains("bluetooth")})?.a ?? "—"
        let driver=(try? loaded())?.keys.filter{$0.lowercased().contains("bluetooth") || $0.contains("BlueTool")}.sorted().map{String($0.split(separator:".").last ?? "")}.joined(separator:" · ") ?? ""
        if !d.isEmpty {
            let transport=str(d,"controller_transport")
            let state=str(d,"controller_state").replacingOccurrences(of:"attrib_",with:"").uppercased()
            let via=transport == "USB" ? "USB · "+usbPort : transport
            let detail=["Chipset   "+str(d,"controller_chipset")+"   ·   VID   "+str(d,"controller_vendorID"),"Firmware   "+str(d,"controller_firmwareVersion"),driver]
            list.append(PanelRow(id:"controller",name:w[22],a:state,b:via,c:str(d,"controller_firmwareVersion"),detail:detail))
        }
        for item in connected {
            for name in item.keys.sorted() {
                let info=item[name] as? Map ?? [:]
                let battery=info.keys.filter{$0.hasPrefix("device_battery")}.sorted().map{str(info,$0)}.joined(separator:" / ")
                let kind=str(info,"device_minorType")
                let details=["VID / PID   "+str(info,"device_vendorID")+" / "+str(info,"device_productID"),"Firmware   "+str(info,"device_firmwareVersion"),"RSSI   "+str(info,"device_RSSI")]
                list.append(PanelRow(id:String(list.count),name:name,a:"Bluetooth",b:kind,c:battery.isEmpty ? "—" : battery,detail:details))
            }
        }
        return PanelData(headers:[w[8],"Bluetooth",w[10],"Firmware / %"],rows:list,note:connected.isEmpty ? w[23] : "")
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
        return PanelData(headers:["Kext",w[27],["State","Estado","État","Stato","Status","Estado"][panelText.firstIndex(of:w) ?? 0],"Bundle ID"],rows:rows,note:source+" · "+w[20])
    }
    static func sound(_ w:[String])throws -> PanelData {
        var rows=[PanelRow]()
        let tree=readTree("IOService")?.all ?? []
        let hdef=tree.first{$0.name.hasPrefix("HDEF")}
        let drivers=(try? loaded())?.keys.filter{$0.lowercased().contains("hda") || $0.contains("AppleALC")}.sorted().joined(separator:" · ") ?? ""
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
        return PanelData(headers:[w[8],"I/O",w[10]+" / Codec","Hz / Rev."],rows:rows,note:hdef?.name ?? "Core Audio")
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
            let detail=["IPv4   "+ip+"   ·   Router   "+router,"DNS   "+servers,w[28]+"   "+String(i+1)]
            list.append(PanelRow(id:key,name:name,a:bsd,b:ip,c:active ? "★ "+w[21] : String(i+1),detail:detail,symbol:name.contains("Wi-Fi") ? "wifi":"network",priority:i>0 && SCNetworkServiceGetEnabled(s)))
        }
        return PanelData(headers:[w[8],"BSD","IPv4",w[28]],rows:list)
    }
}
