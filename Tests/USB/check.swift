UserDefaults.standard.setVolatileDomain(["language":1],forName:UserDefaults.argumentDomain)
let explorer=Explorer()
let w=panelText[1]
func node(_ id:String,_ name:String,_ kind:String,_ children:[Entry]=[])->Entry {
    Entry(id:id,number:0,ref:.saved(Data()),name:name,kind:kind,path:"/"+id,depth:0,children:children)
}
let device=node("mouse","Mouse","IOUSBHostDevice")
let hub=node("hub","Hub","IOUSBHostDevice",[node("hubport","Port","AppleUSB30HubPort",[device])])
let sample=node("root","root","IOService",[
    node("a","XHC@1","AppleUSBXHCI",[
        node("p1","SS05@14b00000","AppleUSB30XHCIPort",[hub]),
        node("p2","HS01@a","AppleUSB20XHCIPort"),
        node("p3","SSP12","AppleUSB30XHCIPort")]),
    node("b","XHC@2","AppleUSBXHCI",[
        node("p4","SS07","AppleUSB30XHCIPort"),
        node("p5","HS23","AppleUSB20XHCIPort"),
        node("p6","USB-C","AppleUSBHostPort")])
])
for words in panelText {
    let result=PanelData.usb(words,root:sample) { entry,key in
        guard entry?.id=="p1" else {return nil}
        if key=="device-properties" {return ["acpi-path":"IOACPIPlane:/XHC/RHUB/SS07@17"]}
        if key=="port" {return Data([23,0,0,0])}
        return nil
    }
    precondition(result.usbPorts.map(\.name)==["SS07","HS01","SSP12","SS07","HS23","USB-C"])
    precondition(result.usbPorts.filter(\.occupied).map(\.id)==["p1"])
    precondition(result.rows.map(\.a)==["SS07","SS07"])
    precondition(result.report.contains("SS07 (IORegistry: SS05)") && result.report.contains("SSP12"))
}
precondition(USBPortInfo.label("SS05","/SS07@17",21)=="SS05")
precondition(USBPortInfo.label("SS05",nil,23)=="SS05")
precondition(USBPortInfo.label("HS1",nil,1)=="HS01")
precondition(USBPortInfo.label("SS02","/RHUB@0",18)=="SS02")
let live=try PanelData.usb(w)
print(live.usbPorts.map(\.name),live.usbPorts.filter(\.occupied).map(\.name))
print("USB OK")
if CommandLine.arguments.contains("--window") {
    MainActor.assumeIsolated {
        explorer.index=1
        let item=NSMenuItem()
        item.tag=1700+PanelKind.usb.rawValue
        explorer.showPanel(item)
        RunLoop.main.run(until:Date().addingTimeInterval(2))
        let view=explorer.panelWindows[.usb]!.contentView!
        view.layoutSubtreeIfNeeded()
        let b=view.bitmapImageRepForCachingDisplay(in:view.bounds)!
        view.cacheDisplay(in:view.bounds,to:b)
        try! b.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/usb/view.png"))
        explorer.panelWindows[.usb]?.close()
    }
}
