import UniformTypeIdentifiers
import AppKit

private let headings = [
"File|Edit|Registry|View|Go|Bookmarks|Window|Help",
"Archivo|Edición|Registro|Visualización|Ir|Marcadores|Ventana|Ayuda",
"Fichier|Édition|Registre|Présentation|Aller|Signets|Fenêtre|Aide",
"File|Modifica|Registro|Vista|Vai|Preferiti|Finestra|Aiuto",
"Ablage|Bearbeiten|Registrierung|Darstellung|Gehe zu|Lesezeichen|Fenster|Hilfe",
"Arquivo|Editar|Registro|Visualização|Ir|Marcadores|Janela|Ajuda"]
private let actions = [
"Hide|Reset Explorer|Close|Undo|Redo|Cut|Copy|Paste|Select All|Find…|Auto Update|Expand All|Collapse All|Collapse Around Selection|Up one level|First item one level down|Next at this level|Previous at this level|Next Path|Previous Path|Add Bookmark|Minimize|Zoom|Bring All to Front|Copy Path|Remove Bookmark|Go to Path…",
"Ocultar|Reiniciar explorador|Cerrar|Deshacer|Rehacer|Cortar|Copiar|Pegar|Seleccionar todo|Buscar…|Actualización automática|Expandir todo|Contraer todo|Contraer salvo la selección|Nivel superior|Primer elemento del nivel inferior|Siguiente del mismo nivel|Anterior del mismo nivel|Ruta siguiente|Ruta anterior|Añadir marcador|Minimizar|Zoom|Traer todo al frente|Copiar ruta|Eliminar marcador|Ir a la ruta…",
"Masquer|Réinitialiser l’explorateur|Fermer|Annuler|Rétablir|Couper|Copier|Coller|Tout sélectionner|Rechercher…|Actualisation automatique|Tout développer|Tout réduire|Isoler la sélection|Niveau supérieur|Premier élément du niveau inférieur|Suivant au même niveau|Précédent au même niveau|Chemin suivant|Chemin précédent|Ajouter un signet|Réduire|Zoom|Tout ramener au premier plan|Copier le chemin|Supprimer le signet|Aller au chemin…",
"Nascondi|Reimposta esploratore|Chiudi|Annulla|Ripristina|Taglia|Copia|Incolla|Seleziona tutto|Trova…|Aggiornamento automatico|Espandi tutto|Comprimi tutto|Isola selezione|Livello superiore|Primo elemento del livello inferiore|Successivo dello stesso livello|Precedente dello stesso livello|Percorso successivo|Percorso precedente|Aggiungi preferito|Riduci|Zoom|Porta tutto in primo piano|Copia percorso|Rimuovi preferito|Vai al percorso…",
"Ausblenden|Explorer zurücksetzen|Schließen|Widerrufen|Wiederholen|Ausschneiden|Kopieren|Einsetzen|Alles auswählen|Suchen…|Automatisch aktualisieren|Alle aufklappen|Alle zuklappen|Auswahl isolieren|Eine Ebene höher|Erster Eintrag der Unterebene|Nächster Eintrag dieser Ebene|Vorheriger Eintrag dieser Ebene|Nächster Pfad|Vorheriger Pfad|Lesezeichen hinzufügen|Im Dock ablegen|Zoom|Alle nach vorne bringen|Pfad kopieren|Lesezeichen entfernen|Gehe zum Pfad…",
"Ocultar|Reiniciar explorador|Fechar|Desfazer|Refazer|Recortar|Copiar|Colar|Selecionar tudo|Buscar…|Atualização automática|Expandir tudo|Recolher tudo|Isolar seleção|Nível superior|Primeiro elemento do nível inferior|Seguinte no mesmo nível|Anterior no mesmo nível|Próximo caminho|Caminho anterior|Adicionar marcador|Minimizar|Zoom|Trazer tudo para frente|Copiar caminho|Remover marcador|Ir ao caminho…"]

let historyLabels = [
"Show terminated objects|Clear history|Export history…|Terminated|Added",
"Mostrar objetos finalizados|Limpiar historial|Exportar historial…|Finalizado|Añadido",
"Afficher les objets terminés|Effacer l’historique|Exporter l’historique…|Terminé|Ajouté",
"Mostra oggetti terminati|Cancella cronologia|Esporta cronologia…|Terminato|Aggiunto",
"Beendete Objekte anzeigen|Verlauf löschen|Verlauf exportieren…|Beendet|Hinzugefügt",
"Mostrar objetos finalizados|Limpar histórico|Exportar histórico…|Finalizado|Adicionado"
].map { $0.components(separatedBy:"|") }
extension Explorer {
    var reloadTreeTitle: String {
        ["Reload Tree","Recargar árbol","Recharger l’arborescence","Ricarica albero","Baum neu laden","Recarregar árvore"][index]
    }
    func installMenus(options:NSMenu) {
        let bar = NSMenu()
        let titles = ["IOViewExplorer"] + headings[index].components(separatedBy:"|")
        var menus = titles.map { title -> NSMenu in
            let menu = NSMenu(title:title)
            bar.addItem(withTitle:title,action:nil,keyEquivalent:"").submenu = menu
            return menu
        }
        // Keep the existing menu indices used by commands and insert Audits after Registry.
        let auditTitle = ["Audits","Auditorías","Audits","Verifiche","Prüfungen","Auditorias"][index]
        let audits = NSMenu(title:auditTitle)
        let auditMenuItem = bar.insertItem(withTitle:auditTitle,action:nil,keyEquivalent:"",at:4)
        auditMenuItem.submenu = audits
        let hideReportTools = true
        let auditIndex = menus.count
        menus.append(audits)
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
        _ = add(0,50,"",updateTitles[index][0])
        add(0,51,"",updateTitles[index][1]).state = UserDefaults.standard.bool(forKey:"dailyUpdates") ? .on : .off
        if UserDefaults.standard.bool(forKey:"dailyUpdates") {
            add(0,54,"",downloadTitles[index]).state = updateController.updater.automaticallyDownloadsUpdates ? .on : .off
        }
        menus[0].addItem(withTitle:preferenceText[index][0]+"…",action:#selector(preferences),keyEquivalent:",").target = self
        // The app menu already provides Settings with Command-comma.
        for item in options.items where item.action == #selector(preferences) {
            options.removeItem(item)
        }
        menus[0].addItem(withTitle:options.title,action:nil,keyEquivalent:"").submenu = options
        menus[0].addItem(.separator())
        native(0,0,"hide:","h")
        menus[0].addItem(withTitle:labels[index][2]+" IOViewExplorer",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        _ = add(1,1,"n")
        _ = add(1,31,"r",reloadTreeTitle)
        _ = add(1,33,"o",labels[index][0]+"…")
        if model.archive == nil { _ = add(1,39,"s",["Save snapshot…","Guardar captura…","Enregistrer la capture…","Salva istantanea…","Momentaufnahme sichern…","Salvar captura…"][index]) }
        if model.archive != nil { _ = add(1,34,"",preferenceText[index][19]) }
        native(1,2,"performClose:","w")
        for (i,s,k) in [(3,"undo:","z"),(4,"redo:","Z"),(5,"cut:","x"),(6,"copy:","c"),(7,"paste:","v"),(8,"selectAll:","a")] {
            native(2,i,s,k)
        }
        menus[2].addItem(.separator())
        _ = add(2,9,"f")
        _ = add(2,24,"C")
        add(3,10,"",a[10]+" ("+String(model.seconds)+" s)").state = automatic == nil ? .off : .on
        if model.archive == nil {
            menus[3].addItem(.separator())
            add(3,35,"",historyLabels[index][0]).state = model.showRemoved ? .on : .off
            _ = add(3,36,"",historyLabels[index][2])
            _ = add(3,37,"",historyLabels[index][1])
        }
        func icon(_ item:NSMenuItem,_ symbol:String) {
            item.image=NSImage(systemSymbolName:symbol,accessibilityDescription:item.title)
        }
        let words=panelText[index]
        if model.archive == nil {
            if model.audit == nil {
                if model.available.contains("IOUSB") { icon(add(auditIndex,57,"",reportTerms[index][2]+"…"),"cable.connector") }
                icon(add(auditIndex,38,"",auditLabels[index][0]+"…"),"timer")
                icon(add(auditIndex,52,"","DSDT · IOReg · PCI…"),"archivebox")
            } else {
                let progress=audits.addItem(withTitle:model.plane+" · TXT · "+String(model.remaining)+" s",action:nil,keyEquivalent:"")
                progress.tag=1799
                icon(progress,"timer")
            }
            audits.addItem(.separator())
            let graphics=audits.addItem(withTitle:graphicsWords[index][0]+"…",action:#selector(showGraphics(_:)),keyEquivalent:"")
            graphics.target=self
            icon(graphics,"cpu")
            let monitors=audits.addItem(withTitle:fbWords[index][0]+"…",action:#selector(showFB(_:)),keyEquivalent:"")
            monitors.target=self
            icon(monitors,"display")
            for kind in PanelKind.allCases {
                let item=audits.addItem(withTitle:kind.title(words)+"…",action:#selector(showPanel(_:)),keyEquivalent:"")
                item.target=self
                item.tag=1700+kind.rawValue
                icon(item,kind.icon)
            }
            if model.audit == nil && !hideReportTools { audits.addItem(.separator()) }
        }
        if model.audit == nil {
            icon(add(auditIndex,56,"",reportTerms[index][1]+"…"),"rectangle.split.2x1")
            if model.archive == nil {
                icon(add(auditIndex,53,"",privateLabels[index]),"lock.shield")
                icon(add(auditIndex,55,"",reportTerms[index][0]+"…"),"person.2")
            }
        }
        if model.archive == nil {
            for mode in 1...2 {
                let t=registrationTerms[index]
                add(4,57+mode,"",t[0]+" · "+t[mode]).state = model.orderMode == mode ? .on : .off
            }
            menus[4].addItem(.separator())
        }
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
        for tag in [53,55,56] { audits.item(withTag:tag)?.isHidden = hideReportTools }
        auditMenuItem.isHidden = !audits.items.contains { !$0.isHidden && !$0.isSeparatorItem }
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
        if tag == 38 {
            if m.audit == nil { beginAudit() }
            return
        }
        if m.audit != nil && ([1,26,33,34,35,37].contains(tag) || tag >= 40) { NSSound.beep(); return }
        if tag == 58 || tag == 59 {
            m.orderMode = m.orderMode == tag-57 ? 0 : tag-57
            UserDefaults.standard.set(m.orderMode,forKey:"registryOrder13")
            if !m.busy { m.displayHistory() }
            rebuild()
            return
        }
        if tag == 55 { exportHardware(protected:true); return }
        if tag == 56 { compareFiles(); return }
        if tag == 57 { beginAudit(usb:true); return }
        if tag == 52 || tag == 53 { exportHardware(privateMode:tag == 53); return }
        if tag == 50 { checkAppVersion(); return }
        if tag == 51 || tag == 54 {
            let pref = UserDefaults.standard
            let updater = updateController.updater
            if tag == 51 {
                let daily = !pref.bool(forKey:"dailyUpdates")
                if !daily { updater.automaticallyDownloadsUpdates = false }
                updater.automaticallyChecksForUpdates = daily
                pref.set(daily,forKey:"dailyUpdates")
            } else {
                updater.automaticallyDownloadsUpdates.toggle()
            }
            rebuild()
            return
        }
        if tag == 30 { about(); return }
        if tag == 32 {
            let panel = NSAlert()
            panel.messageText = "IOViewExplorer"
            let a = actions[index].components(separatedBy:"|")
            panel.informativeText = "⌘F   " + a[9] + "\n⌘R   " + reloadTreeTitle + "\n⌘D   " + a[20] + "\n⌘⇧C   " + a[24] + "\n⌘1–" + String(min(9,m.available.count)) + "   " + m.available.joined(separator:" · ")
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
        case 35:
            guard !m.busy else { NSSound.beep(); return }
            m.showRemoved.toggle()
            m.displayHistory()
            rebuild()
        case 36:
            let panel = NSSavePanel()
            panel.nameFieldStringValue = m.plane+"-history.txt"
            let date = ISO8601DateFormatter()
            let log = (m.histories[m.plane]?.events ?? []).map { event in
                [date.string(from:event.date), event.keys.isEmpty ? historyLabels[index][event.added ? 4 : 3] : modifiedLabels[index],String(event.number,radix:16),event.path,event.keys.joined(separator:", ")].joined(separator:"\t")
            }
            if panel.runModal() == .OK, let url = panel.url {
                do { try (["IOViewExplorer · "+m.plane]+log).joined(separator:"\n").write(to:url,atomically:true,encoding:.utf8) }
                catch { NSApp.presentError(error) }
            }
        case 37:
            guard !m.busy else { NSSound.beep(); return }
            let alert = NSAlert()
            alert.messageText = historyLabels[index][1]+" · "+m.plane+"?"
            alert.addButton(withTitle:"OK")
            alert.addButton(withTitle:"Esc").keyEquivalent = "\u{1b}"
            if alert.runModal() == .alertFirstButtonReturn { m.displayHistory(clear:true) }
        case 39: saveSnapshot()
        case 31: reloadTree()
        case 33: openCapture()
        case 34: if !m.busy { switchSource(nil) }
        case 40...48: if !m.busy && m.available.indices.contains(tag-40) { m.plane = m.available[tag-40] }
        case 100...: if bookmarks.indices.contains(tag-100) { m.navigate(bookmarks[tag-100]) }
        default: break
        }
    }
}

extension Explorer {
    func beginAudit(usb:Bool=false) {
        let m = model
        guard !m.busy, m.archive == nil else { NSSound.beep(); return }
        let w = auditLabels[index]
        let targetPlane = usb ? "IOUSB" : m.plane
        let port = NSTextField(frame:NSMakeRect(0,0,290,24))
        port.placeholderString = ["Port label (optional)","Nombre del puerto (opcional)","Nom du port (facultatif)","Nome porta (facoltativo)","Portname (optional)","Nome da porta (opcional)"][index]
        let options = [1,5,10,15,30,60]
        let choice = NSSegmentedControl(labels:options.map { "\($0)" },trackingMode:.selectOne,target:nil,action:nil)
        choice.frame=NSMakeRect(0,0,290,26)
        choice.selectedSegment=1
        let dialog = NSAlert()
        dialog.messageText = (usb ? reportTerms[index][2] : w[0])+" · "+targetPlane
        dialog.informativeText = (usb ? "= USB   + "+historyLabels[index][4]+"   − "+historyLabels[index][3]+"   ~ "+modifiedLabels[index]+"\n" : "")+w[2]+" · 1 Hz · TXT"
        let filename="IOViewExplorer-"+targetPlane+"-"+String(Int(Date().timeIntervalSince1970))+".txt"
        dialog.icon=NSImage(systemSymbolName:usb ? "cable.connector":"timer",accessibilityDescription:nil)
        if usb {
            let guide = [
              "Map a physical port. Connect one device at a time. HS = USB 2.0, SS = SuperSpeed. The TXT lists changes every second, UTC time, port when known, device, location, VID/PID and speed code.",
              "Identifica qué puerto físico corresponde a cada entrada. Conecta un dispositivo cada vez. HS indica USB 2.0 y SS, SuperSpeed. El TXT registra cambios cada segundo con hora UTC, puerto si está disponible, dispositivo, ubicación, VID/PID y código de velocidad.",
              "Testez un port à la fois. HS = USB 2.0, SS = SuperSpeed. Le TXT indique les changements, heure UTC, port si connu, appareil, emplacement, VID/PID et code de vitesse.",
              "Prova una porta alla volta. HS = USB 2.0, SS = SuperSpeed. Il TXT registra eventi, ora UTC, porta se disponibile, dispositivo, posizione, VID/PID e codice velocità.",
              "Jeweils einen Anschluss testen. HS = USB 2.0, SS = SuperSpeed. TXT enthält Ereignisse, UTC, Port falls bekannt, Gerät, Ort, VID/PID und Geschwindigkeitscode.",
              "Teste uma porta de cada vez. HS = USB 2.0, SS = SuperSpeed. O TXT inclui eventos, UTC, porta se disponível, dispositivo, localização, VID/PID e código de velocidade."
            ]
            dialog.informativeText=guide[index]+"\n\n"+filename+"\n=  ·  +  ·  −  ·  ~       "+w[2]+" (min)"
            let group=NSView(frame:NSMakeRect(0,0,290,60))
            choice.setFrameOrigin(NSPoint(x:0,y:32))
            group.addSubview(choice)
            group.addSubview(port)
            dialog.accessoryView=group
        } else { dialog.accessoryView = choice; dialog.informativeText=filename+"\n"+w[2]+" (min) · 1 Hz · TXT" }
        dialog.addButton(withTitle:panelText[index][16])
        dialog.addButton(withTitle:panelText[index][15]).keyEquivalent = "\u{1b}"
        guard dialog.runModal() == .alertFirstButtonReturn else { return }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = filename
        panel.allowedContentTypes=[.plainText]
        panel.prompt=panelText[index][6]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard !m.busy else { NSSound.beep();return }
        if usb { m.plane=targetPlane }
        m.startAudit(url:url,seconds:options[choice.selectedSegment]*60,usb:usb)
        if usb { m.audit?.usbTrace?.label = String(port.stringValue.prefix(100)).components(separatedBy:.controlCharacters).joined(separator:" ") }
    }
}
extension Model {
    func startAudit(url:URL,seconds:Int,usb:Bool=false) {
        guard !busy,archive == nil,audit == nil else { NSSound.beep(); return }
        auditURL = url
        showRemoved = true
        audit = AuditLog(plane:plane,start:Date(),duration:seconds)
        if usb { audit?.usbTrace = USBTrace() }
        remaining = seconds
        explorer.configureTimer()
        let timer = Timer(timeInterval:1,repeats:true) { [weak self] _ in
            guard let self,let a = self.audit else { return }
            self.remaining = max(0,a.duration-Int(Date().timeIntervalSince(a.start)))
            NSApp.mainMenu?.items[4].submenu?.item(withTag:1799)?.title=a.plane+" · TXT · "+String(self.remaining)+" s"
            if self.remaining == 0 { self.stopAudit() }
            else { self.load() }
        }
        auditTimer = timer
        RunLoop.main.add(timer,forMode:.common)
        load()
    }
    func stopAudit() {
        guard audit != nil else { return }
        auditTimer?.invalidate()
        auditTimer = nil
        remaining = 0
        if !busy { load() }
    }
    func auditSample(_ tree:Entry?) {
        guard audit != nil else { return }
        if let tree { audit?.sample(tree.all,at:Date()) }
        else { audit?.failures += 1 }
        guard remaining == 0,let a = audit,let url = auditURL else { return }
        let report = a.report(end:Date(),labels:auditLabels[language])
        audit = nil
        auditURL = nil
        explorer.configureTimer()
        do {
            try report.write(to:url,atomically:true,encoding:.utf8)
            #if !AUDIT_TEST
            NSWorkspace.shared.activateFileViewerSelecting([url])
            #endif
        } catch {
            NSApp.presentError(error)
            let panel = NSSavePanel()
            panel.nameFieldStringValue = url.lastPathComponent
            if panel.runModal() == .OK,let retry = panel.url {
                do { try report.write(to:retry,atomically:true,encoding:.utf8) }
                catch { NSApp.presentError(error) }
            }
        }
    }
}

extension Explorer {
    func saveSnapshot() {
        guard !model.busy,model.audit == nil, model.archive == nil else { NSSound.beep();return }
        let dialog = NSSavePanel()
        dialog.nameFieldStringValue = "IOViewExplorer-"+String(Int(Date().timeIntervalSince1970))+".ioreg"
        dialog.message = ["Includes hardware identifiers.","Incluye identificadores de hardware.","Contient des identifiants matériels.","Include identificatori hardware.","Enthält Hardwarekennungen.","Inclui identificadores de hardware."][index]
        guard dialog.runModal() == .OK,let url = dialog.url else { return }
        model.busy = true
        DispatchQueue.global(qos:.userInitiated).async {
            let result = Result { try SavedStore.capture().write(to:url,options:.atomic) }
            DispatchQueue.main.async {
                self.model.busy = false
                if case .failure(let error) = result { NSApp.presentError(error) }
                else { NSWorkspace.shared.activateFileViewerSelecting([url]) }
            }
        }
    }
}

let exportLabels = ["Export hardware audit…","Exportar auditoría…","Exporter l’audit…","Esporta audit…","Hardwarebericht exportieren…","Exportar auditoria…"]
extension Explorer {
    func hardwarePrompt(privateMode:Bool,protected:Bool)->NSAlert {
        let w=panelText[index],terms=reportTerms[index]
        let alert=NSAlert()
        alert.icon=NSImage(systemSymbolName:protected ? "person.2" : privateMode ? "lock.shield" : "archivebox",accessibilityDescription:nil)
        alert.messageText=protected ? terms[0] : privateMode ? privateLabels[index] : "DSDT · IOReg · PCI"
        let files:String
        if protected {
            files="Audit.txt · Report.html\npcidevices.txt · pcidevices.json\n\n"+terms[3]+" · "+terms[4]
        } else if privateMode {
            files="pcidevices.txt · pcidevices.json\nVID / PID · PCI · Class Code · Subsystem IDs"
        } else {
            let conditional=["If available","Si están disponibles","Si disponibles","Se disponibili","Wenn verfügbar","Se disponíveis"][index]
            files="IOViewExplorer.ioreg · Audit.txt\npcidevices.txt · pcidevices.json\npcidevices.plist · pcidevices.dsl\n\n"+conditional+"\nDSDT.aml · DSDT.dsl · DSDT.dst (DSL)\n\n⚠︎  UUID · MAC · Serial"
        }
        if !privateMode && !protected {
            let include=["Include","Incluir","Inclure","Includi","Hinzufügen","Incluir"][index]
            let check=NSButton(checkboxWithTitle:include+" config.plist (ZIP + "+w[25]+")",target:nil,action:nil)
            check.sizeToFit()
            alert.accessoryView=check
            alert.informativeText="⚠︎ config.plist · UUID · Serial · MLB · ROM\n"
        }
        alert.informativeText+="ZIP + "+w[25]+"\n"+files+"\n\n"+w[17]
        alert.addButton(withTitle:w[16])
        let txt=alert.addButton(withTitle:w[6])
        txt.image=NSImage(systemSymbolName:"square.and.arrow.up",accessibilityDescription:nil)
        txt.imagePosition = .imageLeading
        alert.addButton(withTitle:w[15]).keyEquivalent="\u{1b}"
        return alert
    }
    func exportHardware(privateMode:Bool = false,protected:Bool = false) {
        guard !model.busy,model.audit == nil,model.archive == nil else { NSSound.beep();return }
        let lang=index,words=panelText[index]
        let safe=protected
        let box=hardwarePrompt(privateMode:privateMode,protected:protected)
        let answer=box.runModal()
        guard answer == .alertFirstButtonReturn || answer == .alertSecondButtonReturn else {return}
        let textOnly=answer == .alertSecondButtonReturn
        let config:URL?
        if !textOnly, (box.accessoryView as? NSButton)?.state == .on {
            let panel=NSOpenPanel()
            panel.message="OpenCore · EFI/OC/config.plist · ⚠︎ UUID · Serial · MLB · ROM"
            panel.allowedContentTypes=[.propertyList]
            panel.directoryURL=FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys:nil)?
                .map{$0.appendingPathComponent("EFI/OC")}.first{FileManager.default.fileExists(atPath:$0.appendingPathComponent("config.plist").path)}
            guard panel.runModal() == .OK, let file=panel.url else {return}
            config=file
        } else { config=nil }
        let dialog=NSSavePanel()
        let stem=protected ? "Community" : privateMode ? "PCI" : HardwareAudit.platform
        dialog.nameFieldStringValue="IOViewExplorer-"+stem+"-"+String(Int(Date().timeIntervalSince1970))+(textOnly ? ".txt" : ".zip")
        dialog.allowedContentTypes=textOnly ? [.plainText] : [.zip]
        dialog.prompt=textOnly ? words[6] : words[16]
        dialog.message=textOnly ? words[17] : "ZIP + "+words[25]+" · "+words[17]
        guard dialog.runModal() == .OK,let url=dialog.url else {return}
        guard !model.busy && model.audit == nil else {NSSound.beep();return}
        model.busy = true
        DispatchQueue.global(qos:.userInitiated).async {
            let result = Result { try HardwareAudit.export(to:url,privateMode:privateMode,community:safe ? lang : nil,keepFolder:!textOnly,textOnly:textOnly,config:config) }
            DispatchQueue.main.async {
                self.model.busy = false
                switch result {
                case .failure(let error): NSApp.presentError(error)
                case .success(let status):
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                    if !textOnly && !safe && !privateMode && !status.contains("DSDT.dsl") {
                        let alert = NSAlert()
                        alert.messageText = url.lastPathComponent
                        alert.informativeText = status
                        alert.runModal()
                    }
                }
            }
        }
    }
}

let privateLabels = ["Export limited PCI report…","Exportar PCI sin números de serie…","Exporter PCI sans numéros de série…","Esporta PCI senza numeri di serie…","PCI ohne Seriennummern exportieren…","Exportar PCI sem números de série…"]

extension Explorer {
    func compareFiles() {
        let lang=index, plane=model.plane, t=reportTerms[index]
        func pick(_ step:String) -> URL? {
            let panel=NSOpenPanel()
            panel.message=t[1]+" · "+plane+" · "+step+" (.ioreg)"
            panel.allowsMultipleSelection=false
            return panel.runModal() == .OK ? panel.url : nil
        }
        guard let a=pick(t[6]),let b=pick(t[7]) else { return }
        let panel=NSSavePanel()
        let format=NSAlert()
        format.messageText=t[1]+" · "+plane
        format.informativeText=t[9]
        format.addButton(withTitle:"HTML")
        let txt=format.addButton(withTitle:panelText[lang][6])
        txt.image=NSImage(systemSymbolName:"square.and.arrow.up",accessibilityDescription:nil)
        txt.imagePosition = .imageLeading
        format.addButton(withTitle:panelText[lang][15]).keyEquivalent="\u{1b}"
        let answer=format.runModal()
        guard answer == .alertFirstButtonReturn || answer == .alertSecondButtonReturn else {return}
        let plain=answer == .alertSecondButtonReturn
        panel.allowedContentTypes=plain ? [.plainText] : [.html]
        panel.nameFieldStringValue="IOViewExplorer-Diff"+(plain ? ".txt" : ".html")
        panel.message=t[9]+" · "+plane
        guard panel.runModal() == .OK,let url=panel.url,url != a,url != b else { return }
        DispatchQueue.global(qos:.userInitiated).async {
            do {
                let html=try Report13.compare(a,b,plane:plane,language:lang,plain:plain)
                try html.write(to:url,atomically:true,encoding:.utf8)
                DispatchQueue.main.async { NSWorkspace.shared.activateFileViewerSelecting([url]) }
            } catch { DispatchQueue.main.async { NSApp.presentError(error) } }
        }
    }
}
