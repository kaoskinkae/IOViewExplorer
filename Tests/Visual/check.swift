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
check(!m.deviceIcons,"icons default")
check(appVersion == "1.5.1","version")
w.setContentSize(NSSize(width:800,height:460))
explorer.showWindow()
settle()
let data = try! PropertyListSerialization.data(fromPropertyList:["vendor-id":0x8086,"device-id":0x1234,"IOName":"display","model":"Demo GPU"],format:.binary,options:0)
func demo(_ name:String,_ index:Int) -> Entry {
    Entry(id:"Root/"+name,number:UInt64(index),ref:.saved(data),name:name,kind:"IOService",path:"/Root/"+name,depth:1)
}
var root = Entry(id:"Root",number:0,ref:.saved(data),name:"Root",kind:"IORegistryEntry",path:"/Root",depth:0)
root.children = ["CPU0","IGPU","HDEF@1B","XHC","AppleIntelEthernet","AppleBluetoothUSB","IONVMeController","RTC"].enumerated().map { demo($0.element,$0.offset+1) }
let symbols = root.children.compactMap { $0.deviceSymbol }
check(symbols == ["cpu","display","speaker.wave.2","cable.connector","network","bluetooth","internaldrive"],"symbols")
root.children[1].changed = ["model"]
root.children[3].inserted = true
root.children[5].removed = Date()
root.children[5].changed = ["model"]
m.entries = root.all
m.indexTree(root)
m.expanded = []
check(m.visible.count == 1 && RegistryState.allCases.allSatisfy{m.totals[$0] == 1},"collapsed counts")
m.expanded = ["Root"]
m.select(root.children[1])
m.deviceIcons = true
for dark in [false,true] {
    explorer.dark = dark
    explorer.appearance()
    settle()
    let view = w.contentView!
    view.layoutSubtreeIfNeeded()
    let bitmap = view.bitmapImageRepForCachingDisplay(in:view.bounds)!
    view.cacheDisplay(in:view.bounds,to:bitmap)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)
    view.effectiveAppearance.performAsCurrentDrawingAppearance {
        NSColor.windowBackgroundColor.setFill()
        view.bounds.fill(using:.destinationOver)
    }
    NSGraphicsContext.restoreGraphicsState()
    let name = dark ? "Oscuro" : "Claro"
    try! bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/visual/"+name+".png"))
}
m.deviceIcons = false
func node(_ name:String,_ depth:Int,_ children:[Entry] = []) -> Entry {
    Entry(id:"/"+name,number:1,ref:.saved(data),name:name,kind:"IOService",path:"/"+name,depth:depth,children:children)
}
let usb = node("XHC@14",2,[node("XHC@14000000",3,[node("HS01@14100000",4),node("SS01",4),node("HS02@14200000",4)])])
let pci = node("PCI0@0",1,[node("SATA@17",2,[node("AppleIntelPchSeriesAHCI",3)]),usb,node("RTC",2)])
let tree = node("Root",0,[pci])
m.entries = tree.all
m.indexTree(tree)
m.expanded = []
m.select(usb)
m.query = "HS"
settle()
check(m.results.count == 3 && m.visible.count == 8,"HS hits and ancestors")
check(m.searchTree.lines["/HS02@14200000"] == [false,false,false,false],"filtered guides")
check(m.expanded.isEmpty,"search expansion is temporary")
explorer.dark = false
explorer.appearance()
settle()
let v = w.contentView!
let rep = v.bitmapImageRepForCachingDisplay(in:v.bounds)!
v.cacheDisplay(in:v.bounds,to:rep)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:rep)
NSColor.windowBackgroundColor.setFill()
v.bounds.fill(using:.destinationOver)
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/visual/HS.png"))
m.query = "none-987"
check(m.visible.isEmpty,"empty search")
m.query = ""
check(m.visible.count == 1,"restore expansion")
print("HS search OK")
m.entries = []
check(RegistryState.allCases.allSatisfy{m.totals[$0] == 0},"reset")
print("PASS 7 symbols, default, counters, collapsed and reset, light/dark")
exit(0)
