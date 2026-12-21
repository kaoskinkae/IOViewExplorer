import SwiftUI
import UniformTypeIdentifiers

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
    @ObservedObject var m: Model
    @AppStorage("initialPlane") var initial = "IOService"
    @AppStorage("initialPath") var bookmark = ""
    @AppStorage("dark") var dark = false
    @Binding var tab: Int
    let icons = ["rectangle.split.2x1","magnifyingglass","arrow.clockwise","list.bullet.rectangle","gearshape"]
    var w:[String] { preferenceText[m.language] }
    var body: some View {
        VStack(spacing:0) {
            HStack(spacing:4) {
                ForEach(1...5,id:\.self) { i in
                    Button { tab = i } label: {
                        VStack(spacing:6) {
                            Image(systemName:icons[i-1]).font(.title2)
                            Text(w[i]).font(.callout).lineLimit(1).minimumScaleFactor(0.75)
                        }.frame(maxWidth:.infinity).padding(.vertical,9)
                        .background(tab == i ? Color.teal.opacity(0.17) : Color.clear,in:RoundedRectangle(cornerRadius:10))
                        .foregroundStyle(tab == i ? Color.teal : Color.primary)
                    }.buttonStyle(.plain)
                }
            }.padding(10)
            Divider()
            switch tab {
            case 1:
            SettingsGroup {
                Picker(w[21],selection:$m.columns) {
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
                Toggle(w[9],isOn:$m.showPath)
                Toggle(expandTitles[m.language],isOn:$m.expandOnOpen)
                Toggle(sidebarTitles[m.language],isOn:$m.sidebarEnabled)
                if m.sidebarEnabled { Toggle(w[10],isOn:$m.counts) }
            }
            case 2:
            SettingsGroup {
                Toggle(w[11],isOn:$m.sensitive)
                Toggle(w[12],isOn:$m.classes)
                Toggle(w[13],isOn:$m.paths)
            }
            case 3:
            SettingsGroup {
                Toggle(w[14],isOn:$m.auto)
                Picker(w[15],selection:$m.seconds) {
                    ForEach([2,5,10,30,60],id:\.self) { Text("\($0) s").tag($0) }
                }
                if m.archive != nil { Label(m.archive!.name,systemImage:"pause.circle") }
            }
            case 4:
            SettingsGroup {
                Toggle(w[16],isOn:$m.hex)
                Toggle(w[17],isOn:$m.stripes)
                Stepper(w[20]+" · "+String(m.size)+" pt",value:$m.size,in:10...18)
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
            Divider()
            HStack {
                Image(nsImage:eel).foregroundStyle(.teal)
                Text("IOViewExplorer").font(.callout.bold())
                Spacer()
                Text("v"+appVersion).font(.system(.callout,design:.monospaced)).foregroundStyle(.secondary)
            }.padding(.horizontal,18).padding(.vertical,8)
        }.frame(width:660).fixedSize(horizontal:false,vertical:true).background(Color(nsColor:.windowBackgroundColor)).tint(.teal)
    }
}
extension Explorer {
    @objc func preferences() {
        if settingsWindow == nil {
            let content = NSHostingController(rootView:SettingsView(m:model,tab:Binding(get:{ self.model.tab },set:{ self.model.tab = $0 })))
            content.sizingOptions = [.preferredContentSize,.minSize,.maxSize]
            let w = NSWindow(contentViewController:content)
            w.styleMask = [.titled,.closable]
            w.isReleasedWhenClosed = false
            w.center()
            settingsWindow = w
        }
        settingsWindow?.title = preferenceText[index][0]+" · IOViewExplorer"
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
    }
    func configureTimer() {
        automatic?.invalidate()
        automatic = nil
        if model.auto && model.archive == nil && model.audit == nil {
            automatic = Timer.scheduledTimer(withTimeInterval:Double(max(2,model.seconds)),repeats:true) { [weak self] _ in
                self?.model.load()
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
        window.title = archive.map { "IOViewExplorer — "+$0.name } ?? "IOViewExplorer"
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
        VStack(spacing:0) {
            Group(subviews:content) { rows in
                ForEach(rows) { row in
                    if row.id != rows.first?.id { Divider() }
                    row.frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,9)
                }
            }
        }.toggleStyle(.switch).padding(.horizontal,16)
        .background(Color.primary.opacity(0.055),in:RoundedRectangle(cornerRadius:12))
        .padding(16)
    }
}
