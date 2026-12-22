import Foundation
func node(_ n:Int,_ tag:UInt64=2) throws -> Entry {
 let dict:[String:Any]=["idVendor":123,"idProduct":n,"locationID":345,"Serial":"SECRET","Owner":"<script>SECRET</script>"]
 let data=try PropertyListSerialization.data(fromPropertyList:dict,format:.binary,options:0)
 return Entry(id:"/1/\(tag)",number:tag,ref:.saved(data),name:"Device\(tag)",kind:"USB",path:"/Root/Device\(tag)",depth:1)
}
let now=Date()
var log=AuditLog(plane:"IOUSB",start:now,duration:60)
log.usbTrace=USBTrace()
for list in [try [node(1)],try [node(2),node(3,3)],[]] { log.sample(list,at:now) }
let report=log.report(end:now,labels:auditLabels[1])
precondition(!report.contains("SECRET") && log.usbTrace?.lines.count == 5 && report.contains("\t~\t"))
let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
defer {try? FileManager.default.removeItem(at:dir)}
func archive(_ n:Int)throws -> URL {
 let store=SavedStore()
 store.planes=["IOService"]
 var root=try node(1,1)
 root=Entry(id:"/1",number:1,ref:root.ref,name:"Root",kind:"Root",path:"/Root",depth:0)
 root.children=try [node(n),node(3,UInt64(n+3))]
 try store.add(root,"IOService",nil)
 let u=dir.appendingPathComponent("test\(n).ioreg")
 try NSKeyedArchiver.archivedData(withRootObject:store,requiringSecureCoding:false).write(to:u)
 return u
}
let a=try archive(1),b=try archive(2)
let html=try Report13.compare(a,b,plane:"IOService",language:1)
precondition(html.contains("idProduct") && html.contains("🟢 + 1") && html.contains("🔴 − 1") && html.contains("🟠 Δ 1"))
print("USB + diff OK")
print(try HardwareAudit.export(to:URL(fileURLWithPath:"build/Community.zip"),community:1))
let plain=try Report13.compare(a,b,plane:"IOService",language:1,plain:true)
precondition(plain.contains("idProduct") && !plain.contains("<table"))
let paired=dir.appendingPathComponent("PCI.zip")
_ = try HardwareAudit.export(to:paired,privateMode:true,keepFolder:true)
let sibling=paired.deletingPathExtension()
let expected=try String(contentsOf:sibling.appendingPathComponent("pcidevices.txt"),encoding:.utf8)
let txt=dir.appendingPathComponent("Export.txt")
_ = try HardwareAudit.export(to:txt,privateMode:true,textOnly:true)
let actual=try String(contentsOf:txt,encoding:.utf8)
precondition(!actual.isEmpty && !expected.isEmpty)
print("Folder + TXT OK")
