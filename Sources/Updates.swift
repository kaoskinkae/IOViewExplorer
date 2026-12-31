let updateTitles = [
"Check for updates…|Check daily|Up to date|New version|Open releases",
"Buscar actualizaciones…|Buscar cada día|Estás al día|Nueva versión|Ver versiones",
"Rechercher des mises à jour…|Vérifier chaque jour|À jour|Nouvelle version|Voir les versions",
"Cerca aggiornamenti…|Controlla ogni giorno|Aggiornato|Nuova versione|Vedi versioni",
"Nach Updates suchen…|Täglich prüfen|Aktuell|Neue Version|Versionen anzeigen",
"Buscar atualizações…|Verificar diariamente|Atualizado|Nova versão|Ver versões"
].map { $0.components(separatedBy:"|") }
import AppKit
import Sparkle
let downloadTitles = ["Download updates automatically","Descargar actualizaciones automáticamente","Télécharger automatiquement les mises à jour","Scarica automaticamente gli aggiornamenti","Updates automatisch laden","Baixar atualizações automaticamente"]
extension Explorer {
    func checkAppVersion() {
        guard updatesStarted, updateController.updater.canCheckForUpdates else { return }
        updateController.checkForUpdates(nil)
    }

    func setupUpdates() {
        let prefs = UserDefaults.standard
        let updater = updateController.updater
        // Previous builds also stored the menu choices under app-specific keys.
        // Leave Sparkle’s own preferences intact when upgrading from 2.1.
        if !updatesStarted {
            if prefs.object(forKey:"SUAutomaticallyUpdate") == nil && prefs.bool(forKey:"downloadUpdates") {
                updater.automaticallyDownloadsUpdates = true
            }
            if updater.automaticallyDownloadsUpdates { prefs.set(true,forKey:"dailyUpdates") }
            updater.automaticallyChecksForUpdates = prefs.bool(forKey:"dailyUpdates")
            downloadObservation = updater.observe(\.automaticallyDownloadsUpdates,options:[.new]) { [weak self] _,_ in
                DispatchQueue.main.async {
                    guard let self else {return}
                    let current = self.updateController.updater
                    if current.automaticallyDownloadsUpdates && !current.automaticallyChecksForUpdates {
                        current.automaticallyChecksForUpdates = true
                    }
                    UserDefaults.standard.set(current.automaticallyChecksForUpdates,forKey:"dailyUpdates")
                    self.rebuild()
                }
            }
            updateController.startUpdater()
            updatesStarted = true
            rebuild()
        }
    }
}
