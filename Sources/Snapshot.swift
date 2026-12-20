import Foundation
import IOKit

@objc(IOViewSavedEntry) final class SavedEntry:NSObject,NSCoding {
    let entry:Entry
    let data:Data
    let tag:Int
    var names = [String:String]()
    var locations = [String:String]()
    var children = [String:[SavedEntry]]()
    var parents = [String:[SavedEntry]]()
    init(_ node:Entry,_ number:Int) throws {
        entry = node
        tag = number
        guard let raw = propertyData(node.ref) else { throw Archive.Failure.invalid }
        let dict = try PropertyListSerialization.propertyList(from:raw,format:nil)
        data = try PropertyListSerialization.data(fromPropertyList:dict,format:.xml,options:0)
    }
    required init?(coder:NSCoder) { return nil }
    func encode(with c:NSCoder) {
        c.encode(tag,forKey:"entryTag")
        c.encode(entry.depth == 0,forKey:"isRegistryRoot")
        c.encode(names["IOService"] ?? names.values.first,forKey:"name")
        c.encode(locations["IOService"],forKey:"location")
        c.encode(names,forKey:"namesInPlanes")
        c.encode(locations,forKey:"locationsInPlanes")
        c.encode(children,forKey:"childrenInPlanes")
        c.encode(parents,forKey:"parentsInPlanes")
        c.encode([entry.kind],forKey:"inheritance")
        c.encode(Date(),forKey:"dateDiscovered")
        data.withUnsafeBytes { bytes in
            c.encodeBytes(bytes.bindMemory(to:UInt8.self).baseAddress,length:data.count,forKey:"properties")
        }
        if case .live(let h) = entry.ref {
            c.encode(IOObjectConformsTo(h.value,"IOService") != 0,forKey:"conformsToIOService")
            var busy:UInt32 = 0
            c.encode(entry.removed == nil,forKey:"isActive")
            if IOServiceGetBusyState(h.value,&busy) == KERN_SUCCESS {
                c.encode(Int(busy),forKey:"busyCount")
            }
        }
    }
}

@objc(IOViewSavedStore) final class SavedStore:NSObject,NSCoding {
    var nodes = [UInt64:SavedEntry]()
    var planes = [String]()
    override init() { super.init() }
    required init?(coder:NSCoder) { return nil }
    func encode(with c:NSCoder) {
        c.encode(1,forKey:"dataStoreVersion")
        c.encode(true,forKey:"isUpToDate")
        c.encode("IOViewExplorer",forKey:"hostName")
        #if arch(x86_64)
        c.encode("i386",forKey:"archName")
        #else
        c.encode("arm64",forKey:"archName")
        #endif
        c.encode(NSNumber(value:1),forKey:"byteOrder")
        c.encode(Date(),forKey:"lastUpdateDate")
        c.encode(planes,forKey:"registryPlanes")
        c.encode(nodes.values.sorted { $0.tag < $1.tag },forKey:"registryEntries")
    }
    func add(_ row:Entry,_ plane:String,_ parent:SavedEntry?) throws {
        if nodes[row.number] == nil { nodes[row.number] = try SavedEntry(row,nodes.count+1) }
        guard let node = nodes[row.number] else { throw Archive.Failure.invalid }
        if let parent {
            parent.children[plane,default:[]].append(node)
            node.parents[plane,default:[]].append(parent)
        }
        if node.names[plane] != nil { return }
        let parts = row.name.split(separator:"@",maxSplits:1,omittingEmptySubsequences:false)
        node.names[plane] = String(parts[0])
        if parts.count == 2 { node.locations[plane] = String(parts[1]) }
        for child in row.children { try add(child,plane,node) }
    }
    static func capture() throws -> Data {
        let store = SavedStore()
        defer { for n in store.nodes.values { n.parents = [:]; n.children = [:] } }
        store.planes = registryPlanes()
        for plane in store.planes {
            guard let root = readTree(plane) else { throw Archive.Failure.invalid }
            try store.add(root,plane,nil)
        }
        let encoder = NSKeyedArchiver(requiringSecureCoding:false)
        encoder.setClassName("RexDataStore",for:SavedStore.self)
        encoder.setClassName("RexRegistryEntry",for:SavedEntry.self)
        encoder.encode(store,forKey:NSKeyedArchiveRootObjectKey)
        encoder.finishEncoding()
        return encoder.encodedData
    }
}
