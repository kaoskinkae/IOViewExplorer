UserDefaults.standard.setVolatileDomain(["language":1],forName:UserDefaults.argumentDomain)
let explorer=Explorer()
let w=panelText[1]
func node(_ id:String,_ name:String,_ kind:String,_ children:[Entry]=[])->Entry {
    Entry(id:id,number:0,ref:.saved(Data()),name:name,kind:kind,path:"/"+id,depth:0,children:children)
}
let pci="IOPCIDevice"
let root=node("root","root","IOService",[
    node("a","RP20@1B,3",pci,[node("dev1","GPU",pci),node("dev2","Audio",pci)]),
    node("b","RP03",pci),node("c","RP20",pci),node("d","RP02","IOACPIPlatformDevice")
])
for words in panelText {
    let result=PanelData.rootPorts(root.all,words) { entry,key in
        entry?.id.hasPrefix("dev")==true ? 1 : nil
    }
    precondition(result.rpPorts.map(\.name)==["RP03","RP20","RP20"])
    precondition(result.rpPorts.filter(\.occupied).map(\.id)==["a"])
    precondition(result.rows.count==2 && !result.report.contains("RP02"))
    precondition(PanelData.rootPorts([],words).rpPorts.isEmpty)
}
let live=PanelData.rootPorts(readTree("IOService")!.all,w)
print(live.rpPorts.map(\.name),live.rpPorts.filter(\.occupied).map(\.name))
if CommandLine.arguments.contains("--window") {
    MainActor.assumeIsolated {
        explorer.index=1
        let item=NSMenuItem()
        item.tag=1700+PanelKind.rootPorts.rawValue
        explorer.showPanel(item)
        RunLoop.main.run(until:Date().addingTimeInterval(2))
        let view=explorer.panelWindows[.rootPorts]!.contentView!
        view.layoutSubtreeIfNeeded()
        let b=view.bitmapImageRepForCachingDisplay(in:view.bounds)!
        view.cacheDisplay(in:view.bounds,to:b)
        try! b.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/rp/view.png"))
        explorer.panelWindows[.rootPorts]?.close()
    }
}
