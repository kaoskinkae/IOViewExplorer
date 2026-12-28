import Foundation
import IOKit

final class Handle {
    let value: io_registry_entry_t
    init(_ h: io_registry_entry_t) { value = h; IOObjectRetain(h) }
    deinit { IOObjectRelease(value) }
}
enum Source { case live(Handle), saved(Data) }
struct Entry: Identifiable {
    let id: String
    let number: UInt64
    var ref: Source
    let name, kind, path: String
    let depth: Int
    var children = [Entry]()
    var removed: Date?
    var inserted = false
    var changed = Set<String>()
    var all: [Entry] { [self] + children.flatMap(\.all) }
    var deviceSymbol: String? {
        let n = name.lowercased().components(separatedBy:"@")[0]
        let s = n + " " + kind.lowercased()
        if s.contains("bluetooth") || n == "bth" { return "bluetooth" }
        if s.contains("nvme") || s.contains("nvmexpress") || n == "ans2" { return "internaldrive" }
        if s.contains("audio") || s.contains("hda") || n == "azal" || n == "hdef" { return "speaker.wave.2" }
        if s.contains("ethernet") || n.hasPrefix("igbe") || ["lan0","gige","glan"].contains(n) { return "network" }
        if s.contains("gpu") || s.contains("agx") || s.contains("framebuffer") || n.hasPrefix("gfx") || n.hasPrefix("display") || n.hasPrefix("radeon") { return "display" }
        if s.contains("cpu") || s.contains("processor") { return "cpu" }
        if s.contains("usb") || s.contains("xhci") || n.hasPrefix("xhc") || n.hasPrefix("ehc") { return "cable.connector" }
        return nil
    }
    var state: RegistryState? {
        if removed != nil { return .removed }
        if inserted { return .added }
        return changed.isEmpty ? nil : .modified
    }
}

enum RegistryState: Int, CaseIterable { case added, removed, modified }
struct RegistryCounts {
    private var values = [Int](repeating:0,count:RegistryState.allCases.count)
    init(_ entries:[Entry]) {
        for entry in entries {
            if let state = entry.state { values[state.rawValue] += 1 }
        }
    }
    subscript(_ state:RegistryState) -> Int { values[state.rawValue] }
}

func registryPlanes() -> [String] {
    let preferred = ["IOService","IODeviceTree","IOUSB","IOPower","IOACPIPlane"]
    let root = IORegistryGetRootEntry(kIOMainPortDefault)
    guard root != 0 else { return preferred }
    defer { IOObjectRelease(root) }
    guard let values = IORegistryEntryCreateCFProperty(root,"IORegistryPlanes" as CFString,kCFAllocatorDefault,0)?.takeRetainedValue() as? [String:Any], !values.isEmpty else { return preferred }
    return preferred.filter { values[$0] != nil } + values.keys.filter { !preferred.contains($0) }.sorted()
}

func readTree(_ plane: String) -> Entry? {
    let root = IORegistryGetRootEntry(kIOMainPortDefault)
    guard root != 0 else { return nil }
    defer { IOObjectRelease(root) }
    func walk(_ handle: io_registry_entry_t, _ parent: String, _ path: String, _ depth: Int) -> Entry? {
        var number: UInt64 = 0
        guard depth < 128, IORegistryEntryGetRegistryEntryID(handle,&number) == KERN_SUCCESS else { return nil }
        var buf = [CChar](repeating:0,count:128)
        if IORegistryEntryGetNameInPlane(handle,plane,&buf) != KERN_SUCCESS {
            IORegistryEntryGetName(handle,&buf)
        }
        var name = String(cString:buf)
        if IORegistryEntryGetLocationInPlane(handle,plane,&buf) == KERN_SUCCESS { name += "@" + String(cString:buf) }
        let kind = IOObjectGetClass(handle,&buf) == KERN_SUCCESS ? String(cString:buf) : "?"
        var node = Entry(id:parent + "/" + String(number),number:number,ref:.live(Handle(handle)),name:name,kind:kind,path:path + "/" + name,depth:depth)
        var iterator: io_iterator_t = 0
        if IORegistryEntryGetChildIterator(handle,plane,&iterator) == KERN_SUCCESS {
            defer { IOObjectRelease(iterator) }
            while true {
                let child = IOIteratorNext(iterator)
                if child == 0 { break }
                defer { IOObjectRelease(child) }
                if let sub = walk(child,node.id,node.path,depth+1) { node.children.append(sub) }
            }
        }
        return node
    }
    return walk(root,"","",0)
}

struct Field: Identifiable, Equatable {
    let id, type, value: String
    let name: String
    var children: [Field]?
    var decoded: String?
    func find(_ key:String) -> Field? {
        if id == key { return self }
        for item in children ?? [] {
            if let match = item.find(key) { return match }
        }
        return nil
    }
    func matching(_ term:String) -> Field? {
        if term.isEmpty || name.localizedCaseInsensitiveContains(term) { return self }
        if let children {
            let hits = children.compactMap { $0.matching(term) }
            guard !hits.isEmpty else { return nil }
            var copy = self
            copy.children = hits
            return copy
        }
        return summary.localizedCaseInsensitiveContains(term) || value.localizedCaseInsensitiveContains(term) ? self : nil
    }
    func usesHex(preferHex: Bool) -> Bool { preferHex || type == "Number" }
    func displayValue(preferHex: Bool) -> String {
        usesHex(preferHex: preferHex) ? value : summary
    }
    var summary: String { decoded ?? value }
    init(_ key: String, _ raw: Any, prefix:String = "") {
        name = key
        id = prefix + key.replacingOccurrences(of:"~",with:"~0").replacingOccurrences(of:"/",with:"~1")
        let path = id + "/"
        switch raw {
        case let data as Data:
            type = "Data [\(data.count)]"
            if let text = String(data:data,encoding:.utf8)?.trimmingCharacters(in:CharacterSet(charactersIn:"\0")),
               !text.isEmpty, text.unicodeScalars.allSatisfy({ !CharacterSet.controlCharacters.contains($0) || "\0\n\t\r".unicodeScalars.contains($0) }) {
                decoded = text.replacingOccurrences(of:"\0",with:" · ")
            }
            value = data.map { String(format:"%02X",$0) }.joined(separator:" ")
        case let n as NSNumber:
            type = CFGetTypeID(n) == CFBooleanGetTypeID() ? "Boolean" : "Number"
            if type == "Boolean" { value = String(n.boolValue) }
            else if ["f","d"].contains(String(cString:n.objCType)) { value = n.stringValue }
            else {
                decoded = n.stringValue
                value = "0x" + String(n.uint64Value,radix:16,uppercase:true)
            }
        case let s as String: type = "String"; value = s
        case let map as [String:Any]:
            type = "Dictionary [\(map.count)]"
            let list = map.map { Field($0.key,$0.value,prefix:path) }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            children = list.isEmpty ? nil : list
            value = String(describing:raw)
        case let array as [Any]:
            type = "Array [\(array.count)]"
            children = array.isEmpty ? nil : array.enumerated().map { Field("[\($0.offset)]",$0.element,prefix:path) }
            value = String(describing:raw)
        default:
            type = "—"
            value = String(describing:raw)
        }
    }
}

func properties(_ source: Source) -> [Field]? {
    if case .saved(let data) = source {
        guard let values = try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:Any] else { return nil }
        return values.map { Field($0.key,$0.value) }.sorted { $0.id.localizedStandardCompare($1.id) == .orderedAscending }
    }
    guard case .live(let ref) = source else { return nil }
    let handle = ref.value
    var dict: Unmanaged<CFMutableDictionary>?
    guard IORegistryEntryCreateCFProperties(handle,&dict,kCFAllocatorDefault,0) == KERN_SUCCESS,
          let values = dict?.takeRetainedValue() as? [String:Any] else { return nil }
    return values.map { Field($0.key,$0.value) }.sorted { $0.id.localizedStandardCompare($1.id) == .orderedAscending }
}

extension Entry {
    var classDetails: (chain:String, bundle:String) {
        // A saved registry may come from a different kernel.
        guard case .live = ref else { return (kind, "—") }
        var names = [kind]
        while names.count < 32, let current = names.last,
              let value = IOObjectCopySuperclassForClass(current as CFString) {
            let parent = value.takeRetainedValue() as String
            guard !names.contains(parent) else { break }
            names.append(parent)
        }
        let identifier = IOObjectCopyBundleIdentifierForClass(kind as CFString).map { $0.takeRetainedValue() as String }
        return (names.joined(separator:" : "), identifier ?? "—")
    }
}
