import AppKit
struct ReleaseInfo:Decodable {
    let tag_name:String
    let prerelease:Bool
    let draft:Bool
    var rank:[Int]? {
        let parts = tag_name.drop(while: { $0 == "v" }).split(separator:"-",maxSplits:1)
        guard let version = parts.first else { return nil }
        let elements = version.split(separator:".")
        var numbers = elements.compactMap { Int($0) }
        guard numbers.count == elements.count,(2...3).contains(numbers.count) else { return nil }
        if numbers.count == 2 { numbers.append(0) }
        numbers.append(prerelease ? 0 : 1)
        return numbers
    }
}
let updateTitles = [
"Check for updates…|Check daily (including betas)|Up to date|New version|Open releases",
"Buscar actualizaciones…|Buscar cada día (incluye betas)|Estás al día|Nueva versión|Ver versiones",
"Rechercher des mises à jour…|Vérifier chaque jour (bêtas incluses)|À jour|Nouvelle version|Voir les versions",
"Cerca aggiornamenti…|Controlla ogni giorno (beta incluse)|Aggiornato|Nuova versione|Vedi versioni",
"Nach Updates suchen…|Täglich prüfen (inkl. Betas)|Aktuell|Neue Version|Versionen anzeigen",
"Buscar atualizações…|Verificar diariamente (inclui betas)|Atualizado|Nova versão|Ver versões"
].map { $0.components(separatedBy:"|") }
extension Explorer {
    func setupUpdates() {
        updatesTimer?.invalidate()
        guard UserDefaults.standard.bool(forKey:"dailyUpdates") else { return }
        checkRelease(manual:false)
        updatesTimer = Timer.scheduledTimer(withTimeInterval:3600,repeats:true) { [weak self] _ in self?.checkRelease(manual:false) }
    }
    func checkRelease(manual:Bool) {
        let prefs = UserDefaults.standard
        guard !checking,manual || Date().timeIntervalSince1970-prefs.double(forKey:"lastReleaseCheck") >= 86400 else { return }
        checking = true
        let url = URL(string:"https://api.github.com/repos/kaoskinkae/IOViewExplorer/releases")!
        URLSession.shared.dataTask(with:url) { data,response,_ in
            let releases = try? JSONDecoder().decode([ReleaseInfo].self,from:data ?? Data())
            let candidate = releases?.filter { !$0.draft && $0.rank != nil }.max { $0.rank!.lexicographicallyPrecedes($1.rank!) }
            DispatchQueue.main.async {
                self.checking = false
                let texts = updateTitles[self.index]
                let panel = NSAlert()
                if (response as? HTTPURLResponse)?.statusCode == 200,let candidate,let rank = candidate.rank,
                   let current = ReleaseInfo(tag_name:appVersion,prerelease:false,draft:false).rank {
                    prefs.set(Date().timeIntervalSince1970,forKey:"lastReleaseCheck")
                    let newer = current.lexicographicallyPrecedes(rank)
                    if !manual && (!newer || !prefs.bool(forKey:"dailyUpdates")) { return }
                    panel.messageText = newer ? texts[3]+" · "+candidate.tag_name : texts[2]+" · "+appVersion
                } else {
                    if !manual { return }
                    panel.messageText = labels[self.index][5]+" · GitHub"
                }
                panel.addButton(withTitle:"OK")
                panel.addButton(withTitle:texts[4])
                if panel.runModal() == .alertSecondButtonReturn {
                    NSWorkspace.shared.open(URL(string:"https://github.com/kaoskinkae/IOViewExplorer/releases")!)
                }
            }
        }.resume()
    }
}
