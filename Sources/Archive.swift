import Foundation

struct Archive {
    typealias Dict = [String:Any]
    let objects: [Any]
    let root: Int
    let planes: [String]
    let name: String
    enum Failure: Error { case invalid }
    init(url:URL) throws {
        name = url.lastPathComponent
        guard let size = try url.resourceValues(forKeys:[.fileSizeKey]).fileSize, size <= 128*1024*1024 else { throw Failure.invalid }
        let raw = try PropertyListSerialization.propertyList(from:Data(contentsOf:url),format:nil)
        // Convert keyed archive references to CF$UID dictionaries without instantiating archived classes.
        let xml = try PropertyListSerialization.data(fromPropertyList:raw,format:.xml,options:0)
        guard let archive = try PropertyListSerialization.propertyList(from:Data(String(decoding:xml,as:UTF8.self).replacingOccurrences(of:"<key>CF$UID</key>",with:"<key>refID</key>").utf8),format:nil) as? Dict,
              archive["$archiver"] as? String == "NSKeyedArchiver",
              let pool = archive["$objects"] as? [Any],
              let top = archive["$top"] as? Dict else { throw Failure.invalid }
        objects = pool
        func get(_ ref:Any?) -> Dict? {
            guard let n = Self.uid(ref), pool.indices.contains(n) else { return nil }
            return pool[n] as? Dict
        }
        guard let store = get(top["root"]),
              let array = get(store["registryEntries"])?["NS.objects"] as? [Any],
              let id = array.compactMap({ get($0)?["isRegistryRoot"] as? Bool == true ? Self.uid($0) : nil }).first,
              let names = get(store["registryPlanes"])?["NS.objects"] as? [Any] else { throw Failure.invalid }
        root = id
        var list = [String]()
        for ref in names {
            if let i = Self.uid(ref), pool.indices.contains(i), let p = pool[i] as? String, !list.contains(p) { list.append(p) }
        }
        guard !list.isEmpty else { throw Failure.invalid }
        planes = list
    }
    static func uid(_ ref:Any?) -> Int? { (ref as? Dict)?["refID"] as? Int }
    func tree(_ plane:String) -> Entry? {
        func resolve(_ ref:Any?) -> Any? {
            guard let n = Self.uid(ref),n != 0,objects.indices.contains(n) else { return nil }
            return objects[n]
        }
        func lookup(_ ref:Any?) -> Any? {
            guard let map = resolve(ref) as? Dict, let keys = map["NS.keys"] as? [Any],
                  let values = map["NS.objects"] as? [Any],
                  let i = keys.firstIndex(where:{ resolve($0) as? String == plane }), values.indices.contains(i) else { return nil }
            return resolve(values[i])
        }
        var budget = 50000
        var stack = Set<Int>()
        func visit(_ n:Int,_ parent:String,_ prefix:String) -> Entry? {
            guard budget > 0,stack.count < 128,objects.indices.contains(n),let d = objects[n] as? Dict,stack.insert(n).inserted else { return nil }
            defer { stack.remove(n) }
            budget -= 1
            var name = lookup(d["namesInPlanes"]) as? String ?? resolve(d["name"]) as? String ?? "?"
            if let location = lookup(d["locationsInPlanes"]) as? String,!location.isEmpty { name += "@" + location }
            let chain = (resolve(d["inheritance"]) as? Dict)?["NS.objects"] as? [Any]
            let kind = resolve(chain?.first) as? String ?? "IORegistryEntry"
            let data = d["properties"] as? Data ?? resolve(d["properties"]) as? Data ?? Data("<plist version=\"1.0\"><dict/></plist>".utf8)
            var node = Entry(id:parent+"/s"+String(n),number:(d["entryTag"] as? NSNumber)?.uint64Value ?? UInt64(n),ref:.saved(data),name:name,kind:kind,path:prefix+"/"+name,depth:stack.count-1)
            let refs = (lookup(d["childrenInPlanes"]) as? Dict)?["NS.objects"] as? [Any] ?? []
            var seen = Set<Int>()
            for ref in refs {
                guard let i = Self.uid(ref),seen.insert(i).inserted,let child = visit(i,node.id,node.path) else { return nil }
                node.children.append(child)
            }
            return node
        }
        return visit(root,"","")
    }
}
