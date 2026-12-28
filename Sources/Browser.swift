import Combine
import SwiftUI

let planes = registryPlanes()
let words = [
["About","Search devices or classes","Property","Type","Value","Filter properties","Original reference","Independent development","Copy","No results"],
["Acerca de","Buscar dispositivos o clases","Propiedad","Tipo","Valor","Filtrar propiedades","Programa original de referencia","Desarrollo independiente","Copiar","Sin resultados"],
["À propos de","Rechercher un appareil ou une classe","Propriété","Type","Valeur","Filtrer les propriétés","Logiciel de référence","Développement indépendant","Copier","Aucun résultat"],
["Informazioni su","Cerca dispositivi o classi","Proprietà","Tipo","Valore","Filtra proprietà","Programma di riferimento","Sviluppo indipendente","Copia","Nessun risultato"],
["Über","Geräte oder Klassen suchen","Eigenschaft","Typ","Wert","Eigenschaften filtern","Originalprogramm","Unabhängige Entwicklung","Kopieren","Keine Ergebnisse"],
["Sobre","Pesquisar dispositivos ou classes","Propriedade","Tipo","Valor","Filtrar propriedades","Programa de referência","Desenvolvimento independente","Copiar","Sem resultados"]]
// Group changes from a single registry sample before invalidating AppKit layout.
// The model's individual publishers remain synchronous for selection and audit logic.
final class DisplayRefresh: ObservableObject {
    let objectWillChange = ObservableObjectPublisher()
    private var subscription: AnyCancellable?
    private var pending = false
    init(_ model: Model) {
        subscription = model.objectWillChange.sink { [weak self] _ in
            guard let self, !self.pending else { return }
            self.pending = true
            DispatchQueue.main.async { [weak self] in
                self?.pending = false
                self?.objectWillChange.send()
            }
        }
    }
}

@propertyWrapper
struct DisplayModel: DynamicProperty {
    let wrappedValue: Model
    @ObservedObject private var refresh: DisplayRefresh
    init(wrappedValue: Model) {
        self.wrappedValue = wrappedValue
        self.refresh = wrappedValue.displayRefresh
    }
    var projectedValue: Bindings { Bindings(model:wrappedValue) }
    @dynamicMemberLookup struct Bindings {
        let model: Model
        subscript<T>(dynamicMember key: ReferenceWritableKeyPath<Model,T>) -> Binding<T> {
            Binding(get:{ model[keyPath:key] },set:{ model[keyPath:key] = $0 })
        }
    }
}

final class Model: ObservableObject {
    lazy var displayRefresh = DisplayRefresh(self)
    @Published var tab = 1
    @Published var sidebarEnabled = UserDefaults.standard.bool(forKey:"sidebarEnabled") {
        didSet {
            UserDefaults.standard.set(sidebarEnabled,forKey:"sidebarEnabled")
            explorer.rebuild()
        }
    }
    @Published var language = 0
    @Published var columns = UserDefaults.standard.object(forKey:"columns") as? Bool ?? false { didSet { UserDefaults.standard.set(columns,forKey:"columns") } }
    @Published var showPath = UserDefaults.standard.object(forKey:"showPath") as? Bool ?? true { didSet { UserDefaults.standard.set(showPath,forKey:"showPath") } }
    @Published var counts = UserDefaults.standard.object(forKey:"counts") as? Bool ?? true { didSet { UserDefaults.standard.set(counts,forKey:"counts") } }
    @Published var sensitive = UserDefaults.standard.object(forKey:"sensitive") as? Bool ?? false { didSet { UserDefaults.standard.set(sensitive,forKey:"sensitive") } }
    @Published var classes = UserDefaults.standard.object(forKey:"classes") as? Bool ?? true { didSet { UserDefaults.standard.set(classes,forKey:"classes") } }
    @Published var paths = UserDefaults.standard.object(forKey:"paths") as? Bool ?? false { didSet { UserDefaults.standard.set(paths,forKey:"paths") } }
    @Published var auto = UserDefaults.standard.object(forKey:"auto") as? Bool ?? true { didSet { UserDefaults.standard.set(auto,forKey:"auto"); explorer.configureTimer() } }
    @Published var seconds = UserDefaults.standard.object(forKey:"seconds") as? Int ?? 5 { didSet { UserDefaults.standard.set(seconds,forKey:"seconds"); explorer.configureTimer() } }
    @Published var hex = UserDefaults.standard.object(forKey:"hex") as? Bool ?? false { didSet { UserDefaults.standard.set(hex,forKey:"hex") } }
    @Published var stripes = UserDefaults.standard.object(forKey:"stripes") as? Bool ?? true { didSet { UserDefaults.standard.set(stripes,forKey:"stripes") } }
    @Published var size = UserDefaults.standard.object(forKey:"size") as? Int ?? 13 { didSet { UserDefaults.standard.set(size,forKey:"size") } }
    @Published var archive: Archive?
    var available:[String] { archive?.planes ?? planes }
    @Published var plane = UserDefaults.standard.string(forKey:"initialPlane") ?? planes[0]
    func matches(_ text:String,_ term:String) -> Bool {
        sensitive ? text.contains(term) : text.localizedCaseInsensitiveContains(term)
    }
    @Published var deviceIcons = UserDefaults.standard.bool(forKey:"deviceIcons") {
        didSet { UserDefaults.standard.set(deviceIcons,forKey:"deviceIcons") }
    }
    private(set) var totals = RegistryCounts([])
    @Published var entries = [Entry]() { didSet { totals = RegistryCounts(entries) } }
    @Published var expanded = Set<String>()
    @Published var expandOnOpen = UserDefaults.standard.object(forKey:"expandOnOpen") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(expandOnOpen,forKey:"expandOnOpen")
            resetExpansion()
        }
    }
    func resetExpansion() {
        expanded = Set(entries.filter { !$0.children.isEmpty && (expandOnOpen || $0.depth < 2) }.map(\.id))
    }
    @Published var selected: Entry?
    @Published var fields = [Field]()
    @Published var busy = false
    @Published var error = false
    @Published var query = ""
    @Published var filter = ""
    @Published var searchFocus = 0
    var pendingPath: String?
    func navigate(_ value:String) {
        guard !busy else { NSSound.beep(); return }
        for p in available where value.hasPrefix(p+":") {
            if plane != p {
                pendingPath = String(value.dropFirst(p.count+1))
                plane = p
                return
            }
        }
        guard let node = entries.first(where:{ $0.path == value || plane+":"+$0.path == value }) else { NSSound.beep(); return }
        reveal(node)
        select(node)
    }
    var w: [String] { words[language] }
    @Published var back = [String]()
    @Published var forward = [String]()
    func go(_ previous: Bool) {
        guard let id = previous ? back.popLast() : forward.popLast(),
              let target = entries.first(where:{ $0.id == id }) else { return }
        if let current = selected {
            if previous { forward.append(current.id) } else { back.append(current.id) }
        }
        reveal(target)
        select(target,record:false)
    }
    func reveal(_ node: Entry) {
        query = ""
        var path = ""
        for part in node.id.split(separator:"/").dropLast() {
            path += "/" + part
            expanded.insert(path)
        }
    }
    @Published var audit:AuditLog?
    @Published var remaining = 0
    var auditTimer:Timer?
    var auditURL:URL?
    var histories = [String:History]()
    @Published var showRemoved = true
    func displayHistory(clear:Bool = false) {
        guard !busy, archive == nil else { return }
        if clear { histories[plane]?.clear() }
        guard let root = histories[plane]?.previous else { return }
        let visibleRoot = ordered(showRemoved ? root : root.pruned())
        entries = visibleRoot.all
        indexTree(visibleRoot)
        select(entries.first { $0.id == selected?.id } ?? visibleRoot,record:false)
    }
    private var request = UUID()
    func load() {
        guard !busy else { return }
        busy = true
        let snapshot = archive
        let p = plane
        let last = histories[p] ?? History()
        let show = showRemoved
        DispatchQueue.global(qos:.userInitiated).async {
            var next = last
            var tree = snapshot == nil ? readTree(p) : snapshot?.tree(p)
            if snapshot == nil, let live = tree {
                let merged = next.update(live)
                tree = show ? merged : merged.pruned()
            }
            let rows = tree?.all ?? []
            let completed = next
            DispatchQueue.main.async {
                guard self.plane == p else { self.busy = false; self.load(); return }
                if snapshot == nil && !rows.isEmpty { self.histories[p] = completed }
                self.auditSample(completed.previous.flatMap { rows.isEmpty ? nil : $0 })
                if rows.isEmpty { self.busy = false; self.error = true; return }
                let firstLoad = self.entries.isEmpty || self.selected == nil
                let rows = self.ordered(rows[0]).all
                self.entries = rows
                let valid = Set(rows.map(\.id))
                self.back.removeAll { !valid.contains($0) }
                self.forward.removeAll { !valid.contains($0) }
                if !self.expanded.isSubset(of:valid) { self.expanded.formIntersection(valid) }
                self.busy = false
                if self.error { self.error = false }
                if let root = rows.first {
                    self.indexTree(root)
                    if firstLoad { self.resetExpansion() }
                    else if self.expandOnOpen && rows.contains(where:{ $0.inserted }) { self.expanded.formUnion(rows.filter { $0.inserted }.map(\.id)) }
                    self.select(rows.first { $0.id == self.selected?.id } ?? root,record:false)
                    if let path = self.pendingPath { self.pendingPath = nil; self.navigate(path) }
                } else { self.selected = nil; self.fields = [] }
            }
        }
    }
    func select(_ node:Entry, record:Bool = true) {
        if record, let old = selected, old.id != node.id {
            back.append(old.id)
            forward.removeAll()
        }
        let token = UUID()
        request = token
        // Keep the previous values visible while refreshing the same registry object.
        let sameEntry = selected?.id == node.id && selected?.number == node.number
        selected = node
        if !sameEntry { fields = [] }
        if record { filter = "" }
        if error { error = false }
        DispatchQueue.global(qos:.userInitiated).async {
            let result = properties(node.ref)
            DispatchQueue.main.async {
                guard token == self.request, self.selected?.id == node.id else { return }
                if let result, result != self.fields { self.fields = result }
                self.error = result == nil
            }
        }
    }
    @Published var orderMode = UserDefaults.standard.integer(forKey:"registryOrder13")
    var ranks = [UInt64:Int]()
    @Published private(set) var guideRevision: UInt64 = 0

    func restoreTreeGuides() {
        guard let root = entries.first else { return }
        indexTree(root)
        guideRevision &+= 1
    }

    var treeLines: [String:[Bool]] = [:]
    func indexTree(_ root:Entry) {
        treeLines.removeAll(keepingCapacity:true)
        func visit(_ row:Entry,_ guides:[Bool]) {
            treeLines[row.id] = guides
            for (i,child) in row.children.enumerated() {
                visit(child,guides+[i+1 < row.children.count])
            }
        }
        visit(root,[])
    }
    var results:[Entry] {
        let hits = entries.filter { query.isEmpty || matches($0.name,query) || (classes && matches($0.kind,query)) || (paths && matches($0.path,query)) }
        return flatOrder ? hits.sorted { $0.number < $1.number } : hits
    }
    struct SearchTree {
        var rows = [Entry]()
        var hits = Set<String>()
        var lines = [String:[Bool]]()
        var branches = Set<String>()
    }
    var searchTree:SearchTree {
        var tree = SearchTree()
        let found = results
        tree.hits = Set(found.map(\.id))
        if flatOrder { tree.rows = found; return tree }
        // Keep original entries for selection and inspection. Only filter the display.
        var included = tree.hits
        for row in entries.reversed() where row.children.contains(where:{ included.contains($0.id) }) {
            included.insert(row.id)
            tree.branches.insert(row.id)
        }
        func append(_ row:Entry,_ guides:[Bool]) {
            tree.rows.append(row)
            tree.lines[row.id] = guides
            let children = row.children.filter { included.contains($0.id) }
            for (i,child) in children.enumerated() {
                append(child,guides+[i+1 < children.count])
            }
        }
        for row in entries where row.depth == 0 && included.contains(row.id) { append(row,[]) }
        return tree
    }
    var visible: [Entry] {
        if !query.isEmpty { return searchTree.rows }
        if flatOrder { return results }
        var limit = 0
        return entries.filter { row in
            guard row.depth <= limit else { return false }
            limit = row.depth + (expanded.contains(row.id) ? 1 : 0)
            return true
        }
    }
}
struct Browser: View {
    @DisplayModel var m: Model
    @FocusState private var searching: Bool
    @State private var key: String?
    @State private var openFields = Set<String>()
    var propertyRows: [Field] {
        var result = [Field]()
        func append(_ list:[Field]) {
            for field in list {
                result.append(field)
                if let children = field.children, openFields.contains(field.id) || !m.filter.isEmpty {
                    append(children)
                }
            }
        }
        append(filtered)
        return result
    }
    var filtered: [Field] {
        m.fields.compactMap { $0.matching(m.filter) }
    }
    var body: some View {
        VStack(spacing:0) {
            HStack(spacing:5) {
                compactSelector(m.plane).frame(width:155)
                    .overlay {
                        RegistryPopup(names:m.available,selected:m.available.firstIndex(of:m.plane)) { i in
                            guard !m.busy, m.audit == nil, m.available.indices.contains(i) else {return}
                            m.plane=m.available[i]
                        }
                    }
                    .disabled(m.busy || m.audit != nil)
                 .onChange(of:m.plane) { m.back = []; m.forward = []; m.query = ""; m.expanded = []; m.selected = nil; m.load() }
                Picker(preferenceText[m.language][21],selection:$m.columns) {
                    Label(preferenceText[m.language][22],systemImage:"list.bullet").tag(false)
                    Label(preferenceText[m.language][23],systemImage:"rectangle.split.3x1").tag(true)
                }.labelsHidden().labelStyle(.iconOnly).pickerStyle(.segmented).frame(width:50)
                    .disabled(m.numbered || !m.query.isEmpty)
                if let name = m.archive?.name {
                    Text(name).lineLimit(1).truncationMode(.middle).help(name)
                }
                Spacer(minLength:4)
                searchBox.frame(width:220).help(m.w[1]).onSubmit { moveResult(1) }
                Stepper(preferenceText[m.language][2],onIncrement:{ moveResult(-1) },onDecrement:{ moveResult(1) })
                    .labelsHidden().disabled(m.query.isEmpty || m.busy)
                if m.busy && m.entries.isEmpty { ProgressView().controlSize(.mini) }
                if m.error { Image(systemName:"exclamationmark.triangle.fill").foregroundStyle(.orange).help(labels[m.language][5]) }
                Button { m.sidebarEnabled.toggle() } label: { Image(systemName:"sidebar.right") }.buttonStyle(.plain).frame(width:19,height:18).background(Color(nsColor:.textBackgroundColor),in:RoundedRectangle(cornerRadius:5)).help(sidebarTitles[m.language])
                VersionCheckButton(language:m.language)
                Text(verbatim:"v"+appVersion)
                    .font(.system(size:11,weight:.medium)).monospacedDigit()
                    .foregroundStyle(Color.primary.opacity(0.75)).fixedSize()
                    .padding(.leading,3).help("IOViewExplorer "+appVersion)
            }.controlSize(.small).font(.system(size:11)).padding(.horizontal,11).padding(.top,9).padding(.bottom,5)
            .background(Color(nsColor:.windowBackgroundColor).overlay(Color.primary.opacity(0.075)))
            if !m.sidebarEnabled, let node = m.selected { heading(node); Divider() }
            if m.numbered {
                Text(registrationTerms[m.language][3]).font(.caption).foregroundStyle(.secondary).padding(4)
            }
            HSplitView {
                sidebar.frame(minWidth:280,idealWidth:m.sidebarEnabled ? 330 : 450,maxWidth:m.sidebarEnabled ? 395 : .infinity)
                detail.frame(minWidth:420).layoutPriority(m.sidebarEnabled ? 1 : 0)
            }
            Divider()
            footer
        }.frame(minWidth:740,minHeight:460).tint(.teal)
    }
    private func moveResult(_ direction:Int) {
        guard !m.query.isEmpty else { return }
        let matches = m.results
        guard !matches.isEmpty else { return }
        let index = matches.firstIndex { $0.id == m.selected?.id } ?? (direction > 0 ? -1 : 0)
        m.select(matches[(index + direction + matches.count) % matches.count])
    }
    var searchBox: some View { TextField(preferenceText[m.language][2],text:$m.query).padding(.leading,19).padding(.trailing,18).overlay(alignment:.trailing) {
        if !m.query.isEmpty {
            Button { m.query = "" } label: { Image(systemName:"xmark.circle.fill").foregroundStyle(.secondary) }
                .buttonStyle(.plain).padding(.trailing,4).accessibilityLabel(Text(NSLocalizedString("Clear",comment:"")))
        }
    }.overlay(alignment:.leading) { Image(systemName:"magnifyingglass").foregroundStyle(.secondary).padding(.leading,4) }.focused($searching).onChange(of:m.searchFocus) { searching = true }.textFieldStyle(.plain).frame(height:17).background(Color(nsColor:.textBackgroundColor),in:RoundedRectangle(cornerRadius:4)).overlay(RoundedRectangle(cornerRadius:4).stroke(Color.secondary.opacity(0.35)).allowsHitTesting(false)) }
    var sidebar: some View {
        VStack(spacing:0) {
            if m.columns && !m.numbered && m.query.isEmpty {
                Columns(m:m)
            } else {
            let search = m.query.isEmpty ? nil : m.searchTree
            let rows = search?.rows ?? m.visible
            ScrollViewReader { reader in
            TreeRows(m:m,rows:rows,search:search)
            .onChange(of:m.selected?.id) { if let id = m.selected?.id { DispatchQueue.main.async { reader.scrollTo(id) } } }
            .onChange(of:m.query) {
                if !m.query.isEmpty, let first = m.results.first {
                    reader.scrollTo(first.id,anchor:.center)
                } else if m.query.isEmpty, let node = m.selected {
                    m.reveal(node)
                    DispatchQueue.main.async { reader.scrollTo(node.id) }
                }
            }
            }
            }
        }
    }
    private var footer: some View {
        let labels = m.entries.count == 1 ? singularLabels[m.language] : registryLabels[m.language]
        return HStack(spacing:8) {
            if !(m.columns && !m.numbered && m.query.isEmpty) {
                Button {
                    m.query = ""
                    m.expanded = Set(m.entries.filter { !$0.children.isEmpty }.map(\.id))
                } label: { Image(systemName:"arrow.up.left.and.arrow.down.right") }.help(treeCommands[m.language][0])
                Button { m.query = ""; m.expanded = [] } label: {
                    Image(systemName:"arrow.down.right.and.arrow.up.left")
                }.help(treeCommands[m.language][1])
            }
            Text(m.plane).fontWeight(.medium)
            if !m.query.isEmpty {
                let matches = m.results.count
                Text(matches == 0 ? m.w[9] : String(matches)+" /")
            }
            Text(String(m.entries.count)+" "+labels[0])
            Spacer(minLength:4)
            ViewThatFits(in:.horizontal) {
                counters(true).fixedSize()
                counters(false).fixedSize()
            }
        }
        .font(.system(size:11).monospacedDigit()).foregroundStyle(.secondary)
        .controlSize(.mini).lineLimit(1).padding(.horizontal,9).frame(height:25)
}
    private func counters(_ full:Bool) -> some View {
        HStack(spacing:14) {
            ForEach(RegistryState.allCases,id: \.rawValue) { state in
                let labels = m.totals[state] == 1 ? singularLabels[m.language] : registryLabels[m.language]
                let value = String(m.totals[state])
                let title = value+" "+labels[state.rawValue+1]
                HStack(spacing:4) {
                    Circle().fill(state.color).frame(width:7,height:7)
                    Text(full ? title : value).foregroundStyle(Color.primary)
                }.help(title).accessibilityElement(children:.ignore).accessibilityLabel(Text(title))
            }
        }
    }
    private func compactSelector(_ title:String) -> some View {
        HStack(spacing:4) {
            Text(title).foregroundStyle(.primary).font(.system(size:11)).lineLimit(1).truncationMode(.middle)
            Spacer(minLength:0)
            Image(systemName:"chevron.up.chevron.down").font(.system(size:8,weight:.bold))
                .foregroundStyle(.white).frame(width:13,height:13)
                .background(Color.blue,in:RoundedRectangle(cornerRadius:3))
        }.padding(.leading,6).padding(.trailing,3).frame(height:17)
            .background(Color(nsColor:.textBackgroundColor),in:RoundedRectangle(cornerRadius:4))
            .overlay(RoundedRectangle(cornerRadius:4).stroke(Color.secondary.opacity(0.35)))
            .contentShape(Rectangle())
    }
    func heading(_ node:Entry) -> some View {
        let info = node.classDetails
        let inheritance = ["Inheritance","Herencia","Héritage","Ereditarietà","Vererbung","Herança"][m.language]
        let bundle = ["Bundle ID","ID del paquete","ID du paquet","ID pacchetto","Bundle-ID","ID do pacote"][m.language]
        return VStack(alignment:.leading,spacing:6) {
            if m.showPath {
                let pathTitle = "("+m.plane+")"+(node.depth == 0 ? "" : node.path)
                let pathNodes = m.entries.filter { $0.id == node.id || node.id.hasPrefix($0.id+"/") } + node.children
                compactSelector(pathTitle).overlay {
                    RegistryPopup(names:pathNodes.map { $0.depth == 0 ? "("+m.plane+")" : $0.name },
                                  selected:pathNodes.firstIndex { $0.id == node.id }) { i in
                        guard let target=m.entries.first(where:{$0.id == pathNodes[i].id}) else {return}
                        m.query=""
                        m.reveal(target)
                        m.select(target)
                    }
                }.help(node.path)
            }
            HStack(spacing:8) {
                Text(m.orderTitle(node)+node.name).font(.system(size:11,weight:.medium)).help(node.name+" · 0x"+String(node.number,radix:16))
                Spacer(minLength:2)
                if let date = node.removed {
                    Text(historyLabels[m.language][3]+" · "+date.formatted()).foregroundStyle(RegistryState.removed.color)
                } else if !node.changed.isEmpty {
                    Text(modifiedLabels[m.language]+" (\(node.changed.count))").foregroundStyle(RegistryState.modified.color)
                        .help(node.changed.sorted().joined(separator:"\n"))
                }
            }.frame(height:16)
            HStack {
                Text(inheritance).fontWeight(.semibold).frame(width:96,alignment:.leading)
                Text(info.chain).help(info.chain)
                Spacer()
            }
            HStack {
                Text(bundle).fontWeight(.semibold).frame(width:96,alignment:.leading)
                Text(info.bundle == "__kernel__" ? "com.apple.kernel" : info.bundle).help(info.bundle)
                Spacer()
            }.padding(.top,13)
        }.lineLimit(1).font(.system(size:11)).textSelection(.enabled)
            .padding(.horizontal,10).padding(.vertical,5)
            .background(Color(nsColor:.windowBackgroundColor).overlay(Color.primary.opacity(0.075)))
    }
    var detail: some View {
        VStack(alignment:.leading,spacing:0) {
            if let node = m.selected {
                if m.sidebarEnabled { heading(node) }
                HStack {
                    TextField(m.w[5],text:$m.filter).textFieldStyle(.roundedBorder)
                    Text("\(filtered.count)").monospacedDigit()
                }.controlSize(.small).padding(.horizontal,8).padding(.vertical,5)
                Table(propertyRows,selection:$key) {
                    TableColumn(m.w[2]) { field in
                        HStack(spacing:4) {
                            if field.children != nil {
                                Button {
                                    if !openFields.insert(field.id).inserted { openFields.remove(field.id) }
                                } label: {
                                    Image(systemName:openFields.contains(field.id) || !m.filter.isEmpty ? "chevron.down" : "chevron.right").font(.caption)
                                }.buttonStyle(.plain).disabled(!m.filter.isEmpty)
                            }
                            Text(field.name).foregroundStyle(node.changed.contains(field.id) ? RegistryState.modified.color : Color.primary).lineLimit(1).help(field.id)
                        }.padding(.leading,CGFloat(field.id.filter { $0 == "/" }.count)*10)
                    }.width(min:110,ideal:180,max:290)
                    TableColumn(m.w[3],value:\.type).width(min:65,ideal:88,max:115)
                    TableColumn(m.w[4]) { f in Text(verbatim:String(f.displayValue(preferHex:m.hex).prefix(160))).lineLimit(1) }
                }.font(.system(size:CGFloat(m.size))).alternatingRowBackgrounds(m.stripes ? .enabled : .disabled)
                .contextMenu(forSelectionType: String.self) { ids in
                    if let id = ids.first, let field = propertyRows.first(where: { $0.id == id }) {
                        PropertyCopyMenu(field:field, language:m.language, value:field.displayValue(preferHex:m.hex))
                    }
                }
                if let key, let f = filtered.lazy.compactMap({ $0.find(key) }).first {
                    Inspector(field:f,language:m.language,hex:f.usesHex(preferHex:m.hex)).id(f.id+f.type+String(m.hex))
                }
            } else { Spacer() }
        }.onChange(of:m.selected?.id) { key = nil; openFields.removeAll() }
    }
}

struct Columns: View {
    @DisplayModel var m:Model
    var body: some View {
        let path = m.selected?.id ?? ""
        let ancestors = m.entries.filter { !$0.children.isEmpty && (path == $0.id || path.hasPrefix($0.id+"/")) }
        let groups = [Array(m.entries.prefix(1))] + ancestors.map(\.children)
        ScrollViewReader { reader in
            ScrollView(.horizontal) {
                HStack(spacing:0) {
                    ForEach(groups.indices,id:\.self) { i in
                        List(groups[i]) { row in
                            Button {
                                m.reveal(row)
                                m.select(row)
                            } label: {
                                HStack {
                                    if m.deviceIcons, let symbol = row.deviceSymbol { DeviceGlyph(symbol:symbol) }
                                    Text(row.name).foregroundStyle(row.statusColor ?? Color.primary).lineLimit(1)
                                    Spacer()
                                    if !row.children.isEmpty { Image(systemName:"chevron.right") }
                                }.padding(5).background(path == row.id || path.hasPrefix(row.id+"/") ? registrySelection : .clear,in:RoundedRectangle(cornerRadius:5))
                            }.buttonStyle(.plain)
                        }.frame(width:164).id(i)
                        Divider()
                    }
                }
            }.onChange(of:path,initial:true) { reader.scrollTo(groups.count-1,anchor:.trailing) }
        }
    }
}

private let treeCommands = [
    ["Expand all","Collapse all"],["Expandir todo","Contraer todo"],
    ["Tout développer","Tout réduire"],["Espandi tutto","Comprimi tutto"],
    ["Alle aufklappen","Alle zuklappen"],["Expandir tudo","Recolher tudo"]
]

private struct TreeRows: View {
    @DisplayModel var m: Model
    let rows: [Entry]
    let search: Model.SearchTree?
    var body: some View {
        ScrollView {
            LazyVStack(alignment:.leading,spacing:0) {
                ForEach(Array(rows.enumerated()),id:\.element.id) { index,row in
                    TreeLine(m:m,row:row,guideRevision:m.guideRevision,odd:index%2 == 1,
                             active:row.id == m.selected?.id, open:search?.branches.contains(row.id) ?? m.expanded.contains(row.id),
                             guides:m.flatOrder ? [] : (search?.lines[row.id] ?? m.treeLines[row.id] ?? []),
                             sidebar:m.sidebarEnabled, icons:m.deviceIcons, counts:m.counts, stripes:m.stripes,
                             flat:m.flatOrder, searching:search != nil, hit:search?.hits.contains(row.id) ?? false, prefix:m.orderTitle(row)).id(row.id)
                }
            }
        }
        .background(Color(nsColor:.textBackgroundColor))
        .focusable()
        .onMoveCommand { direction in
            guard let selected = m.selected, let i = rows.firstIndex(where:{ $0.id == selected.id }) else { return }
            switch direction {
            case .up: if i>0 { m.select(rows[i-1]) }
            case .down: if i+1<rows.count { m.select(rows[i+1]) }
            case .right:
                if search != nil { if i+1 < rows.count && rows[i+1].depth > selected.depth { m.select(rows[i+1]) }; return }
                if !m.expanded.insert(selected.id).inserted,let first = selected.children.first { m.select(first) }
            case .left:
                if search != nil || m.expanded.remove(selected.id) == nil || selected.children.isEmpty {
                    if let parent = rows.prefix(i).last(where:{ $0.depth < selected.depth }) { m.select(parent) }
                }
            default: break
            }
        }
    }
}

private struct TreeLine: View {
    // Observe the registry once in TreeRows, not once per visible device.
    let m:Model
    let row:Entry
    let guideRevision: UInt64
    let odd, active, open:Bool
    let guides:[Bool]
    let sidebar, icons, counts, stripes, flat, searching, hit:Bool
    let prefix:String
    var body: some View {
        let branch = !flat && (searching ? open : !row.children.isEmpty)
        let step:CGFloat = 16
        let height:CGFloat = sidebar ? 23 : 16
        HStack(spacing:3) {
            if !flat {
                Button {
                    if !m.expanded.insert(row.id).inserted { m.expanded.remove(row.id) }
                } label: {
                    Image(systemName:branch ? (open ? "chevron.down" : "chevron.right") : "circle.fill")
                        .font(.system(size:branch ? 9 : 4,weight:.bold))
                        .opacity(branch ? 1 : 0.45).frame(width:15,height:height).contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(!branch || searching)
            }
            if icons, let symbol = row.deviceSymbol { DeviceGlyph(symbol:symbol) }
            Text(prefix+row.name).font(.system(size:sidebar ? 13 : 11,weight:hit ? .bold : .regular)).foregroundStyle(searching ? (hit ? Color.primary : Color.secondary) : (row.statusColor ?? Color.primary)).lineLimit(1).truncationMode(.middle)
            Spacer(minLength:0)
            if let state = row.state { Text(state.mark).font(.system(size:12,weight:.bold)) }
            if sidebar && counts && branch {
                Text(String(row.children.count)).font(.caption2.monospacedDigit()).opacity(0.7)
            }
        }
        .padding(.leading,4+step*CGFloat(guides.count)).padding(.trailing,8)
        .frame(height:height)
        .foregroundStyle(row.statusColor ?? Color.primary)
        .background {
            Canvas { c,size in
                var path = Path()
                for (i,more) in guides.enumerated() {
                    let x = 11.5+CGFloat(i)*step
                    let last = i == guides.count-1
                    if more || last {
                        path.move(to:CGPoint(x:x,y:0))
                        path.addLine(to:CGPoint(x:x,y:more ? size.height : size.height/2))
                    }
                    if last {
                        path.move(to:CGPoint(x:x,y:size.height/2))
                        path.addLine(to:CGPoint(x:x+step-(branch ? 5 : 1),y:size.height/2))
                    }
                }
                if branch && open {
                    let x = 11.5+CGFloat(guides.count)*step
                    path.move(to:CGPoint(x:x,y:size.height/2+4))
                    path.addLine(to:CGPoint(x:x,y:size.height))
                }
                c.stroke(path,with:.color((active ? Color.white : Color.secondary).opacity(0.66)),lineWidth:1.25)
            }
            // Replace only the drawing surface. Rows and the scroll view keep their identity.
            .id(guideRevision)
            .allowsHitTesting(false)
        }
        .background(active ? registrySelection : Color.primary.opacity(stripes && odd ? 0.046 : 0))
        .contentShape(Rectangle()).onTapGesture { m.select(row) }.help(row.path)
    }
}

private let singularLabels = [
    ["entry","connected","disconnected","modified"],
    ["entrada","conectada","desconectada","modificada"],
    ["entrée","connectée","déconnectée","modifiée"],
    ["voce","connessa","disconnessa","modificata"],
    ["Eintrag","verbunden","getrennt","geändert"],
    ["entrada","conectada","desconectada","modificada"]
]
private let registryLabels = [
    ["entries","connected","disconnected","modified"],
    ["entradas","conectadas","desconectadas","modificadas"],
    ["entrées","connectées","déconnectées","modifiées"],
    ["voci","connesse","disconnesse","modificate"],
    ["Einträge","verbunden","getrennt","geändert"],
    ["entradas","conectadas","desconectadas","modificadas"]
]
private func adaptiveColor(_ light:Int,_ dark:Int) -> Color {
    Color(nsColor:NSColor(name:nil) { appearance in
        let rgb = appearance.bestMatch(from:[.aqua,.darkAqua]) == .darkAqua ? dark : light
        return NSColor(srgbRed:CGFloat(rgb >> 16)/255,green:CGFloat((rgb >> 8)&255)/255,blue:CGFloat(rgb&255)/255,alpha:1)
    })
}
private let registrySelection = adaptiveColor(0xd7eaff,0x204e7e)
private extension RegistryState {
    static let colors = [adaptiveColor(0x00744e,0x61d9aa),adaptiveColor(0xb32b39,0xff8889),adaptiveColor(0x9b5000,0xffba62)]
    var color:Color { Self.colors[rawValue] }
    var mark:String { ["+","−","~"][rawValue] }
}
extension Entry {
    var statusColor:Color? { state?.color }
}
private struct DeviceGlyph:View {
    let symbol:String
    var body: some View {
        Group {
            if symbol == "bluetooth" {
                Path { p in
                    p.addLines([CGPoint(x:2,y:3),CGPoint(x:10,y:10),CGPoint(x:6,y:13),CGPoint(x:6,y:1),CGPoint(x:10,y:4),CGPoint(x:2,y:11)])
                }.stroke(lineWidth:1.2).frame(width:12,height:14)
            } else {
                Image(systemName:symbol).font(.system(size:11))
            }
        }.frame(width:15).foregroundStyle(.secondary).accessibilityHidden(true)
    }
}
let registrationTerms = [
"Registry order|Numbered tree|Global list|Registry ID order in this plane. Driver start times are unknown.",
"Orden de registro|Árbol numerado|Lista global|Orden por ID en este plano. Se desconoce la hora de arranque de los controladores.",
"Ordre du registre|Arbre numéroté|Liste globale|Ordre des ID du plan. Heure de démarrage des pilotes inconnue.",
"Ordine di registrazione|Albero numerato|Elenco globale|Ordine degli ID del piano. Orario di avvio dei driver sconosciuto.",
"Registrierungsreihenfolge|Nummerierter Baum|Gesamtliste|Nach ID dieser Ebene. Startzeiten der Treiber sind unbekannt.",
"Ordem de registo|Árvore numerada|Lista global|Ordem dos IDs deste plano. Hora de arranque dos controladores desconhecida."
].map{$0.components(separatedBy:"|")}

extension Model {
    var numbered:Bool { archive == nil && orderMode != 0 }
    var flatOrder:Bool { numbered && orderMode == 2 }
    func orderTitle(_ node:Entry)->String {
        guard numbered,let rank=ranks[node.number] else { return "" }
        return "#"+String(rank)+"  "
    }
    func ordered(_ root:Entry)->Entry {
        guard numbered else { ranks=[:]; return root }
        let ids=Set(root.all.map(\.number)).sorted()
        ranks=Dictionary(uniqueKeysWithValues:ids.enumerated().map{($0.element,$0.offset+1)})
        func sort(_ node:Entry)->Entry {
            var n=node
            n.children=node.children.sorted{$0.number<$1.number}.map(sort)
            return n
        }
        return sort(root)
    }
}

private struct VersionCheckButton: View {
    let language: Int
    @AppStorage("dailyUpdates") private var daily = false

    var body: some View {
        let mode = ["Manual","Manual","Manuel","Manuale","Manuell","Manual"]
        let title = updateTitles[language][0]
        let hint = title + " · " + (daily ? updateTitles[language][1] : mode[language])
        Button { explorer.checkAppVersion() } label: {
            Image(systemName:"arrow.triangle.2.circlepath")
                .font(.system(size:12,weight:.medium))
                .foregroundStyle(daily ? Color.blue : Color.secondary)
                .frame(width:20,height:18).contentShape(Rectangle())
        }.buttonStyle(.plain).help(hint).accessibilityLabel(Text(title))
            .accessibilityValue(Text(daily ? updateTitles[language][1] : mode[language]))
    }
}

// Keep the native menu's hit area over the entire custom face, including the arrows.
private struct RegistryPopup:NSViewRepresentable {
    let names:[String]
    let selected:Int?
    let pick:(Int)->Void
    @Environment(\.isEnabled) var enabled
    final class Popup:NSPopUpButton {
        var pick:((Int)->Void)?
        override var intrinsicContentSize:NSSize { NSSize(width:NSView.noIntrinsicMetric,height:17) }
        @objc func choose(_ sender:NSPopUpButton) {
            if indexOfSelectedItem >= 0 { pick?(indexOfSelectedItem) }
        }
    }
    func makeNSView(context:Context)->Popup {
        let v=Popup(frame:.zero,pullsDown:false)
        v.isBordered=false
        v.isTransparent=true
        v.target=v
        v.action=#selector(Popup.choose(_:))
        return v
    }
    func updateNSView(_ v:Popup,context:Context) {
        v.isEnabled=enabled
        v.pick=pick
        if v.itemTitles != names {
            v.removeAllItems()
            for title in names { v.menu?.addItem(withTitle:title,action:nil,keyEquivalent:"") }
        }
        v.selectItem(at:selected ?? -1)
    }
}
