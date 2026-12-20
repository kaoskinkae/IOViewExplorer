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
