UserDefaults.standard.setVolatileDomain(["seconds":2, "auto":true, "language":1],forName:UserDefaults.argumentDomain)
let explorer = Explorer()
explorer.setup()
let m = explorer.model
guard m.auto && m.seconds == 2 else {print("Timer configuration failed"); exit(2)}
func countSettings(_ menu:NSMenu) -> Int {
    menu.items.reduce(0) { count, item in count + (item.action == #selector(Explorer.preferences) ? 1:0) + (item.submenu.map(countSettings) ?? 0) }
}
guard let menu = NSApp.mainMenu, countSettings(menu) == 1 else {print("Settings count failed"); exit(3)}
explorer.window.setContentSize(NSSize(width:740,height:480))
explorer.window.orderFront(nil)
var samples = 0
var refreshes = 0
let token = m.$entries.sink { if !$0.isEmpty { samples += 1 } }
let display = m.displayRefresh.objectWillChange.sink { refreshes += 1 }
explorer.configureTimer()
m.load()
let startDate = Date()
var ticks = 0
Timer.scheduledTimer(withTimeInterval:1,repeats:true) { timer in
    ticks += 1
    if ticks % 5 == 0 { print(ticks,samples,explorer.settingsWindow?.frame.height ?? 0); fflush(stdout) }
    switch ticks {
    case 5: explorer.preferences()
    case 8: m.tab = 2
    case 11: explorer.settingsWindow?.close()
    case 14: precondition(explorer.settingsWindow == nil); explorer.about()
    case 18: explorer.aboutWindow?.close()
    case 21: precondition(explorer.aboutWindow == nil); explorer.window.orderOut(nil)
    case 40: explorer.window.orderFront(nil)
    case 47: explorer.window.setContentSize(NSSize(width:1000,height:600))
    case 55: explorer.window.setContentSize(NSSize(width:740,height:480))
    case 96:
        print("Seconds",Date().timeIntervalSince(startDate),"samples",samples,"updates",refreshes,"rows",m.entries.count)
        exit(samples >= 25 && !m.entries.isEmpty && !m.fields.isEmpty ? 0:2)
    default: break
    }
}
app.run()
