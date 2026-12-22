UserDefaults.standard.setVolatileDomain(["auto":false,"language":1],forName:UserDefaults.argumentDomain)
let explorer=Explorer()
MainActor.assumeIsolated {
explorer.setup()
for k in [PanelKind.storage] {
    let info=try! PanelData.load(k,panelText[1])
    if info.headers.isEmpty {continue}
    print(k,info.rows.count)
    print(info.rows.filter{$0.bootDisk}.map{$0.id})
    let item=NSMenuItem()
    item.tag=1700+k.rawValue
    explorer.showPanel(item)
    RunLoop.main.run(until:Date().addingTimeInterval(k == .storage ? 15 : k == .usb ? 1.5 : 3))
    let view=explorer.panelWindows[k]!.contentView!
    view.layoutSubtreeIfNeeded()
    let b=view.bitmapImageRepForCachingDisplay(in:view.bounds)!
    view.cacheDisplay(in:view.bounds,to:b)
    try! b.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/panels/\(k).png"))
    explorer.panelWindows[k]!.close()
}
exit(0)
}
