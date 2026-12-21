UserDefaults.standard.setVolatileDomain(["auto":false,"language":1,"columns":false,"initialPlane":"IOService","expandOnOpen":true],forName:UserDefaults.argumentDomain)
let explorer = Explorer()
explorer.setup()
let w = explorer.window
let m = explorer.model
func check(_ condition:Bool,_ message:String) {
    if !condition { print("FAIL",message); exit(1) }
}
func settle(_ seconds:Double = 0.7) {
    RunLoop.main.run(until:Date().addingTimeInterval(seconds))
    let end = Date().addingTimeInterval(8)
    while m.busy && Date() < end { RunLoop.main.run(until:Date().addingTimeInterval(0.1)) }
    w.displayIfNeeded()
}
func scrollViews(_ view:NSView) -> [NSScrollView] {
    (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
}
let file = NSApp.mainMenu!.items[1].submenu!
guard let item = file.item(withTag:31) else { exit(2) }
check(item.keyEquivalent == "r" && item.title == "Recargar árbol","menu")
w.setContentSize(NSSize(width:800,height:480))
explorer.showWindow()
settle(1.3)
guard m.visible.count > 70 else {exit(3)}
let selected = m.visible[60]
m.select(selected)
settle()
guard let scroll = scrollViews(w.contentView!).max(by:{ ($0.documentView?.frame.height ?? 0) < ($1.documentView?.frame.height ?? 0) }) else {exit(4)}
let offset = scroll.contentView.bounds.origin.y
let expanded = m.expanded
print("Initial",m.entries.count,offset)
check(offset > 0,"scrolled")
func verify(_ label:String,_ revision:UInt64) {
    settle(1.1)
    check(w.isVisible && !w.isMiniaturized,label+" visible")
    check(m.guideRevision > revision && m.treeLines[selected.id]?.count == selected.depth,label+" guides")
    check(m.selected?.id == selected.id && m.expanded.isSuperset(of:expanded),label+" selection and expansion")
    check(abs(scroll.contentView.bounds.origin.y-offset)<2,label+" scroll")
    print(label,"OK",m.guideRevision,scroll.contentView.bounds.origin.y)
}
var rev = m.guideRevision
w.miniaturize(nil)
settle()
check(w.isMiniaturized,"minimize")
m.treeLines.removeAll()
w.deminiaturize(nil)
verify("restore",rev)
rev = m.guideRevision
w.close()
settle()
m.treeLines.removeAll()
_ = explorer.applicationShouldHandleReopen(NSApp,hasVisibleWindows:false)
verify("reopen",rev)
rev = m.guideRevision
m.treeLines.removeAll()
explorer.command(item)
verify("reload",rev)
exit(0)
