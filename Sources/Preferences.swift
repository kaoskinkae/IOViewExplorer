import Combine
import SwiftUI
import UniformTypeIdentifiers

let deviceTitles = ["Show device icons","Mostrar iconos de dispositivos","Afficher les icônes des appareils","Mostra icone dei dispositivi","Gerätesymbole anzeigen","Mostrar ícones de dispositivos"]
let expandTitles = ["Expand all branches on open","Desplegar todas las ramas al abrir","Tout développer à l’ouverture","Espandi tutto all’apertura","Beim Öffnen alles aufklappen","Expandir tudo ao abrir"]
let sidebarTitles = ["Show sidebar","Mostrar barra lateral","Afficher la barre latérale","Mostra barra laterale","Seitenleiste einblenden","Mostrar barra lateral"]
let preferenceText = [
"Settings|View|Search|Refresh|Properties|General|Startup plane|Startup bookmark|None|Show full path|Show child counts|Match case|Include classes|Include paths|Automatic refresh|Interval|Prefer hexadecimal|Alternate row colors|Dark mode|Return to live registry|Text size|Layout|Tree|Columns",
"Ajustes|Visualización|Buscar|Actualizar|Propiedades|General|Plano al iniciar|Marcador al iniciar|Ninguno|Mostrar ruta completa|Mostrar número de hijos|Distinguir mayúsculas|Incluir clases|Incluir rutas|Actualización automática|Intervalo|Preferir hexadecimal|Alternar colores de filas|Modo oscuro|Volver al registro en vivo|Tamaño del texto|Vista|Árbol|Columnas",
"Réglages|Affichage|Recherche|Actualiser|Propriétés|Général|Plan initial|Signet initial|Aucun|Afficher le chemin|Nombre d’enfants|Respecter la casse|Inclure les classes|Inclure les chemins|Actualisation automatique|Intervalle|Préférer hexadécimal|Alterner les lignes|Mode sombre|Registre en direct|Taille du texte|Vue|Arbre|Colonnes",
"Impostazioni|Vista|Cerca|Aggiorna|Proprietà|Generali|Piano iniziale|Preferito iniziale|Nessuno|Mostra percorso|Numero di figli|Maiuscole e minuscole|Includi classi|Includi percorsi|Aggiornamento automatico|Intervallo|Preferisci esadecimale|Alterna colori righe|Modalità scura|Registro in tempo reale|Dimensioni testo|Vista|Albero|Colonne",
"Einstellungen|Ansicht|Suche|Aktualisieren|Eigenschaften|Allgemein|Startebene|Startlesezeichen|Keines|Pfad anzeigen|Anzahl der Kinder|Groß-/Kleinschreibung|Klassen einbeziehen|Pfade einbeziehen|Automatisch aktualisieren|Intervall|Hexadezimal bevorzugen|Zeilenfarben wechseln|Dunkelmodus|Live-Registrierung|Textgröße|Ansicht|Baum|Spalten",
"Ajustes|Visualização|Buscar|Atualizar|Propriedades|Geral|Plano inicial|Marcador inicial|Nenhum|Mostrar caminho|Número de filhos|Diferenciar maiúsculas|Incluir classes|Incluir caminhos|Atualização automática|Intervalo|Preferir hexadecimal|Alternar cores das linhas|Modo escuro|Voltar ao registro ao vivo|Tamanho do texto|Vista|Árvore|Colunas"
].map { $0.components(separatedBy:"|") }

struct SettingsView: View {
    let m: Model
    @State private var revision = 0
    private var controls: DisplayModel.Bindings { .init(model:m) }
    @AppStorage("initialPlane") var initial = "IOService"
    @AppStorage("initialPath") var bookmark = ""
    @AppStorage("dark") var dark = false
    @Binding var tab: Int
    var w:[String] { preferenceText[m.language] }
    var body: some View {
        let _ = revision
        VStack(spacing:0) {
            Picker(w[0],selection:$tab) {
                ForEach(1...5,id:\.self) { i in Text(w[i]).tag(i) }
            }.labelsHidden().pickerStyle(.segmented).padding(.horizontal,10).padding(.top,10)
            switch tab {
            case 1:
            SettingsGroup {
                Picker(w[21],selection:controls.columns) {
                    Text(w[22]).tag(false)
                    Text(w[23]).tag(true)
                }.pickerStyle(.segmented)
                Picker(w[6],selection:$initial) {
                    ForEach(planes,id:\.self) { Text($0) }
                }.onChange(of:initial) { bookmark = "" }
                Picker(w[7],selection:$bookmark) {
                    Text(w[8]).tag("")
                    ForEach(explorer.bookmarks.filter { $0.hasPrefix(initial+":") },id:\.self) { p in
                        Text(String(p.split(separator:"/").last ?? "")).tag(p).help(p)
                    }
                }
                Toggle(w[9],isOn:controls.showPath)
                Toggle(expandTitles[m.language],isOn:controls.expandOnOpen)
                Toggle(sidebarTitles[m.language],isOn:controls.sidebarEnabled)
                Toggle(deviceTitles[m.language],isOn:controls.deviceIcons)
                if m.sidebarEnabled { Toggle(w[10],isOn:controls.counts) }
            }
            case 2:
            SettingsGroup {
                Toggle(w[11],isOn:controls.sensitive)
                Toggle(w[12],isOn:controls.classes)
                Toggle(w[13],isOn:controls.paths)
            }
            case 3:
            SettingsGroup {
                Toggle(w[14],isOn:controls.auto)
                Picker(w[15],selection:controls.seconds) {
                    ForEach([2,5,10,30,60],id:\.self) { Text("\($0) s").tag($0) }
                }
                if m.archive != nil { Label(m.archive!.name,systemImage:"pause.circle") }
            }
            case 4:
            SettingsGroup {
                Toggle(w[16],isOn:controls.hex)
                Toggle(w[17],isOn:controls.stripes)
                Stepper(w[20]+" · "+String(m.size)+" pt",value:controls.size,in:10...18)
            }
            default:
            SettingsGroup {
                Picker(labels[m.language][1],selection:Binding(get:{m.language},set:{ n in
                    explorer.index = n
                    UserDefaults.standard.set(n,forKey:"language")
                    explorer.rebuild()
                })) {
                    ForEach(languages.indices,id:\.self) { Text(languages[$0]).tag($0) }
                }
                Toggle(w[18],isOn:$dark).onChange(of:dark) {
                    explorer.dark = dark
                    explorer.appearance()
                    explorer.rebuild()
                }
            }
            }
        }.controlSize(.small).font(.system(size:11)).frame(width:414).fixedSize(horizontal:false,vertical:true)
            .background(Color(nsColor:.windowBackgroundColor))
            .onReceive(m.$tab.removeDuplicates().dropFirst()) { _ in revision += 1 }
            .onReceive(m.$language.removeDuplicates().dropFirst()) { _ in revision += 1 }
            .onReceive(m.$sidebarEnabled.removeDuplicates().dropFirst()) { _ in revision += 1 }
            .onReceive(m.$size.removeDuplicates().dropFirst()) { _ in revision += 1 }
            .onReceive(m.$archive.map { $0?.name }.removeDuplicates().dropFirst()) { _ in revision += 1 }
            .onReceive(m.$columns.removeDuplicates().dropFirst()) { _ in revision += 1 }
            .onReceive(m.$showPath.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$expandOnOpen.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$deviceIcons.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$counts.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$sensitive.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$classes.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$paths.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$auto.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$seconds.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$hex.dropFirst()) { _ in revision += 1 }
            .onReceive(m.$stripes.dropFirst()) { _ in revision += 1 }
            .onGeometryChange(for:CGFloat.self) { $0.size.height } action: { height in
                DispatchQueue.main.async { explorer.fitPreferences(height) }
            }
    }
}
extension Explorer {
    @objc func preferences() {
        if settingsWindow == nil {
            let view = SettingsView(m:model,tab:Binding(get:{ [model] in model.tab },set:{ [model] in model.tab = $0 }))
            let content = NSHostingView(rootView:view)
            content.sizingOptions = []
            let w = NSWindow(contentRect:NSMakeRect(0,0,414,200),styleMask:[.titled,.closable],backing:.buffered,defer:false)
            w.contentView = content
            w.isReleasedWhenClosed = false
            w.delegate = self
            w.center()
            settingsWindow = w
        }
        settingsWindow?.title = preferenceText[index][0]+" · IOViewExplorer "+appVersion
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
    }
    func fitPreferences(_ height: CGFloat) {
        guard let w = settingsWindow, height.isFinite, height > 0 else { return }
        let target = ceil(height)
        let delta = target - w.contentRect(forFrameRect:w.frame).height
        guard abs(delta) >= 1 else { return }
        var frame = w.frame
        frame.origin.y -= delta
        frame.size.height += delta
        w.setFrame(frame,display:true)
    }
    func configureTimer() {
        automatic?.invalidate()
        automatic = nil
        if model.auto && model.archive == nil && model.audit == nil {
            automatic = Timer.scheduledTimer(withTimeInterval:Double(max(2,model.seconds)),repeats:true) { [weak self] _ in
                guard let self, NSApp.modalWindow == nil, !self.window.inLiveResize,
                      self.window.attachedSheet == nil,
                      !self.updatesStarted || !self.updateController.updater.sessionInProgress else { return }
                self.model.load()
            }
            automatic?.tolerance = min(1,Double(max(2,model.seconds))*0.1)
        }
        rebuild()
    }
    func switchSource(_ archive:Archive?) {
        let m = model
        m.archive = archive
        m.query = ""; m.filter = ""; m.expanded = []; m.selected = nil
        m.fields = []; m.entries = []; m.forward = []; m.back = []; m.pendingPath = nil
        configureTimer()
        let p = m.available.contains("IOService") ? "IOService" : m.available[0]
        if m.plane == p { m.load() } else { m.plane = p }
    }
    func openCapture() {
        guard !model.busy else { NSSound.beep(); return }
        let panel = NSOpenPanel()
        if let type = UTType(filenameExtension:"ioreg") { panel.allowedContentTypes = [type] }
        guard panel.runModal() == .OK, let url = panel.url else { return }
        model.busy = true
        DispatchQueue.global(qos:.userInitiated).async {
            let archive = try? Archive(url:url)
            DispatchQueue.main.async {
                self.model.busy = false
                if let archive { self.switchSource(archive) }
                else {
                    let alert = NSAlert()
                    alert.messageText = labels[self.index][5]+" · "+url.lastPathComponent
                    alert.runModal()
                }
            }
        }
    }
}

private struct SettingsGroup<Content:View>:View {
    @ViewBuilder var content:Content
    var body: some View {
        VStack(alignment:.leading,spacing:7) {
            content
        }.toggleStyle(.checkbox).frame(maxWidth:.infinity,alignment:.leading)
            .padding(.horizontal,16).padding(.vertical,13)
    }
}
