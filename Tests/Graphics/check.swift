UserDefaults.standard.setVolatileDomain(["language":1],forName:UserDefaults.argumentDomain)
let explorer=Explorer()
MainActor.assumeIsolated {
    let w=graphicsWords[1]
    var gpu=GraphicsDevice(name:"Test",kind:"iGPU")
    precondition(gpu.role(otherOutput:true)==4)
    gpu.active=true
    precondition(gpu.role(otherOutput:false)==4 && gpu.role(otherOutput:true)==3)
    gpu.screens=[FBPort(id:"Test")]
    precondition(gpu.role(otherOutput:true)==2)
    precondition(gpu.role(otherOutput:false)==29)
    var monitor=FBPort(id:"Test")
    monitor.resolveType([("IOFramebuffer",1024)])
    precondition(GraphicsAudit.connection(monitor,w)=="DisplayPort · 0x400")
    gpu.main=true
    precondition(gpu.role(otherOutput:false)==1)
    var audit=GraphicsAudit.scan(w)
    audit.associateScreens()
    precondition(audit.video.count==5)
    for words in graphicsWords {
        precondition(words.count==30 && audit.report(words).contains(words[10]))
    }
    print(audit.report(w))
}
if CommandLine.arguments.contains("--window") {
    MainActor.assumeIsolated {
        explorer.showGraphics(NSMenuItem())
        RunLoop.main.run(until:Date().addingTimeInterval(3))
        let view=explorer.graphicsWindow!.contentView!
        view.layoutSubtreeIfNeeded()
        let b=view.bitmapImageRepForCachingDisplay(in:view.bounds)!
        view.cacheDisplay(in:view.bounds,to:b)
        try! b.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/graphics/view.png"))
        explorer.graphicsWindow?.close()
    }
}
