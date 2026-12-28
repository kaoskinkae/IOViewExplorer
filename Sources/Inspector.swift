import SwiftUI

private func copyProperty(_ value:String) {
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(value,forType:.string)
}

struct PropertyCopyMenu: View {
    let field: Field
    let language: Int
    let value: String
    var body: some View {
        Button(words[language][8]) { copyProperty(value) }
        Button(["Copy name","Copiar nombre","Copier le nom","Copia nome","Namen kopieren","Copiar nome"][language]) {
            copyProperty(field.name)
        }
        if field.decoded != nil {
            Button(["Copy hexadecimal","Copiar hexadecimal","Copier en hexadécimal","Copia esadecimale","Hexadezimal kopieren","Copiar hexadecimal"][language]) {
                copyProperty(field.value)
            }
            if field.type == "Number", let decimal = field.decoded {
                Button(["Copy decimal","Copiar decimal","Copier en décimal","Copia decimale","Dezimal kopieren","Copiar decimal"][language]) {
                    copyProperty(decimal)
                }
            }
        }
    }
}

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
                    copyProperty(value)
                } label: { Label(words[language][8],systemImage:"doc.on.doc") }
            }
            ScrollView {
                Text(verbatim:value).font(.system(.body,design:.monospaced))
                    .textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)
            }.frame(height:105).id(hex)
            .contextMenu { PropertyCopyMenu(field:field,language:language,value:value) }
        }.padding(12).background(.background)
    }
}
