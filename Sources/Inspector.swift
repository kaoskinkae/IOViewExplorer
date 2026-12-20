import SwiftUI

struct Inspector: View {
    let field: Field
    let language: Int
    @State var hex: Bool
    private var value: String { hex ? field.value : field.decoded ?? field.value }
    var body: some View {
        VStack(spacing:6) {
            HStack {
                Text(field.id).font(.headline).lineLimit(1).help(field.id)
                Spacer()
                if field.decoded != nil {
                    Picker("",selection:$hex) {
                        Text(field.type == "Number" ? "DEC" : "UTF-8").tag(false)
                        Text("HEX").tag(true)
                    }.labelsHidden().pickerStyle(.segmented).frame(width:128)
                }
                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(value,forType:.string)
                } label: { Label(words[language][8],systemImage:"doc.on.doc") }
            }
            ScrollView {
                Text(verbatim:value).font(.system(.body,design:.monospaced))
                    .textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)
            }.frame(height:105).id(hex)
        }.padding(12).background(.background)
    }
}
