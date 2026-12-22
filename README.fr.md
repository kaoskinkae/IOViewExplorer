![IOViewExplorer](Screenshots/Header.png)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Créé par <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Aide à la programmation · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

# IOViewExplorer 1.5.1

Utilisez **Recharger l’arborescence (⌘R)** pour actualiser la vue et retracer les lignes. Elles sont aussi redessinées à la restauration ou à la réouverture de la fenêtre.

Découvrez les appareils détectés par macOS, consultez leurs propriétés et repérez les déconnexions.

**macOS Tahoe 26+ · Intel · Apple Silicon (M1)**

**[Télécharger la 1.5.1 · Universal](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.5.1/IOViewExplorer-1.5.1-Universal.zip)** · [Xcode + Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.5.1/IOViewExplorer-1.5.1-Source.zip)

La barre d’état compte les entrées ajoutées (+), déconnectées (−) et modifiées (~), même dans les branches repliées. Activez les icônes dans Réglages → Affichage. Les captures utilisent des données fictives.

![IOViewExplorer 1.5.1 ☀](Screenshots/Claro.png)

![IOViewExplorer 1.5.1 ☾](Screenshots/Oscuro.png)

## Pourquoi j’ai créé IOViewExplorer

IORegistryExplorer 3.0.2 (14) d’Apple a quitté inopinément sur mon ordinateur Intel sous macOS Tahoe 26.7.4. J’ai signalé le problème à Apple. Sans réponse, j’ai décidé de créer IOViewExplorer.

Je voulais conserver l’arborescence et repérer les changements au débranchement d’un appareil.

**[Proposer une amélioration](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=idea.md) · [Signaler un problème](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=bug.md)**

Indiquez les versions de l’application et de macOS, le processeur et les étapes. Gardez les données personnelles et les copies du registre privées.

## Nouveautés 1.4

La barre compacte laisse plus de place aux appareils. Cliquez sur les flèches circulaires près de la version pour rechercher les mises à jour. Le bleu indique une recherche quotidienne et le gris une recherche manuelle.

## Registre et audits

Les propriétés restent visibles pendant l’actualisation. Comparez deux captures dans Fichier et consultez le rapport HTML privé. L’audit USB enregistre les connexions et déconnexions. Le ZIP protégé exclut les captures, les tables ACPI et les identifiants personnels. Vérifiez le contenu avant de le partager.

L’arbre numéroté et la liste globale suivent les identifiants du registre. Ils ne donnent pas l’heure de démarrage des pilotes.

## Couleurs de l’arbre

| | État | Depuis la dernière lecture |
|---|---|---|
| 🔴 **Rouge** | **Déconnecté** | La branche et ses dernières propriétés restent dans l’historique. |
| 🟢 **Vert** | **Ajouté** | Une nouvelle entrée est apparue. |
| 🟠 **Orange** | **Modifié** | L’entrée reste active. Vérifiez les propriétés surlignées. |
| ⚪ **Normal** | **Actif** | Aucun changement détecté. La couleur dépend du thème. |

## Installation

Téléchargez le ZIP Universal pour Intel ou Apple Silicon. Quittez la version précédente, décompressez le fichier et placez l’application dans Applications.

Avec la version 1.0, installez la nouvelle version manuellement. Avec la 1.1 / 1.2 / 1.3 / 1.4, choisissez **IOViewExplorer → Rechercher des mises à jour…**.

Les tests ont été réalisés sur Intel. Un utilisateur confirme que l’application fonctionne sur son Mac M1. Apple n’a pas notarié l’application. macOS peut bloquer son ouverture.

## Repérer un appareil USB

Sélectionnez `IOUSB` et branchez un appareil. Cliquez sur la nouvelle entrée verte à gauche pour lire ses propriétés à droite. Si les objets terminés sont visibles, l’entrée devient rouge à la déconnexion.


## Quel rapport choisir ?

### 1. Rapport complet

Dans le registre en direct, faites un clic droit sur un appareil et choisissez **Exporter l’audit…**. Le ZIP contient un résumé, un instantané du registre et la liste des périphériques PCI de tout le Mac.

### 2. Liste PCI uniquement

Choisissez **Exporter PCI sans numéros de série…** pour obtenir deux fichiers, TXT et JSON.

### 3. Journal des déconnexions

Dans **Registre → Audit minuté**, choisissez une durée de 1 à 60 minutes et un emplacement pour le fichier TXT. Le TXT ne contient que les entrées disparues. Consultez l’historique pour voir les ajouts et les modifications.

> **Vérifiez les fichiers avant de les partager. Le ZIP complet peut contenir des numéros de série et des identifiants privés.**

[![Voir le tutoriel d’audit matériel](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Voir le tutoriel d’audit matériel](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Participer aux tests USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

**Xcode 26** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

© 2026 kaoskinkae
