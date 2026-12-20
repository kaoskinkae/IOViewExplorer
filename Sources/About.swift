import SwiftUI

struct About: View {
    @ObservedObject var m: Model
    @State private var swimming = false
    @State private var start = Date()
    let rights = ["All rights reserved.","Todos los derechos reservados.","Tous droits réservés.","Tutti i diritti riservati.","Alle Rechte vorbehalten.","Todos os direitos reservados."]
    var body: some View {
        VStack(spacing:10) {
            Button {
                start = Date()
                swimming.toggle()
            } label: {
                ZStack {
                    if swimming {
                        TimelineView(.animation(minimumInterval:1/30)) { time in
                            Cove(time:time.date.timeIntervalSince(start))
                        }
                    } else if let icon = NSImage(named:"Moray") {
                        Image(nsImage:icon).resizable().scaledToFit()
                    }
                }.frame(width:420,height:swimming ? 420 : 150).background(LinearGradient(colors:[.init(red:0,green:0.35,blue:0.46),.init(red:0.02,green:0.06,blue:0.23)],startPoint:.topLeading,endPoint:.bottomTrailing)).clipped()
            }.buttonStyle(.plain)
            Text("IOViewExplorer").font(.title.bold())
            Text(appVersion+" · macOS").foregroundStyle(.secondary)
            Text(m.w[7] + " · kaoskinkae")
            Text(m.w[6] + " · IORegistryExplorer (Apple)").font(.callout)
            Divider()
            Text("© 2026 kaoskinkae. " + rights[m.language]).font(.caption).padding(.bottom,16)
        }.frame(width:420)
    }
}
