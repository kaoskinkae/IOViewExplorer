import Foundation
for plane in registryPlanes() {
    guard let root = readTree(plane) else { fatalError() }
    let entries = root.all
    print(plane,entries.count, entries.prefix(6).map { properties($0.ref)?.count ?? -1 })
    precondition(Set(entries.map(\.id)).count == entries.count)
}
precondition(Field("x", Data([65,0,66,0])).decoded == "A · B")
precondition(Field("x", Data([255,0,1])).decoded == nil)
precondition(Field("x", NSNumber(value:255)).value == "0xFF")
precondition(Field("x", NSNumber(value:true)).value == "true")
if CommandLine.arguments.count > 1 {
    let a = try Archive(url:URL(fileURLWithPath:CommandLine.arguments[1]))
    for p in a.planes {
        let rows = a.tree(p)!.all
        print(p,rows.first!.name,properties(rows.first!.ref)!.count,rows.count,rows.filter { properties($0.ref) == nil }.count)
    }
}
let connector = Field("connector-type", NSNumber(value:1024))
precondition(connector.displayValue(preferHex:false) == "0x400")
precondition(connector.summary == "1024")
precondition(connector.matching("1024") != nil && connector.matching("0x400") != nil)
precondition(Field("text", Data([65,66])).displayValue(preferHex:false) == "AB")
precondition(Field("text", Data([65,66])).displayValue(preferHex:true) == "41 42")
let nested = Field("test",["ports":[["port":42]]])
precondition(nested.find("test/ports/[0]/port")?.summary == "42")
precondition(nested.matching("42") != nil)
for p in registryPlanes() {
    func ids() -> Set<UInt64> {
        let task = Process(), pipe = Pipe()
        task.executableURL = URL(fileURLWithPath:"/usr/sbin/ioreg")
        task.arguments = ["-p",p,"-w","0"]
        task.standardOutput = pipe
        try! task.run()
        let text = String(decoding:pipe.fileHandleForReading.readDataToEndOfFile(),as:UTF8.self)
        task.waitUntilExit()
        precondition(task.terminationStatus == 0)
        return Set(text.components(separatedBy:", id 0x").dropFirst().compactMap { UInt64($0.prefix(while: { $0.isHexDigit }),radix:16) })
    }
    let before = ids()
    let nodes = readTree(p)!.all
    let after = ids()
    let missing = before.intersection(after).subtracting(Set(nodes.map(\.number)))
    print(p,"stable",before.intersection(after).count,"missing",missing.count,"branches",nodes.filter{ !$0.children.isEmpty }.count,"depth",nodes.map(\.depth).max()!)
    precondition(!before.isEmpty && missing.isEmpty)
}
var history = History()
var tree = readTree("IOUSB")!
let start = history.update(tree)
precondition(history.events.isEmpty)
if let lost = tree.children.first {
    tree.children.removeFirst()
    let after = history.update(tree)
    let red = after.all.first { $0.id == lost.id }!
    precondition(red.removed != nil && properties(red.ref) != nil)
    let count = history.events.filter { $0.keys.isEmpty }.count
    _ = history.update(tree)
    precondition(history.events.filter { $0.keys.isEmpty }.count == count)
    precondition(history.update(start).all.first { $0.id == lost.id }!.inserted)
    history.clear()
    precondition(history.events.isEmpty)
    print("history OK", count)
}
let date = Date()
var audit = AuditLog(plane:"IOUSB",start:date,duration:300)
audit.sample(start.all,at:date)
var simulation = History()
_ = simulation.update(start)
let gone = simulation.update(tree)
audit.sample(gone.all,at:date.addingTimeInterval(9))
audit.sample(gone.all,at:date.addingTimeInterval(11))
precondition(audit.rows.count == start.all.count-tree.all.count)
precondition(audit.rows.allSatisfy { $0.contains("\t9\t") })
print("audit OK",audit.rows.count)
func roundTrip() throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString+".ioreg")
    defer { try? FileManager.default.removeItem(at:url) }
    try SavedStore.capture().write(to:url)
    let file = try Archive(url:url)
    for plane in file.planes {
        guard let rows = file.tree(plane)?.all, let root = rows.first, let fields = properties(root.ref),!fields.isEmpty else { throw Archive.Failure.invalid }
        print("saved",plane,rows.count,fields.count)
    }
}
do { try roundTrip() } catch { print(error); exit(1) }
func sampleNode(_ props:[String:Any]) -> Entry {
    let bytes = try! PropertyListSerialization.data(fromPropertyList:props,format:.binary,options:0)
    return Entry(id:"/1",number:1,ref:.saved(bytes),name:"Test",kind:"Test",path:"/Test",depth:0)
}
var testHistory = History()
var initial = sampleNode([:])
let normal = testHistory.update(initial)
precondition(normal.removed == nil && normal.changed.isEmpty && !normal.inserted)
var device = sampleNode(["ports":[1,2],"flag":true,"gone":"x"])
initial.children = [device]
let green = testHistory.update(initial).children[0]
precondition(green.inserted && green.pruned().inserted)
device = sampleNode(["ports":[1,3],"flag":1,"new":"y"])
initial.children = [device]
let orange = testHistory.update(initial).children[0]
precondition(!orange.inserted && orange.changed == ["ports","ports/[1]","flag","gone","new"])
precondition(testHistory.update(initial).children[0].changed.isEmpty)
initial.children = []
let red = testHistory.update(initial).children[0]
precondition(red.removed != nil && red.changed.isEmpty && properties(red.ref)?.count == 3)
precondition(testHistory.events.count == 3)
print("four states OK")
