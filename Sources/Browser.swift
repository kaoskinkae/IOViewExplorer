import SwiftUI

let planes = registryPlanes()
let words = [
["About","Search devices or classes","Property","Type","Value","Filter properties","Original reference","Independent development","Copy","No results"],
["Acerca de","Buscar dispositivos o clases","Propiedad","Tipo","Valor","Filtrar propiedades","Programa original de referencia","Desarrollo independiente","Copiar","Sin resultados"],
["À propos de","Rechercher un appareil ou une classe","Propriété","Type","Valeur","Filtrer les propriétés","Logiciel de référence","Développement indépendant","Copier","Aucun résultat"],
["Informazioni su","Cerca dispositivi o classi","Proprietà","Tipo","Valore","Filtra proprietà","Programma di riferimento","Sviluppo indipendente","Copia","Nessun risultato"],
["Über","Geräte oder Klassen suchen","Eigenschaft","Typ","Wert","Eigenschaften filtern","Originalprogramm","Unabhängige Entwicklung","Kopieren","Keine Ergebnisse"],
["Sobre","Pesquisar dispositivos ou classes","Propriedade","Tipo","Valor","Filtrar propriedades","Programa de referência","Desenvolvimento independente","Copiar","Sem resultados"]]
final class Model: ObservableObject {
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
    @Published var entries = [Entry]()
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
                self.expanded.formIntersection(valid)
                self.busy = false
                self.error = rows.isEmpty
                if let root = rows.first {
                    self.indexTree(root)
                    if firstLoad { self.resetExpansion() }
                    else if self.expandOnOpen { self.expanded.formUnion(rows.filter { $0.inserted }.map(\.id)) }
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
        error = false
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
    var visible: [Entry] {
        if flatOrder {
            return entries.filter { query.isEmpty || matches($0.name,query) || (classes && matches($0.kind,query)) || (paths && matches($0.path,query)) }.sorted { $0.number < $1.number }
        }
        if !query.isEmpty {
            return entries.filter { matches($0.name,query) || (classes && matches($0.kind,query)) || (paths && matches($0.path,query)) }
        }
        var limit = 0
        return entries.filter { row in
            guard row.depth <= limit else { return false }
            limit = row.depth + (expanded.contains(row.id) ? 1 : 0)
            return true
        }
    }
}
struct Browser: View {
    @ObservedObject var m: Model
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
            HStack {
                Image(nsImage:eel).foregroundStyle(.teal)
                Text(m.archive?.name ?? "IOViewExplorer").font(.headline).lineLimit(1).truncationMode(.middle)
                Button { explorer.preferences() } label: { Image(systemName:"gearshape") }
                Button { m.go(true) } label: { Image(systemName:"chevron.left") }.disabled(m.back.isEmpty || m.busy)
                Button { m.go(false) } label: { Image(systemName:"chevron.right") }.disabled(m.forward.isEmpty || m.busy)
                Picker("",selection:$m.plane) {
                    ForEach(m.available,id:\.self) { Text($0) }
                }.labelsHidden().frame(width:165).disabled(m.busy || m.audit != nil)
                 .onChange(of:m.plane) { m.back = []; m.forward = []; m.query = ""; m.expanded = []; m.selected = nil; m.load() }
                Spacer()
                if !m.sidebarEnabled { searchBox.frame(minWidth:125,maxWidth:260) }
                if m.busy && m.entries.isEmpty { ProgressView().controlSize(.small) }
                if m.error { Text(labels[m.language][5]).foregroundStyle(.orange) }
                Button(action:m.load) { Label(labels[m.language][3],systemImage:"arrow.clockwise") }.disabled(m.busy)
                Button { explorer.about() } label: { Image(systemName:"info.circle") }
            }.padding(12)
            Divider()
            if !m.sidebarEnabled, let node = m.selected { heading(node); Divider() }
            if m.numbered {
                Text(registrationTerms[m.language][3]).font(.caption).foregroundStyle(.secondary).padding(4)
            }
            if let a = m.audit {
                HStack {
                    Image(systemName:"timer")
                    Text(a.plane)
                    Text(String(format:"%02d:%02d",m.remaining/60,m.remaining%60)).monospacedDigit()
                    ProgressView(value:Double(a.duration-m.remaining),total:Double(a.duration))
                    Text(auditLabels[m.language][3]+" · "+String(a.rows.count)).foregroundStyle(.red)
                    Button(auditLabels[m.language][1]) { m.stopAudit() }
                }.padding(8)
            }
            HSplitView {
                sidebar.frame(minWidth:280,idealWidth:m.sidebarEnabled ? 330 : 450,maxWidth:m.sidebarEnabled ? 395 : .infinity)
                detail.frame(minWidth:420).layoutPriority(m.sidebarEnabled ? 1 : 0)
            }
        }.frame(minWidth:800,minHeight:460).tint(.teal)
    }
    var searchBox: some View { TextField(m.w[1],text:$m.query).focused($searching).onChange(of:m.searchFocus) { searching = true }.textFieldStyle(.roundedBorder) }
    var sidebar: some View {
        VStack(spacing:0) {
            if m.sidebarEnabled { searchBox.padding(10) }
            if m.columns && !m.numbered && m.query.isEmpty {
                Columns(m:m)
            } else {
            let rows = m.visible
            ScrollViewReader { reader in
            TreeRows(m:m,rows:rows)
            .onChange(of:m.selected?.id) { if let id = m.selected?.id { DispatchQueue.main.async { reader.scrollTo(id) } } }
            .onChange(of:m.query) {
                if m.query.isEmpty, let node = m.selected {
                    m.reveal(node)
                    DispatchQueue.main.async { reader.scrollTo(node.id) }
                }
            }
            }
            HStack {
                Button {
                    m.query = ""
                    m.expanded = Set(m.entries.filter { !$0.children.isEmpty }.map(\.id))
                } label: { Image(systemName:"arrow.up.left.and.arrow.down.right") }.help(treeCommands[m.language][0])
                Button { m.query = ""; m.expanded = [] } label: {
                    Image(systemName:"arrow.down.right.and.arrow.up.left")
                }.help(treeCommands[m.language][1])
                Text(rows.isEmpty ? m.w[9] : "\(rows.count) / \(m.entries.count)")
                Spacer()
                Text(m.plane)
            }
                .font(.caption).foregroundStyle(.secondary).padding(10)
            }
        }
    }
    func heading(_ node:Entry) -> some View {
                VStack(alignment:.leading,spacing:7) {
                    // Reserve one status line so transient changes never move the table.
                    ZStack(alignment:.leading) {
                        Text(" ").hidden()
                        if let date = node.removed {
                            Label(historyLabels[m.language][3]+" · "+date.formatted(),systemImage:"minus.circle.fill").foregroundStyle(.red)
                        } else if !node.changed.isEmpty {
                            Label(modifiedLabels[m.language]+" · "+node.changed.sorted().joined(separator:", "),systemImage:"pencil.circle.fill")
                                .foregroundStyle(.orange).help(node.changed.sorted().joined(separator:"\n"))
                        }
                    }.lineLimit(1).frame(height:20)
                    Label(m.orderTitle(node)+node.name,systemImage:node.symbol).font(.title2.bold()).lineLimit(1)
                    Text(node.kind + "   ·   0x" + String(node.number,radix:16)).font(.system(.body,design:.monospaced)).foregroundStyle(.secondary)
                    if m.showPath { Text(node.path).lineLimit(2).truncationMode(.middle).font(.caption).help(node.path) }
                }.textSelection(.enabled).padding(16).frame(maxWidth:.infinity,alignment:.leading)
                .background(LinearGradient(colors:[.teal.opacity(0.16),.blue.opacity(0.04)],startPoint:.leading,endPoint:.trailing))
    }
    var detail: some View {
        VStack(alignment:.leading,spacing:0) {
            if let node = m.selected {
                if m.sidebarEnabled { heading(node) }
                HStack {
                    TextField(m.w[5],text:$m.filter).textFieldStyle(.roundedBorder)
                    Text("\(filtered.count)").monospacedDigit()
                }.padding(10)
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
                            Text(field.name).foregroundStyle(node.changed.contains(field.id) ? Color.orange : Color.primary).lineLimit(1).help(field.id)
                        }.padding(.leading,CGFloat(field.id.filter { $0 == "/" }.count)*10)
                    }.width(min:110,ideal:180,max:290)
                    TableColumn(m.w[3],value:\.type).width(min:65,ideal:88,max:115)
                    TableColumn(m.w[4]) { f in Text(verbatim:String((m.hex ? f.value : f.summary).prefix(160))).lineLimit(1) }
                }.font(.system(size:CGFloat(m.size))).alternatingRowBackgrounds(m.stripes ? .enabled : .disabled)
                if let key, let f = filtered.lazy.compactMap({ $0.find(key) }).first {
                    Inspector(field:f,language:m.language,hex:m.hex).id(f.id+String(m.hex))
                }
            } else { Spacer() }
        }.onChange(of:m.selected?.id) { key = nil; openFields.removeAll() }
    }
}

struct Columns: View {
    @ObservedObject var m:Model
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
                                    Text(row.name).foregroundStyle(row.statusColor ?? Color.primary).lineLimit(1)
                                    Spacer()
                                    if !row.children.isEmpty { Image(systemName:"chevron.right") }
                                }.padding(5).background(path == row.id || path.hasPrefix(row.id+"/") ? Color.teal.opacity(0.23) : .clear,in:RoundedRectangle(cornerRadius:5))
                            }.buttonStyle(.plain)
                            .contextMenu { AuditAction(m:m) }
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
    @ObservedObject var m: Model
    let rows: [Entry]
    var body: some View {
        ScrollView {
            LazyVStack(alignment:.leading,spacing:0) {
                ForEach(Array(rows.enumerated()),id:\.element.id) { index,row in
                    TreeLine(m:m,row:row,odd:index%2 == 1).id(row.id)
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
                if !m.expanded.insert(selected.id).inserted,let first = selected.children.first { m.select(first) }
            case .left:
                if m.expanded.remove(selected.id) == nil || selected.children.isEmpty {
                    if let parent = rows.prefix(i).last(where:{ $0.depth < selected.depth }) { m.select(parent) }
                }
            default: break
            }
        }
    }
}

private struct TreeLine: View {
    @ObservedObject var m:Model
    let row:Entry
    let odd:Bool
    var body: some View {
        let active = row.id == m.selected?.id
        let guides = m.query.isEmpty && !m.flatOrder ? m.treeLines[row.id] ?? [] : []
        let branch = !m.flatOrder && !row.children.isEmpty
        let open = m.expanded.contains(row.id)
        let step:CGFloat = 11
        let height:CGFloat = m.sidebarEnabled ? 26 : 18
        HStack(spacing:3) {
            if m.query.isEmpty && !m.flatOrder {
                Button {
                    if !m.expanded.insert(row.id).inserted { m.expanded.remove(row.id) }
                } label: {
                    Image(systemName:branch ? (open ? "chevron.down" : "chevron.right") : "circle.fill")
                        .font(.system(size:branch ? 10 : 4,weight:.bold))
                        .opacity(branch ? 1 : 0.45).frame(width:15,height:height).contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(!branch)
            }
            if m.sidebarEnabled { Image(systemName:row.symbol).frame(width:18) }
            if row.removed != nil { Image(systemName:"minus.circle.fill") }
            if !row.changed.isEmpty { Image(systemName:"pencil.circle.fill") }
            if row.inserted { Image(systemName:"plus.circle.fill") }
            Text(m.orderTitle(row)+row.name).font(.system(size:m.sidebarEnabled ? 13 : 12)).lineLimit(1).truncationMode(.middle)
            Spacer(minLength:0)
            if m.counts && branch {
                Text(String(row.children.count)).font(.caption2.monospacedDigit()).opacity(0.7)
            }
        }
        .padding(.leading,4+step*CGFloat(guides.count)).padding(.trailing,8)
        .frame(height:height)
        .foregroundStyle(row.statusColor ?? (active ? Color.white : Color.primary))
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
                if branch && open && m.query.isEmpty {
                    let x = 11.5+CGFloat(guides.count)*step
                    path.move(to:CGPoint(x:x,y:size.height/2+4))
                    path.addLine(to:CGPoint(x:x,y:size.height))
                }
                c.stroke(path,with:.color((active ? Color.white : Color.secondary).opacity(0.58)),lineWidth:1)
            }
        }
        .background(active ? (row.statusColor != nil ? Color.primary.opacity(0.13) : Color.blue) : Color.primary.opacity(odd ? 0.046 : 0))
        .contentShape(Rectangle()).onTapGesture { m.select(row) }.help(row.path)
        .contextMenu { AuditAction(m:m) }
    }
}

extension Entry {
    var statusColor:Color? {
        if removed != nil { return .red }
        if inserted { return .green }
        if !changed.isEmpty { return .orange }
        return nil
    }
}
private struct AuditAction: View {
    @ObservedObject var m:Model
    var body: some View {
        Button { explorer.exportHardware(protected:true) } label: {
            Label(reportTerms[m.language][0]+"…",systemImage:"person.2.badge.checkmark")
        }.disabled(m.archive != nil || m.busy || m.audit != nil)
        Button { explorer.exportHardware(privateMode:true) } label: {
            Label(privateLabels[m.language],systemImage:"lock.shield")
        }.disabled(m.archive != nil || m.busy || m.audit != nil)
        Button { explorer.exportHardware() } label: {
            Label(exportLabels[m.language],systemImage:"archivebox")
        }.disabled(m.archive != nil || m.busy || m.audit != nil)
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
