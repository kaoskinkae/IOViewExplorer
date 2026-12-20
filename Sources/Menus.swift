import AppKit

private let headings = [
"File|Edit|Registry|View|Go|Bookmarks|Window|Help",
"Archivo|Edición|Registro|Visualización|Ir|Marcadores|Ventana|Ayuda",
"Fichier|Édition|Registre|Présentation|Aller|Signets|Fenêtre|Aide",
"File|Modifica|Registro|Vista|Vai|Preferiti|Finestra|Aiuto",
"Ablage|Bearbeiten|Registrierung|Darstellung|Gehe zu|Lesezeichen|Fenster|Hilfe",
"Arquivo|Editar|Registro|Visualização|Ir|Marcadores|Janela|Ajuda"]
private let actions = [
"Hide|Reset Explorer|Close|Undo|Redo|Cut|Copy|Paste|Select All|Find…|Auto Update|Expand All|Collapse All|Collapse Around Selection|Parent|First Child|Next Sibling|Previous Sibling|Next Path|Previous Path|Add Bookmark|Minimize|Zoom|Bring All to Front|Copy Path|Remove Bookmark|Go to Path…",
"Ocultar|Reiniciar explorador|Cerrar|Deshacer|Rehacer|Cortar|Copiar|Pegar|Seleccionar todo|Buscar…|Actualización automática|Expandir todo|Contraer todo|Contraer salvo la selección|Padre|Primer hijo|Hermano siguiente|Hermano anterior|Ruta siguiente|Ruta anterior|Añadir marcador|Minimizar|Zoom|Traer todo al frente|Copiar ruta|Eliminar marcador|Ir a la ruta…",
"Masquer|Réinitialiser l’explorateur|Fermer|Annuler|Rétablir|Couper|Copier|Coller|Tout sélectionner|Rechercher…|Actualisation automatique|Tout développer|Tout réduire|Isoler la sélection|Parent|Premier enfant|Suivant|Précédent|Chemin suivant|Chemin précédent|Ajouter un signet|Réduire|Zoom|Tout ramener au premier plan|Copier le chemin|Supprimer le signet|Aller au chemin…",
"Nascondi|Reimposta esploratore|Chiudi|Annulla|Ripristina|Taglia|Copia|Incolla|Seleziona tutto|Trova…|Aggiornamento automatico|Espandi tutto|Comprimi tutto|Isola selezione|Genitore|Primo figlio|Successivo|Precedente|Percorso successivo|Percorso precedente|Aggiungi preferito|Riduci|Zoom|Porta tutto in primo piano|Copia percorso|Rimuovi preferito|Vai al percorso…",
"Ausblenden|Explorer zurücksetzen|Schließen|Widerrufen|Wiederholen|Ausschneiden|Kopieren|Einsetzen|Alles auswählen|Suchen…|Automatisch aktualisieren|Alle aufklappen|Alle zuklappen|Auswahl isolieren|Übergeordnet|Erstes Kind|Nächstes Element|Vorheriges Element|Nächster Pfad|Vorheriger Pfad|Lesezeichen hinzufügen|Im Dock ablegen|Zoom|Alle nach vorne bringen|Pfad kopieren|Lesezeichen entfernen|Gehe zum Pfad…",
"Ocultar|Reiniciar explorador|Fechar|Desfazer|Refazer|Recortar|Copiar|Colar|Selecionar tudo|Buscar…|Atualização automática|Expandir tudo|Recolher tudo|Isolar seleção|Pai|Primeiro filho|Próximo irmão|Irmão anterior|Próximo caminho|Caminho anterior|Adicionar marcador|Minimizar|Zoom|Trazer tudo para frente|Copiar caminho|Remover marcador|Ir ao caminho…"]

extension Explorer {
    func installMenus(options:NSMenu) {
        let bar = NSMenu()
        let titles = ["IOViewExplorer"] + headings[index].components(separatedBy:"|")
        let menus = titles.map { title -> NSMenu in
            let menu = NSMenu(title:title)
            bar.addItem(withTitle:title,action:nil,keyEquivalent:"").submenu = menu
            return menu
        }
        let a = actions[index].components(separatedBy:"|")
        func add(_ menu:Int,_ tag:Int,_ key:String = "",_ title:String? = nil) -> NSMenuItem {
            let item = menus[menu].addItem(withTitle:title ?? a[tag],action:#selector(command(_:)),keyEquivalent:key)
            item.tag = tag
            item.target = self
            return item
        }
        func native(_ menu:Int,_ tag:Int,_ selector:String,_ key:String) {
            menus[menu].addItem(withTitle:a[tag],action:NSSelectorFromString(selector),keyEquivalent:key)
        }
        _ = add(0,30,"",words[index][0]+" IOViewExplorer")
        menus[0].addItem(withTitle:preferenceText[index][0]+"…",action:#selector(preferences),keyEquivalent:",").target = self
        menus[0].addItem(withTitle:options.title,action:nil,keyEquivalent:"").submenu = options
        menus[0].addItem(.separator())
        native(0,0,"hide:","h")
        menus[0].addItem(withTitle:labels[index][2]+" IOViewExplorer",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        _ = add(1,1,"n")
        _ = add(1,33,"o",labels[index][0]+"…")
        if model.archive != nil { _ = add(1,34,"",preferenceText[index][19]) }
        native(1,2,"performClose:","w")
        for (i,s,k) in [(3,"undo:","z"),(4,"redo:","Z"),(5,"cut:","x"),(6,"copy:","c"),(7,"paste:","v"),(8,"selectAll:","a")] {
            native(2,i,s,k)
        }
        menus[2].addItem(.separator())
        _ = add(2,9,"f")
        _ = add(2,24,"C")
        _ = add(3,31,"r",labels[index][3])
        add(3,10,"",a[10]+" ("+String(model.seconds)+" s)").state = automatic == nil ? .off : .on
        for n in 11...13 { _ = add(4,n) }
        menus[4].addItem(.separator())
        for (i,p) in model.available.prefix(9).enumerated() { _ = add(4,40+i,String(i+1),p) }
        for n in 14...17 { _ = add(5,n) }
        menus[5].addItem(.separator())
        _ = add(5,18,"]")
        _ = add(5,19,"[")
        _ = add(5,26,"G")
        _ = add(6,20,"d")
        _ = add(6,25)
        menus[6].addItem(.separator())
        for (i,path) in bookmarks.enumerated() {
            let entry = add(6,100+i,"",String(path.split(separator:"/").last ?? ""))
            entry.toolTip = path
        }
        native(7,21,"performMiniaturize:","m")
        native(7,22,"performZoom:","")
        native(7,23,"arrangeInFront:","")
        _ = add(8,32,"?",titles[8]+" · IOViewExplorer")
        NSApp.mainMenu = bar
        NSApp.windowsMenu = menus[7]
        NSApp.helpMenu = menus[8]
    }
    @objc func command(_ sender:NSMenuItem) {
        let m = model
        let tag = sender.tag
        func jump(_ node:Entry?) {
            guard let node else { NSSound.beep(); return }
            m.reveal(node)
            m.select(node)
        }
        if tag == 30 { about(); return }
        if tag == 32 {
            let panel = NSAlert()
            panel.messageText = "IOViewExplorer"
            let a = actions[index].components(separatedBy:"|")
            panel.informativeText = "⌘F   " + a[9] + "\n⌘R   " + labels[index][3] + "\n⌘D   " + a[20] + "\n⌘⇧C   " + a[24] + "\n⌘1–" + String(min(9,m.available.count)) + "   " + m.available.joined(separator:" · ")
            panel.runModal()
            return
        }
        showWindow()
        switch tag {
        case 1: m.query = ""; m.filter = ""; m.expanded = []; m.selected = nil; m.load()
        case 9: m.searchFocus += 1
        case 10: if m.archive == nil { m.auto.toggle() } else { NSSound.beep() }
        case 11: m.query = ""; m.expanded = Set(m.entries.map(\.id))
        case 12: m.query = ""; m.expanded = []
        case 13: m.expanded = []; if let node = m.selected { m.reveal(node) }
        case 14...17:
            guard let node = m.selected else { return }
            let parent = m.entries.first { $0.children.contains { $0.id == node.id } }
            if tag == 14 { jump(parent) }
            else if tag == 15 { jump(node.children.first) }
            else if let rows = parent?.children, let i = rows.firstIndex(where:{ $0.id == node.id }) {
                let j = i + (tag == 16 ? 1 : -1)
                jump(rows.indices.contains(j) ? rows[j] : nil)
            }
        case 18,19: m.go(tag == 19)
        case 20,25:
            guard let path = m.selected?.path else { return }
            let id = m.plane + ":" + path
            bookmarks.removeAll { $0 == id }
            if tag == 20 { bookmarks.append(id) }
            UserDefaults.standard.set(bookmarks,forKey:"paths")
            rebuild()
        case 24:
            if let path = m.selected?.path {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(m.plane+":"+path,forType:.string)
            }
        case 26:
            let panel = NSAlert()
            panel.messageText = sender.title
            let input = NSTextField(frame:NSMakeRect(0,0,410,24))
            panel.accessoryView = input
            panel.window.initialFirstResponder = input
            panel.addButton(withTitle:"OK")
            panel.addButton(withTitle:"Esc").keyEquivalent = "\u{1b}"
            if panel.runModal() == .alertFirstButtonReturn { m.navigate(input.stringValue) }
        case 31: m.load()
        case 33: openCapture()
        case 34: if !m.busy { switchSource(nil) }
        case 40...48: if !m.busy && m.available.indices.contains(tag-40) { m.plane = m.available[tag-40] }
        case 100...: if bookmarks.indices.contains(tag-100) { m.navigate(bookmarks[tag-100]) }
        default: break
        }
    }
}
