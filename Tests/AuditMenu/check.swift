UserDefaults.standard.setVolatileDomain(["auto":false,"language":1],forName:UserDefaults.argumentDomain)
let explorer = Explorer()
MainActor.assumeIsolated {
explorer.setup()
let audits = NSApp.mainMenu!.items[4].submenu!
precondition(audits.title == "Auditorías")
for tag in [38,52,53,55,56] { precondition(audits.item(withTag:tag) != nil) }
for language in 0..<6 {
    explorer.index=language
    precondition(auditTerms18[language].count == 17 && updateWords[language].count == 6)
    explorer.rebuild()
    let menus=NSApp.mainMenu!.items.compactMap(\.submenu)
    precondition(menus[4].items.compactMap(\.submenu).isEmpty)
    for tag in [53,55,56] { precondition(menus[4].item(withTag:tag)?.isHidden == true) }
    let visible = menus[4].items.filter { !$0.isHidden }
    precondition(visible.last?.isSeparatorItem == false)
    precondition(visible.contains { $0.tag == 52 })
    for tag in [38,52,53,55,56,1700,1701,1702,1703,1704,1705,1706] {
        precondition(menus.filter{$0.item(withTag:tag) != nil}.count == 1)
    }
}
print("PASS: 6 languages")
explorer.index=1; explorer.rebuild()
let words=panelText[1]
for (a,b,code) in [("1.0.3","v1.0.3",1),("1.9","1.10.0",2),("2.0","1.8.9",4),("x","2.0",3),("1.0","2.0-beta",3)] {
    precondition(KextRelease.status(a,b)==code)
}
for value in ["AA:00:BB:01:CC:03","AA-00-BB-01-CC-03","AA00BB01CC03"] {precondition(!PanelData.masked(value).contains("AA"))}
let sample:PanelData.Map=["_name":"Bus","receptacle_1_tag":["current_speed_key":"40 Gb/s"],"_items":[["device_name_key":"Dock","firmware_version_key":"1.0"]]]
let tb=PanelData.thunderbolt([sample],words)
precondition(tb.rows.count==2 && tb.rows[0].b=="40 Gb/s" && tb.rows[1].name=="Dock")
precondition(PanelData.thunderbolt([["Thunderbolt":"no_hardware"]],words).rows.isEmpty)
print("PASS: versions, MAC and Thunderbolt")
for kind in [PanelKind.network,.bluetooth,.audio,.kext,.thunderbolt] {
    do {
        let data=try PanelData.load(kind,words)
        print(kind,data.rows.count)
        if kind == .network || kind == .bluetooth {
            precondition(data.rows.allSatisfy{$0.specs.contains(PanelData.hiddenMAC)})
            precondition(PanelData.masked(data.report)==data.report)
        }
        if kind == .audio {print(data.note)}
        if kind == .kext {
            let names=data.rows.map{$0.name}
            Task {
                let releases=await KextRelease.fetch(names)
                print("Verified sources",releases.count)
            }
        }
        let item=NSMenuItem()
        item.tag=1700+kind.rawValue
        explorer.showPanel(item)
        RunLoop.main.run(until:Date().addingTimeInterval(4))
        explorer.panelWindows[kind]?.close()
    } catch {print("FAIL",kind,error);exit(1)}
}
print("PASS: panels")
exit(0)
}
