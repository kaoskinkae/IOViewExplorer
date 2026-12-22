UserDefaults.standard.setVolatileDomain(["auto":false,"language":1],forName:UserDefaults.argumentDomain)
let explorer = Explorer()
MainActor.assumeIsolated {
explorer.setup()
let audits = NSApp.mainMenu!.items[4].submenu!
precondition(audits.title == "Auditorías")
for tag in [38,52,53,55,56] { precondition(audits.item(withTag:tag) != nil) }
print(audits.items.map { $0.title })
precondition(audits.items.allSatisfy{$0.isSeparatorItem || ($0.image != nil && $0.submenu == nil)})
let item=audits.items.first{$0.title.contains("framebuffer")}!
explorer.showFB(item)
RunLoop.main.run(until:Date().addingTimeInterval(2.5))
let monitor = explorer.fbMonitor!
let live = monitor.session.rows
precondition(!live.isEmpty)
for row in live { print(row.summary,row.gpu,row.vendor,row.product,row.aspect) }
func capture(_ filename:String,_ target:NSView?=nil) {
let view = target ?? explorer.monitorWindow!.contentView!
view.layoutSubtreeIfNeeded()
let bitmap = view.bitmapImageRepForCachingDisplay(in:view.bounds)!
view.cacheDisplay(in:view.bounds,to:bitmap)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)
NSColor(white:0.94,alpha:1).setFill()
view.bounds.fill(using:.destinationOver)
NSGraphicsContext.restoreGraphicsState()
try! bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/framebuffer/\(filename).png"))
 }
capture("Monitores")
monitor.technical=true
RunLoop.main.run(until:Date().addingTimeInterval(0.6))
precondition(monitor.technical)
capture("Conectores")
let mock:[String:Any] = ["framebuffer-patch-enable":1,"framebuffer-con2-enable":1,"framebuffer-con2-alldata":Data([2,4,10,0,0,8,0,0,135,1,0,0])]
let patch = FBInjection(slot:2,wide:false) { mock[$0] }
precondition(patch.index == "2" && patch.pipe == "0x0A" && patch.bus == "0x04" && patch.flags == "0x00000187")
precondition(FBInjection(slot:2,wide:true){mock[$0]}.bus == "—")
let box=explorer.hardwarePrompt(privateMode:false,protected:false)
box.layout()
box.window.orderFront(nil)
RunLoop.main.run(until:Date().addingTimeInterval(0.35))
capture("DSDT",box.window.contentView!)
box.window.orderOut(nil)
let mapping=readTree("IOUSB")?.all.map{USBTrace.physicalPort($0)} ?? []
print("Ports",mapping)
precondition(NetworkOrder.preferred("b",["a","b","c"]) == ["b","a","c"])
for language in 0..<6 {
    explorer.index=language
    explorer.rebuild()
    let menus=NSApp.mainMenu!.items.compactMap(\.submenu)
    precondition(menus[4].items.compactMap(\.submenu).isEmpty)
    for tag in [53,55,56] { precondition(menus[4].item(withTag:tag)?.isHidden == true) }
    let visible = menus[4].items.filter { !$0.isHidden }
    precondition(visible.last?.isSeparatorItem == false)
    precondition(visible.contains { $0.tag == 52 })
    for tag in [38,52,53,55,56,1700,1701,1702,1703,1704,1705] {
        precondition(menus.filter{$0.item(withTag:tag) != nil}.count == 1)
    }
}
var test = FBSession()
var r = FBPort(id:"GPU/FB0")
r.fb = "2"
precondition(r.shortName == "Framebuffer@2")
r.name = "Demo"; r.edid = Data([1,2,3]); r.connected = true
test.update([r]); test.update([r])
precondition(test.changes.isEmpty)
r.mode = "1920 × 1080"
test.update([r]); test.update([r])
test.update([FBPort(id:r.id)])
precondition(test.rows[0].removed && test.rows[0].name == "Demo")
test.update([r])
precondition(test.changes.count == 3 && !test.rows[0].removed)
for raw in [false,true] {
    try! test.export(URL(fileURLWithPath:"build/framebuffer/test-\(raw).zip"),[r.id:"Rear HDMI"],raw)
}
explorer.monitorWindow!.close()
precondition(explorer.monitorWindow == nil)
print("PASS")
exit(0)
}
