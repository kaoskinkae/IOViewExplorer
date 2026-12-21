import Combine
do {
    let model = Model()
    func entry(_ value:Int, _ id:String="A") -> Entry {
        let data = try! PropertyListSerialization.data(fromPropertyList:["value":value],format:.binary,options:0)
        return Entry(id:id,number:1,ref:.saved(data),name:id,kind:"test",path:id,depth:0)
    }
    func waitFor(_ node:Entry) {
        let end = Date().addingTimeInterval(3)
        let expected = properties(node.ref)!
        while model.fields != expected && Date()<end { RunLoop.main.run(until:Date().addingTimeInterval(0.01)) }
        precondition(model.fields == expected)
    }
    model.select(entry(1))
    waitFor(entry(1))
    var blanks = 0
    let token = model.$fields.sink { if $0.isEmpty { blanks += 1 } }
    for i in 2...21 {
        model.select(entry(i),record:false)
        precondition(!model.fields.isEmpty)
        waitFor(entry(i))
    }
    precondition(blanks == 0)
    model.select(entry(80),record:false)
    model.select(entry(81,"B"))
    precondition(model.fields.isEmpty)
    waitFor(entry(81,"B"))
    token.cancel()
    print("20 refreshes, zero blank frames in model, correct device switch")
    let live = Model()
    func refresh() {
        live.load()
        let deadline = Date().addingTimeInterval(10)
        while (live.busy || live.fields.isEmpty) && Date() < deadline {
            RunLoop.main.run(until:Date().addingTimeInterval(0.03))
        }
        precondition(!live.busy && !live.fields.isEmpty && !live.error)
    }
    refresh()
    let id = live.selected!.id
    var clears = 0
    let monitor = live.$fields.sink { if $0.isEmpty { clears += 1 } }
    for _ in 0..<10 { refresh(); precondition(live.selected?.id == id) }
    live.orderMode=1
    live.displayHistory()
    for node in live.entries {
        precondition(node.children.map(\.number) == node.children.map(\.number).sorted())
    }
    live.orderMode=2
    let ids=live.visible.map(\.number)
    precondition(ids.count>1 && ids == ids.sorted())
    precondition(live.orderTitle(live.visible.first!) == "#1  ")
    print("Registry order OK",ids.count)
    monitor.cancel()
    precondition(clears == 0)
    print("10 live refreshes OK",live.entries.count)
    exit(0)
}
