UserDefaults.standard.setVolatileDomain(["auto":false,"language":1,"showPath":true,"initialPlane":"IOService"],forName:UserDefaults.argumentDomain)
let explorer=Explorer()
MainActor.assumeIsolated {
    explorer.setup()
    explorer.showWindow()
    func settle() {
        let until=Date().addingTimeInterval(10)
        repeat { RunLoop.main.run(until:Date().addingTimeInterval(0.3)) } while explorer.model.busy && Date()<until
    }
    func controls(_ view:NSView)->[NSPopUpButton] {
        if let popup=view as? NSPopUpButton, popup.isTransparent { return [popup] }
        return view.subviews.flatMap { controls($0) }
    }
    settle()
    let content=explorer.window.contentView!
    let popups=controls(content)
    print("Controls",popups.map{$0.frame.width})
    guard let plane=popups.first(where:{$0.itemTitles.contains("IOService")}),
          let path=popups.first(where:{$0.itemTitles.contains("(IOService)")}),
          let other=plane.itemTitles.firstIndex(where:{$0 != "IOService"}),
          path.numberOfItems>1 else {print("Missing selectors");exit(1)}
    for popup in [plane,path] {
        let point=NSPoint(x:popup.bounds.maxX-8,y:popup.bounds.midY)
        guard content.hitTest(popup.convert(point,to:content.superview)) === popup else {print("Arrow miss");exit(1)}
    }
    path.selectItem(at:1)
    path.sendAction(path.action,to:path.target)
    settle()
    guard (explorer.model.selected?.depth ?? 0)>0 else {print("Path failed");exit(1)}
    let desired=plane.itemTitles[other]
    plane.selectItem(at:other)
    plane.sendAction(plane.action,to:plane.target)
    settle()
    guard explorer.model.plane==desired && !explorer.model.entries.isEmpty else {print("Plane failed");exit(1)}
    print("PASS selectors")
    exit(0)
}
