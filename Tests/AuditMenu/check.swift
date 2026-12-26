UserDefaults.standard.setVolatileDomain(["auto":false,"language":1],forName:UserDefaults.argumentDomain)
let explorer = Explorer()
MainActor.assumeIsolated {
explorer.setup()
let option=explorer.hardwarePrompt(privateMode:false,protected:false).accessoryView as? NSButton
precondition(option?.state == .off)
precondition(explorer.hardwarePrompt(privateMode:false,protected:true).accessoryView==nil)
precondition(explorer.hardwarePrompt(privateMode:true,protected:false).accessoryView==nil)
let temp=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
let out=temp.appendingPathComponent("out")
try! FileManager.default.createDirectory(at:out,withIntermediateDirectories:true)
let source=temp.appendingPathComponent("config.plist")
let configSample=try! PropertyListSerialization.data(fromPropertyList:["ACPI":["Add":[]]],format:.xml,options:0)
try! configSample.write(to:source)
try! HardwareAudit.includeConfig(source,in:out)
precondition((try? Data(contentsOf:out.appendingPathComponent("config.plist")))==configSample)
try! FileManager.default.removeItem(at:temp)
var radeon=FBPort(id:"ATY,AMD,RadeonFramebuffer@1/AMDFramebufferVIB")
radeon.resolveType([("IOFramebuffer",nil),("ATY",FBPort.number(Data([0,8,0,0]))),("@1,connector-type",4)])
precondition(radeon.type=="HDMI" && radeon.typeSource=="ATY")
var edid=[UInt8](repeating:0,count:128)
edid.replaceSubrange(1...6,with:[255,255,255,255,255,255])
edid[18]=1
edid[19]=4
edid[20]=133
edid[127]=0 &- edid.reduce(UInt8(0),&+)
precondition(FBPort.inputType(Data(edid))=="DisplayPort")
edid[20]=128
precondition(FBPort.inputType(Data(edid))==nil)
print("PASS Radeon, EDID, config.plist")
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
    if language==1 {
        let expected=["Nivel superior","Primer elemento del nivel inferior","Siguiente del mismo nivel","Anterior del mismo nivel"]
        for i in 14...17 {precondition(menus.contains{$0.item(withTag:i)?.title == expected[i-14]})}
    }
    let visible = menus[4].items.filter { !$0.isHidden }
    precondition(visible.last?.isSeparatorItem == false)
    precondition(visible.contains { $0.tag == 52 })
    for tag in [38,52,53,55,56,1700,1701,1702,1703,1704,1705,1706,1707] {
        precondition(menus.filter{$0.item(withTag:tag) != nil}.count == 1)
    }
}
print("PASS: 6 languages")
explorer.index=1; explorer.rebuild()
let words=panelText[1]
let fake="02:00:00:00:00:01"
precondition(PanelData.address("02-00-00-00-00-01")==fake)
precondition(PanelData.address("00:00:00:00:00:00")==nil)
var demo=PanelRow(id:"test",name:"Demo",a:"en0",b:"",c:"",detail:[])
demo.specs=[PanelData.hiddenMAC]
demo.privateAddress=fake
precondition(!PanelData(headers:[],rows:[demo]).report.contains(fake))
for (a,b,code) in [("1.0.3","v1.0.3",1),("1.9","1.10.0",2),("2.0","1.8.9",4),("x","2.0",3),("1.0","2.0-beta",3)] {
    precondition(KextRelease.status(a,b)==code)
}
for value in ["AA:00:BB:01:CC:03","AA-00-BB-01-CC-03","AA00BB01CC03"] {precondition(!PanelData.masked(value).contains("AA"))}
let sample:PanelData.Map=["_name":"Bus","receptacle_1_tag":["current_speed_key":"40 Gb/s"],"_items":[["device_name_key":"Dock","firmware_version_key":"1.0"]]]
let tb=PanelData.thunderbolt([sample],words)
precondition(tb.rows.count==2 && tb.rows[0].b=="40 Gb/s" && tb.rows[1].name=="Dock")
precondition(PanelData.thunderbolt([["Thunderbolt":"no_hardware"]],words).rows.isEmpty)
print("PASS: versions, MAC and Thunderbolt")
let peripheral:PanelData.Map=["device_address":"02-00-00-00-00-01"]
precondition(PanelData.batteryText(peripheral,connected:true,levels:[fake:29])=="29%")
precondition(PanelData.batteryText(peripheral,connected:false,levels:[fake:29])=="—")
precondition(PanelData.batteryText(peripheral,connected:true,levels:["02:00:00:00:00:02":29])=="—")
precondition(PanelData.batteryText(["device_batteryLevelMain":"0%","device_address":fake],connected:true,levels:[fake:29])=="0%")
precondition(PanelData.batteryText(["device_batteryLevelMain":255,"device_address":fake],connected:true,levels:[fake:29])=="29%")
precondition(PanelData.linkSpeed(nil,"autoselect (2500baseT <full-duplex>)",active:true)=="2.5 Gbps")
precondition(PanelData.linkSpeed(1000000000,"autoselect",active:true)=="1 Gbps")
precondition(PanelData.linkSpeed(1000000000,"100baseTX",active:false)=="—")
print("PASS: battery matching and link speeds")
for kind in [PanelKind.network,.bluetooth,.rootPorts] {
    do {
        let data=try PanelData.load(kind,words)
        print(kind,data.rows.count)
        if kind == .network { for r in data.rows { precondition(r.linkFields.count == (r.symbol=="wifi" ? 9 : r.linkFields.first?.1=="Ethernet" ? 7 : 6)); print("Network fields",r.symbol,r.linkFields.count,r.linkFields.filter{$0.1 != "—"}.count) } }
        if kind == .rootPorts {
            for r in data.rows {print("Port",r.name,r.a,r.b,r.c);precondition(data.report.contains(r.name))}
        }
        if kind == .network {
            for r in data.rows {for f in r.linkFields where f.0=="Velocidad del enlace" {print("Ethernet speed",f.1);precondition(data.report.contains(f.0))}}
        }
        if kind == .network || kind == .bluetooth {
            precondition(data.rows.allSatisfy{$0.specs.contains(PanelData.hiddenMAC)})
            precondition(PanelData.masked(data.report)==data.report)
            let addresses=data.rows.compactMap{$0.privateAddress}
            precondition(!addresses.contains{data.report.uppercased().contains($0)})
            print("MAC protected",addresses.count)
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
