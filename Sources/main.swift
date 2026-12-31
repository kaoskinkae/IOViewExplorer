import Combine
import Sparkle
import AppKit
import SwiftUI

let appVersion = Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? "DEV"
let supportedCodes = ["en","es","fr","it","de","pt"]
if let language = UserDefaults.standard.object(forKey:"language") as? Int, supportedCodes.indices.contains(language) {
    UserDefaults.standard.register(defaults:["AppleLanguages":[supportedCodes[language]]])
}
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
func morayIcon(_ color: NSColor) -> NSImage { NSImage(size: NSSize(width: 24, height: 18), flipped: true) { _ in
    let shape = NSBezierPath()
    shape.move(to:NSPoint(x:0,y:17))
    shape.curve(to:NSPoint(x:15,y:2),controlPoint1:NSPoint(x:2.67,y:9),controlPoint2:NSPoint(x:7.67,y:4))
    shape.curve(to:NSPoint(x:24,y:4),controlPoint1:NSPoint(x:19.67,y:0.67),controlPoint2:NSPoint(x:22.67,y:1.33))
    for (x,y) in [(21.0,5.0),(20,7),(19,5.8),(17,6.4),(16,8.5),(15,7),(9,11.6),(16,10),(17,8.6),(18,9.6),(21,8),(22,6.5),(23,7)] {
        shape.line(to:NSPoint(x:x,y:y))
    }
    shape.curve(to:NSPoint(x:11,y:17),controlPoint1:NSPoint(x:21.67,y:11),controlPoint2:NSPoint(x:17.67,y:14.33))
    shape.close()
    shape.appendOval(in:NSRect(x:9,y:5.1,width:2.8,height:2.8))
    shape.windingRule = .evenOdd
    color.setFill()
    shape.fill()
    return true
}
}
let eel = morayIcon(.black)
eel.isTemplate = true
let statusIcon = eel
let squareIcon = NSImage(size:NSSize(width:19,height:19),flipped:false) { rect in
    let shape = NSBezierPath(roundedRect:rect.insetBy(dx:0.35,dy:0.35),xRadius:4.7,yRadius:4.7)
    NSColor.white.setFill()
    shape.fill()
    NSColor.black.withAlphaComponent(0.25).setStroke()
    shape.lineWidth = 0.6
    shape.stroke()
    morayIcon(.black).draw(in:NSRect(x:1.55,y:3.45,width:15.9,height:12.1))
    return true
}
squareIcon.isTemplate = false
item.button?.toolTip = "IOViewExplorer"
let languages = ["English","Español","Français","Italiano","Deutsch","Português"]
let labels = [
 ["Open","Language","Quit","Refresh","Reading…","Read error"],
 ["Abrir","Idioma","Salir","Actualizar","Leyendo…","Error de lectura"],
 ["Ouvrir","Langue","Quitter","Actualiser","Lecture…","Erreur de lecture"],
 ["Apri","Lingua","Esci","Aggiorna","Lettura…","Errore di lettura"],
 ["Öffnen","Sprache","Beenden","Aktualisieren","Laden…","Lesefehler"],
 ["Abrir","Idioma","Sair","Atualizar","A ler…","Erro de leitura"]
]
class Explorer: NSObject, NSWindowDelegate, NSApplicationDelegate {
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showWindow()
        return false
    }

    func windowDidDeminiaturize(_ notification: Notification) {
        guard notification.object as? NSWindow === window else { return }
        model.restoreTreeGuides()
    }

    func windowWillClose(_ notification: Notification) {
        guard let closed = notification.object as? NSWindow else { return }
        if closed === graphicsWindow { graphicsWindow=nil }
        if closed === monitorWindow { monitorWindow = nil }
        panelWindows = panelWindows.filter { $0.value !== closed }
        if closed === settingsWindow { settingsWindow = nil }
        if closed === aboutWindow { aboutWindow = nil }
    }
    let window = NSWindow(contentRect:NSMakeRect(0,0,950,630),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
    let model = Model()
    var automatic: Timer?
    let updateController = SPUStandardUpdaterController(startingUpdater:false,updaterDelegate:nil,userDriverDelegate:nil)
    var updatesStarted = false
    var downloadObservation:NSKeyValueObservation?
    var checking = false
    var bookmarks = UserDefaults.standard.stringArray(forKey:"paths") ?? []
    var panelWindows = [PanelKind:NSWindow]()
    var graphicsWindow:NSWindow?
    var monitorWindow:NSWindow?
    weak var fbMonitor:FBMonitor?
    var settingsWindow:NSWindow?
    var aboutWindow: NSWindow?
    @objc func about() {
        if aboutWindow == nil {
            let panel = NSWindow(contentViewController:NSHostingController(rootView:About(m:model)))
            panel.styleMask = [.titled,.closable]
            panel.isReleasedWhenClosed = false
            panel.delegate = self
            panel.center()
            aboutWindow = panel
        }
        aboutWindow?.title = words[index][0] + " IOViewExplorer"
        aboutWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
    }
    var index = ["en","es","fr","it","de","pt"].firstIndex(of:String(Locale.preferredLanguages.first?.prefix(2) ?? "en")) ?? 0
    var dark = UserDefaults.standard.bool(forKey:"dark")
    func appearance() {
        NSApp.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
    }
    var square = UserDefaults.standard.object(forKey:"squareIcon") as? Bool ?? false
    @objc func toggleSquare() {
        square.toggle()
        UserDefaults.standard.set(square,forKey:"squareIcon")
        rebuild()
    }
    @objc func toggleSidebar() { model.sidebarEnabled.toggle() }
    @objc func toggleDark() {
        dark.toggle()
        UserDefaults.standard.set(dark,forKey:"dark")
        appearance()
        rebuild()
    }
    private var titleSubscription: AnyCancellable?
    func setup() {
        appearance()
        if let n = UserDefaults.standard.object(forKey:"language") as? Int, labels.indices.contains(n) { index = n }
        NSApp.delegate = self
        window.delegate = self
        window.isReleasedWhenClosed = false
        titleSubscription = model.$plane.combineLatest(model.$selected)
            .map { plane, node in
                ["IOViewExplorer", plane, node?.name].compactMap { $0 }.joined(separator:" — ")
            }
            .removeDuplicates()
            .sink { [weak self] title in self?.window.title = title }
        let browser = NSHostingView(rootView:Browser(m:model))
        browser.sizingOptions = []
        window.contentMinSize = NSSize(width:740,height:460)
        window.contentView = browser
        window.setContentSize(NSSize(width:1120,height:710))
        window.center()
        rebuild()
    }
    func rebuild() {
        model.language = index
        settingsWindow?.title = preferenceText[index][0]+" · IOViewExplorer "+appVersion
        aboutWindow?.title = words[index][0] + " IOViewExplorer"
        let l = labels[index]
        let menu = NSMenu()
        func add(_ title:String,_ action:Selector) {
            menu.addItem(withTitle:title,action:action,keyEquivalent:"").target = self
        }
        add(l[0]+" IOViewExplorer",#selector(showWindow))
        add(reloadTreeTitle,#selector(refresh))
        let sub = NSMenu()
        for (i,name) in languages.enumerated() {
            let option = sub.addItem(withTitle:name,action:#selector(change(_:)),keyEquivalent:"")
            option.target = self
            option.tag = i
            option.state = i == index ? .on : .off
        }
        let options = NSMenu()
        let names = ["Options","Opciones","Options","Opzioni","Optionen","Opções"]
        let modes = ["Dark Mode","Modo oscuro","Mode sombre","Modalità scura","Dunkelmodus","Modo escuro"]
        options.title = names[index]
        options.addItem(withTitle:"IOViewExplorer  v"+appVersion,action:nil,keyEquivalent:"")
        options.addItem(.separator())
        options.addItem(withTitle:preferenceText[index][0]+"…",action:#selector(preferences),keyEquivalent:"").target = self
        menu.addItem(withTitle:names[index],action:nil,keyEquivalent:"").submenu = options
        options.addItem(withTitle:l[1],action:nil,keyEquivalent:"").submenu = sub
        let side = options.addItem(withTitle:sidebarTitles[index],action:#selector(toggleSidebar),keyEquivalent:"")
        side.target = self
        side.state = model.sidebarEnabled ? .on : .off
        item.button?.image = square ? squareIcon : statusIcon
        let titles = ["Square menu bar icon","Icono cuadrado en la barra","Icône carrée dans la barre","Icona quadrata nella barra","Quadratisches Menüleistensymbol","Ícone quadrado na barra"]
        let icon = options.addItem(withTitle:titles[index],action:#selector(toggleSquare),keyEquivalent:"")
        icon.target = self
        icon.state = square ? .on : .off
        let toggle = options.addItem(withTitle:modes[index],action:#selector(toggleDark),keyEquivalent:"")
        toggle.target = self
        toggle.state = dark ? .on : .off
        add(words[index][0]+" IOViewExplorer",#selector(about))
        menu.addItem(.separator())
        menu.addItem(withTitle:l[2],action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        item.menu = menu
        installMenus(options:options.copy() as! NSMenu)
    }
    @objc func change(_ sender:NSMenuItem) {
        index = sender.tag
        UserDefaults.standard.set(index,forKey:"language")
        rebuild()
    }
    @objc func showWindow() {
        let reopening = !window.isVisible && !window.isMiniaturized
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
        if reopening { model.restoreTreeGuides() }
        NSApp.activate(ignoringOtherApps:true)
        if model.entries.isEmpty { model.load() }
    }
    func reloadTree() {
        model.restoreTreeGuides()
        if !model.busy { model.load() }
    }
    @objc func refresh() { showWindow(); reloadTree() }
}
let explorer = Explorer()
explorer.setup()
#if !SMOKE && !AUDIT_TEST
explorer.setupUpdates()
#endif
if let path = UserDefaults.standard.string(forKey:"initialPath"), !path.isEmpty {
    explorer.model.pendingPath = String(path.dropFirst(explorer.model.plane.count+1))
}
#if !SMOKE && !AUDIT_TEST
explorer.configureTimer()
#endif
explorer.showWindow()
#if SMOKE
func capture(_ window: NSWindow, _ file: String) {
    guard let v = window.contentView, let rep = v.bitmapImageRepForCachingDisplay(in:v.bounds) else { exit(2) }
    v.cacheDisplay(in:v.bounds,to:rep)
    try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:file))
}
DispatchQueue.main.asyncAfter(deadline:.now()+2) {
    let m = explorer.model
    print(m.entries.count,m.fields.count)
    guard m.entries.count > 1, !m.fields.isEmpty else { exit(3) }
    if m.expandOnOpen { precondition(m.visible.count == m.entries.count) }
    m.query = "usb"
    print(m.visible.count)
    guard let target = m.visible.first else { exit(4) }
    m.reveal(target)
    m.select(target)
    m.go(true)
    precondition(m.selected?.depth == 0)
    m.go(false)
    precondition(m.selected?.id == target.id)
    precondition(m.visible.contains { $0.id == target.id })
    explorer.index = 1
    explorer.rebuild()
    for i in 0..<6 {
        explorer.index = i
        explorer.rebuild()
        precondition(NSApp.mainMenu!.items.count >= 9)
    }
    explorer.index = 1
    explorer.rebuild()
    print(NSApp.mainMenu!.items.map { $0.title })
    let view = VStack(spacing:0) {
        ForEach([1.5,3.5,7.0],id: \.self) { t in Cove(time:t).frame(width:400,height:400) }
        HStack { Image(nsImage:statusIcon); Image(nsImage:squareIcon) }.frame(width:420,height:24).background(Color.indigo)
    }
    let png = ImageRenderer(content:view).nsImage!
    try! NSBitmapImageRep(data:png.tiffRepresentation!)!.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"Cueva.png"))
    explorer.about()
    explorer.preferences()
    DispatchQueue.main.asyncAfter(deadline:.now()+1) {
        capture(explorer.settingsWindow!,"test-settings.png")
        let tall = explorer.settingsWindow!.frame.height
        if CommandLine.arguments.count == 1 {
        m.tab = 5
        DispatchQueue.main.asyncAfter(deadline:.now()+0.5) {
            print("Settings",tall,explorer.settingsWindow!.frame.height)
            capture(explorer.settingsWindow!,"test-general.png")
            exit(tall > explorer.settingsWindow!.frame.height ? 0 : 7)
        }
        }
        capture(explorer.window,"test-main.png")
        capture(explorer.aboutWindow!,"test-about.png")
        guard CommandLine.arguments.count > 1 else { return }
        let file = URL(fileURLWithPath:CommandLine.arguments[1])
        let snapshot = try! Archive(url:file)
        func waitForTree(_ tries:Int = 100,_ done:@escaping ()->Void) {
            if !m.busy && !m.entries.isEmpty && !m.fields.isEmpty { done(); return }
            if tries == 0 { print("timeout",m.busy,m.entries.count,m.fields.count,m.error,m.plane);exit(5) }
            DispatchQueue.main.asyncAfter(deadline:.now()+0.1) { waitForTree(tries-1,done) }
        }
        explorer.switchSource(snapshot)
        waitForTree {
            precondition(!m.entries.isEmpty && !m.fields.isEmpty && m.archive != nil)
            print("Fields",m.fields.count)
            print("Archive",m.entries.count)
            explorer.switchSource(nil)
            waitForTree {
                precondition(m.archive == nil && !m.entries.isEmpty && !m.fields.isEmpty)
                print("Live",m.entries.count)
                exit(0)
            }
        }
    }
}
#endif
#if AUDIT_TEST
DispatchQueue.main.asyncAfter(deadline:.now()+4) {
    let m = explorer.model
    precondition(!m.busy && !m.entries.isEmpty)
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString+".txt")
    m.startAudit(url:url,seconds:5)
    DispatchQueue.main.asyncAfter(deadline:.now()+9) {
        guard let report = try? String(contentsOf:url,encoding:.utf8) else { exit(6) }
        print(report.split(separator:"\n").prefix(3))
        try? FileManager.default.removeItem(at:url)
        exit(0)
    }
}
#endif
#if UPDATE_TEST
DispatchQueue.main.asyncAfter(deadline:.now()+5) {
    let updater = explorer.updateController.updater
    precondition(updater.canCheckForUpdates && !explorer.model.entries.isEmpty)
    precondition(NSApp.mainMenu?.item(at:1)?.submenu?.item(withTag:53) != nil)
    print("Updater and PCI menu ready",explorer.model.entries.count)
    exit(0)
}
#endif
app.run()
