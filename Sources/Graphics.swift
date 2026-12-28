import SwiftUI
import Metal
import VideoToolbox
import IOKit

let graphicsWords = [
"Graphics|Main|Additional displays|Complementary|No confirmed output|Unified memory|Displays|No display assigned|Identification and drivers|Driver|System video acceleration|Decoding|Encoding|Not verified|Available|Not reported|Hardware decoding reported by VideoToolbox. Encoding requires a hardware session at 1080p.|External|Display without confirmed GPU|No active framebuffer detected|Inferred role, multimedia use unverified|Display input|Built-in|Video memory|Codec|No GPU detected|Metal device|Connection|Hardware session unavailable|Connected displays",
"Gráficas|Principal|Pantallas adicionales|Complementaria|Sin salida confirmada|Memoria unificada|Monitores|Sin monitor asignado|Identificación y controladores|Controlador|Aceleración de vídeo del equipo|Decodificación|Codificación|Sin verificar|Disponible|No declarado|VideoToolbox informa de la decodificación. La codificación requiere una sesión por hardware a 1080p.|Externa|Pantalla sin GPU confirmada|Sin framebuffer activo detectado|Función inferida, uso multimedia sin confirmar|Entrada del monitor|Integrada|Memoria de vídeo|Códec|No se detectó ninguna GPU|Dispositivo Metal|Conexión|Sesión de hardware no disponible|Pantallas conectadas",
"Graphismes|Principale|Écrans supplémentaires|Complémentaire|Sortie non confirmée|Mémoire unifiée|Écrans|Aucun écran attribué|Identification et pilotes|Pilote|Accélération vidéo du système|Décodage|Encodage|Non vérifié|Disponible|Non signalé|Décodage indiqué par VideoToolbox. Encodage avec une session matérielle en 1080p.|Externe|Écran sans GPU confirmé|Aucun framebuffer actif détecté|Rôle déduit, usage multimédia non confirmé|Entrée de l’écran|Intégrée|Mémoire vidéo|Codec|Aucun GPU détecté|Appareil Metal|Connexion|Session matérielle indisponible|Écrans connectés",
"Grafica|Principale|Schermi aggiuntivi|Complementare|Uscita non confermata|Memoria unificata|Schermi|Nessuno schermo assegnato|Identificazione e driver|Driver|Accelerazione video del sistema|Decodifica|Codifica|Non verificato|Disponibile|Non segnalato|Decodifica segnalata da VideoToolbox. La codifica richiede una sessione hardware a 1080p.|Esterna|Schermo senza GPU confermata|Nessun framebuffer attivo rilevato|Ruolo dedotto, uso multimediale non confermato|Ingresso dello schermo|Integrata|Memoria video|Codec|Nessuna GPU rilevata|Dispositivo Metal|Connessione|Sessione hardware non disponibile|Schermi collegati",
"Grafikkarten|Primär|Weitere Displays|Ergänzend|Ausgabe unbestätigt|Gemeinsamer Speicher|Displays|Kein Display zugeordnet|Identifikation und Treiber|Treiber|Videobeschleunigung des Systems|Dekodierung|Kodierung|Ungeprüft|Verfügbar|Nicht gemeldet|Dekodierung laut VideoToolbox. Kodierung erfordert eine 1080p-Hardwaresitzung.|Extern|Display ohne bestätigte GPU|Kein aktiver Framebuffer erkannt|Rolle abgeleitet, Mediennutzung unbestätigt|Displayeingang|Integriert|Grafikspeicher|Codec|Keine GPU erkannt|Metal-Gerät|Verbindung|Hardwaresitzung nicht verfügbar|Angeschlossene Displays",
"Gráficas|Principal|Ecrãs adicionais|Complementar|Saída por confirmar|Memória unificada|Monitores|Sem monitor atribuído|Identificação e controladores|Controlador|Aceleração de vídeo do sistema|Descodificação|Codificação|Por verificar|Disponível|Não indicado|Descodificação indicada pelo VideoToolbox. A codificação requer uma sessão de hardware a 1080p.|Externa|Monitor sem GPU confirmada|Nenhum framebuffer ativo detetado|Função inferida, utilização multimédia por confirmar|Entrada do monitor|Integrada|Memória de vídeo|Codec|Nenhuma GPU detetada|Dispositivo Metal|Ligação|Sessão de hardware indisponível|Monitores ligados"
].map { $0.components(separatedBy:"|") }

struct GraphicsDevice {
    var name:String
    var kind="GPU", path="", platform="—", driver="—", memory="—", metal="—"
    var pci="—", width="—", acpi="—"
    var registryID:UInt64?
    var screens=[FBPort]()
    var main=false
    var active=false
    var metalName="—"

    func role(otherOutput:Bool)->Int {
        if main {return 1}
        if !screens.isEmpty {return otherOutput ? 2 : 29}
        if kind=="iGPU" && active && otherOutput {return 3}
        return 4
    }

    func details(_ w:[String])->[(String,String)] {
        var fields=[("IORegistry",path),("ACPI",acpi),("Vendor ID / Device ID",pci),("PCIe",width),(w[26],metalName),
                    (w[9],driver),("AAPL,ig-platform-id",platform)]
        if kind=="iGPU" && platform != "—" {
            fields += [("Headless",w[13]),("Intel Quick Sync",w[13])]
        }
        return fields.filter { !$0.1.isEmpty && $0.1 != "—" }
    }
    var summary:String {
        [kind,memory,metal].filter{$0 != "—"}.joined(separator:" · ")
    }
}

struct VideoCapability {
    let name:String
    let decode:Int
    let encode:Int

    // A busy or unavailable encoder is not proof of missing hardware.
    static func encoder(_ codec:CMVideoCodecType,tenBit:Bool)->Int {
        var session:VTCompressionSession?
        let spec=[kVTVideoEncoderSpecification_RequireHardwareAcceleratedVideoEncoder:true] as CFDictionary
        let status=VTCompressionSessionCreate(allocator:nil,width:1920,height:1080,codecType:codec,
            encoderSpecification:spec,imageBufferAttributes:nil,compressedDataAllocator:nil,
            outputCallback:nil,refcon:nil,compressionSessionOut:&session)
        guard status==noErr,let session else {return 28}
        defer { VTCompressionSessionInvalidate(session) }
        if tenBit && VTSessionSetProperty(session,key:kVTCompressionPropertyKey_ProfileLevel,
            value:kVTProfileLevel_HEVC_Main10_AutoLevel) != noErr {return 13}
        guard VTCompressionSessionPrepareToEncodeFrames(session)==noErr else {return 13}
        var hardware:Unmanaged<CFTypeRef>?
        VTSessionCopyProperty(session,key:kVTCompressionPropertyKey_UsingHardwareAcceleratedVideoEncoder,
                              allocator:nil,valueOut:&hardware)
        return (hardware?.takeRetainedValue() as? Bool)==true ? 14 : 13
    }
    static func probe()->[Self] {
        let formats:[(String,CMVideoCodecType,Bool)]=[
            ("H.264",kCMVideoCodecType_H264,false),("HEVC",kCMVideoCodecType_HEVC,false),
            ("HEVC Main 10",kCMVideoCodecType_HEVC,true),("VP9",kCMVideoCodecType_VP9,false),
            ("AV1",kCMVideoCodecType_AV1,false)]
        return formats.map { name,codec,ten in
            Self(name:name,decode:ten ? 13 : VTIsHardwareDecodeSupported(codec) ? 14 : 15,
                 encode:encoder(codec,tenBit:ten))
        }
    }
}

struct GraphicsAudit {
    var devices=[GraphicsDevice]()
    var ports=[FBPort]()
    var unknown=[FBPort]()
    var video=[VideoCapability]()

    static func scan(_ w:[String])->Self {
        var audit=Self()
        let profiles=(try? PanelData.profile("SPDisplaysDataType")) ?? []
        var metal=MTLCopyAllDevices()
        var used=Set<Int>()
        func add(_ node:Entry?,_ device:MTLDevice?,_ profile:PanelData.Map) {
            func string(_ key:String)->String { PanelData.str(profile,key) }
            func number(_ key:String)->Int? { FBPort.number(FBPort.prop(node,key)) }
            let vendor=number("vendor-id")
            let model=FBPort.text(FBPort.prop(node,"model"))
            let names=[model,device?.name,string("_name"),node?.name].compactMap{$0}
            var gpu=GraphicsDevice(name:names.first{!$0.isEmpty && $0 != "—"} ?? "GPU")
            gpu.path=node?.path ?? ""
            gpu.registryID=device?.registryID
            gpu.platform=FBPort.hex(number("AAPL,ig-platform-id"),8)
            gpu.acpi=FBPort.text(FBPort.prop(node,"acpi-path")) ?? "—"
            gpu.width=string("spdisplays_pcie_width")
            if let vendor { gpu.pci=FBPort.hex(vendor)+" / "+FBPort.hex(number("device-id")) }
            let accelerator=node?.all.first { $0.kind.contains("Accelerator") }
            gpu.driver=accelerator?.kind ?? "—"
            gpu.active=accelerator != nil || device != nil
            let unified=device?.hasUnifiedMemory == true
            let integrated=unified || gpu.platform != "—" || node?.name.hasPrefix("IGPU@")==true
            if device?.isRemovable == true { gpu.kind="eGPU" }
            else if integrated { gpu.kind="iGPU" }
            else if vendor==0x1002 || vendor==0x10de || device != nil { gpu.kind="dGPU" }
            if unified {
                gpu.memory = vendor==0x8086 ? ["Shared memory","Memoria compartida","Mémoire partagée","Memoria condivisa","Geteilter Speicher","Memória partilhada"][graphicsWords.firstIndex(of:w) ?? 0] : w[5]
            }
            else {
                gpu.memory=string("spdisplays_vram")
                if gpu.memory=="—" {gpu.memory=string("spdisplays_vram_shared")}
                if gpu.memory=="—",let bytes=number("VRAM,totalsize"),bytes>=1048576 {gpu.memory="\(bytes/1048576) MB"}
            }
            if let device {
                gpu.metalName=device.name
                if device.supportsFamily(.metal4) {gpu.metal="Metal 4"}
                else if device.supportsFamily(.metal3) {gpu.metal="Metal 3"}
                else if device.supportsFamily(.mac2) {gpu.metal="Metal · Mac 2"}
                else {gpu.metal="Metal"}
            } else if string("spdisplays_metal")=="spdisplays_supported" { gpu.metal="Metal" }
            audit.devices.append(gpu)
        }
        for node in readTree("IOService")?.all ?? [] {
            guard case .live(let h)=node.ref,IOObjectConformsTo(h.value,"IOPCIDevice") != 0,
                  let code=FBPort.number(FBPort.prop(node,"class-code")),code>>16==3 else { continue }
            let ids=Set(node.all.map(\.number))
            let device=metal.firstIndex{ids.contains($0.registryID)}.map { metal.remove(at:$0) }
            let id=FBPort.hex(FBPort.number(FBPort.prop(node,"device-id"))).lowercased()
            let matches=profiles.indices.filter { !used.contains($0) && id != "—" && PanelData.str(profiles[$0],"spdisplays_device-id").lowercased()==id }
            let index=matches.count==1 ? matches.first : nil
            if let index {used.insert(index)}
            add(node,device,index.map{profiles[$0]} ?? [:])
        }
        for device in metal {
            let index=profiles.indices.first{!used.contains($0) && PanelData.str(profiles[$0],"_name")==device.name}
            if let index {used.insert(index)}
            add(nil,device,index.map{profiles[$0]} ?? [:])
        }
        for i in profiles.indices where !used.contains(i) {
            let id=PanelData.str(profiles[i],"spdisplays_device-id")
            if id != "—" && audit.devices.contains(where:{$0.pci.lowercased().hasSuffix(id.lowercased())}) {continue}
            add(nil,nil,profiles[i])
        }
        audit.ports=FBPort.scan() ?? []
        audit.video=VideoCapability.probe()
        return audit
    }

    @MainActor mutating func associateScreens() {
        let all=FBPort.screens(ports).filter(\.connected)
        for screen in all {
            // Identical panels may have two IORegistry records and two CG records.
            // Keep the active screens without guessing their framebuffer numbers.
            if screen.displayID==nil && screen.vendor != "—" && screen.product != "—" &&
                all.contains(where:{$0.displayID != nil && $0.vendor==screen.vendor && $0.product==screen.product}) { continue }
            let owner=screen.displayID.flatMap { CGDirectDisplayCopyCurrentMetalDevice($0)?.registryID }
            let pci=devices.firstIndex{!$0.path.isEmpty && $0.path==screen.pci}
            let index=pci ?? devices.firstIndex{owner != nil && $0.registryID==owner}
            guard let index else {unknown.append(screen);continue}
            devices[index].screens.append(screen)
            if screen.displayID==CGMainDisplayID() {devices[index].main=true}
        }
        devices.sort { ($0.main ? 0 : $0.screens.isEmpty ? 2 : 1) < ($1.main ? 0 : $1.screens.isEmpty ? 2 : 1) }
    }
    var hasOutput:Bool {devices.contains{!$0.screens.isEmpty} && unknown.isEmpty}
    func role(_ gpu:GraphicsDevice)->Int {gpu.role(otherOutput:gpu.screens.isEmpty
        ? hasOutput && !ports.contains{$0.pci==gpu.path && $0.connected}
        : devices.contains{$0.main})}
    static func connection(_ p:FBPort,_ w:[String])->String {
        let type=p.typeSource=="EDID" ? w[21]+" · "+p.type : p.type
        let code=UInt32(p.raw.dropFirst(2),radix:16).map{"0x"+String($0,radix:16,uppercase:true)} ?? p.raw
        return [type,p.shortName,code].filter{$0 != "—"}.joined(separator:" · ")
    }
    func report(_ w:[String])->String {
        var lines=[String]()
        for gpu in devices {
            lines.append([gpu.name,gpu.summary,w[role(gpu)]].joined(separator:" · "))
            if role(gpu)==3 {lines.append(w[20])}
            lines += gpu.details(w).map{$0.0+"\t"+$0.1}
            if gpu.screens.isEmpty {lines.append(w[7])}
            for p in gpu.screens {lines.append([p.name,p.mode,Self.connection(p,w)].joined(separator:"\t"))}
            lines.append("")
        }
        for p in unknown {lines.append([w[18],p.name,p.mode,Self.connection(p,w)].joined(separator:"\t"))}
        lines += [w[10],w[16],[w[24],w[11],w[12]].joined(separator:"\t")]
        lines += video.map{[$0.name,w[$0.decode],w[$0.encode]].joined(separator:"\t")}
        return lines.joined(separator:"\n")
    }
}

private struct GraphicsView:View {
    let lang:Int
    var w:[String] {graphicsWords[lang]}
    @State private var audit=GraphicsAudit()
    @State private var busy=false
    @State private var expanded=Set<Int>()
    @State private var videoOpen=false

    func refresh() {
        guard !busy else {return}
        busy=true
        expanded.removeAll()
        let words=w
        DispatchQueue.global(qos:.userInitiated).async {
            let result=GraphicsAudit.scan(words)
            DispatchQueue.main.async {
                var ready=result
                ready.associateScreens()
                audit=ready
                expanded=Set(ready.devices.indices.filter{ready.role(ready.devices[$0])==3})
                busy=false
            }
        }
    }

    func display(_ p:FBPort)->some View {
        HStack(spacing:12) {
            Image(systemName:"display").font(.title).foregroundStyle(.blue)
            VStack(alignment:.leading) {
                Text(p.name).bold()
                Text(p.mode).foregroundStyle(.secondary)
            }
            Spacer()
            Text(GraphicsAudit.connection(p,w)).monospacedDigit()
        }
    }
    func card(_ i:Int)->some View {
        let gpu=audit.devices[i],role=audit.role(gpu)
        let tint:Color=role==1 ? .green : role==3 ? .blue : .secondary
        return VStack(alignment:.leading,spacing:9) {
            HStack(spacing:12) {
                Image(systemName:gpu.kind=="iGPU" ? "cpu" : "memorychip").font(.title).foregroundStyle(.blue)
                VStack(alignment:.leading) {
                    Text(gpu.name).font(.headline)
                    Text(gpu.summary).foregroundStyle(.secondary)
                }
                Spacer()
                Text(w[role]).fontWeight(.medium).padding(.horizontal,10).padding(.vertical,4)
                    .background(tint.opacity(0.16),in:Capsule())
            }
            if role==3 {Text(w[20]).foregroundStyle(.secondary)}
            if gpu.screens.isEmpty { Text(w[7]).foregroundStyle(.secondary) }
            ForEach(gpu.screens) { p in Divider();display(p) }
            let fields=gpu.details(w)
            if !fields.isEmpty {
                Divider()
                DisclosureGroup(w[8],isExpanded:Binding(get:{expanded.contains(i)},set:{if $0 {expanded.insert(i)} else {expanded.remove(i)}})) {
                    Grid(alignment:.leading,horizontalSpacing:18,verticalSpacing:5) {
                        ForEach(fields.indices,id:\.self) { j in
                            GridRow {
                                Text(fields[j].0).foregroundStyle(.secondary)
                                Text(verbatim:fields[j].1).textSelection(.enabled).fixedSize(horizontal:false,vertical:true)
                            }
                        }
                    }.frame(maxWidth:.infinity,alignment:.leading).padding(.top,5)
                }
            }
        }.padding(14).background(.background,in:RoundedRectangle(cornerRadius:12))
    }

    var body:some View {
        VStack(spacing:10) {
            HStack {
                Label(w[0],systemImage:"cpu").font(.headline)
                if busy {ProgressView().controlSize(.small)}
                else { Text("\(audit.devices.count) GPU · "+w[6]+" \(audit.devices.flatMap(\.screens).count+audit.unknown.count)").foregroundStyle(.secondary) }
                Spacer()
                Button(action:refresh){Label(panelText[lang][7],systemImage:"arrow.clockwise")}.disabled(busy)
                TXTButton(lang:lang){saveAuditText(audit.report(w),w[0],lang)}.disabled(busy || audit.video.isEmpty)
            }
            ScrollView {
                VStack(alignment:.leading,spacing:10) {
                    if !busy && audit.devices.isEmpty {Text(w[25])}
                    ForEach(audit.devices.indices,id:\.self) {i in card(i)}
                    ForEach(audit.unknown) {p in Text(w[18]);display(p)}
                    if !audit.video.isEmpty {
                        DisclosureGroup(w[10],isExpanded:$videoOpen) {
                            Grid(alignment:.leading,horizontalSpacing:15,verticalSpacing:6) {
                                GridRow {Text(w[24]);Text(w[11]);Text(w[12])}.fontWeight(.semibold)
                                ForEach(audit.video,id:\.name) { row in
                                    GridRow {Text(row.name);Text(w[row.decode]);Text(w[row.encode])}
                                }
                            }.frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,7)
                            Text(w[16]).foregroundStyle(.secondary).frame(maxWidth:.infinity,alignment:.leading)
                        }.padding(14).background(.background,in:RoundedRectangle(cornerRadius:12))
                    }
                }.frame(maxWidth:.infinity,alignment:.leading)
            }
        }.font(.system(size:12)).padding(14).frame(minWidth:610,minHeight:360).background(Color(nsColor:.windowBackgroundColor)).onAppear(perform:refresh)
    }
}

extension Explorer {
    @MainActor @objc func showGraphics(_ sender:NSMenuItem) {
        if let win=graphicsWindow { win.makeKeyAndOrderFront(nil);return }
        let win=NSWindow(contentRect:NSMakeRect(0,0,766,630),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
        win.title=graphicsWords[index][0]+" · IOViewExplorer "+appVersion
        win.contentView=NSHostingView(rootView:GraphicsView(lang:index))
        win.isReleasedWhenClosed=false
        win.delegate=self
        graphicsWindow=win
        win.center()
        win.makeKeyAndOrderFront(nil)
    }
}
