![IOViewExplorer](Screenshots/Audits18.svg)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Créé par <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Aide à la programmation · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

**macOS Tahoe 26+ · Intel · Apple Silicon**

**[Télécharger la 2.2.2 · Universal](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Universal.zip)** · [Xcode + Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Source.zip)

## Nouveautés de la version 2.2.2

Le panneau PCIe affiche uniquement les ports racine présents dans IOService sur chaque ordinateur. Les ports occupés sont en vert. Le rapport TXT indique leur état.

Les ports HS et SS apparaissent sur des lignes distinctes, y compris les ports libres. Le compteur et le rapport TXT couvrent les deux groupes.

Consultez les changements de chaque version avant l’installation. L’application mémorise votre choix de téléchargement automatique et le reflète dans le menu.

Dans **Graphismes**, retrouvez le GPU associé à chaque écran, la résolution, la fréquence, la connexion et le framebuffer. Dépliez les détails pour consulter les identifiants PCI et les pilotes. Les résultats VideoToolbox concernent tout le système. Export au format TXT.

Pour passer de 1.x à 2.2.2, installez l’application manuellement une fois. Les mises à jour 2.x utilisent une nouvelle clé de signature Sparkle. Activez la vérification quotidienne dans les réglages ou choisissez **Rechercher des mises à jour…**.

Les entiers s’affichent en hexadécimal. Recherchez 1024 ou 0x400. Un clic droit sur une propriété permet de copier son nom, sa valeur complète ou sa valeur décimale.

**Ports PCIe (RP)** affiche uniquement les ports racine présents dans IOService. Le tableau présente les appareils connectés, leurs modèles, identifiants et chemins.

**Périphériques USB connectés** affiche les ports HS et SS détectés sur deux lignes distinctes. Le vert indique un port occupé et un contour indique un port libre. Le rapport TXT inclut les deux. Les appareils d’un même hub partagent un port en amont.

🌐 **Réseau** · Cliquez sur Ethernet ou Wi-Fi pour afficher les détails. Le canal, le mode PHY et le débit Wi-Fi sont indiqués si disponibles.

![Réseau · Données fictives](Screenshots/network-182.png)

*Données fictives* · [📄 Rapport réseau · TXT](Examples/Network.txt) · [📦 Notes de version](https://github.com/kaoskinkae/IOViewExplorer/releases/tag/v2.2.2)

👁️ **Confidentialité** · Dans Réseau et Bluetooth, l’œil révèle l’adresse MAC jusqu’à la fermeture des détails. Elle reste masquée dans le TXT. Vérifiez les noms et IP avant le partage.

🌳 **Navigation** · Le menu Aller indique comment changer de niveau ou parcourir les éléments du même niveau.

## 🔎 Pourquoi ces audits ?

Suivez un périphérique USB du registre d’E/S au rapport TXT. IOViewExplorer lit via IOKit le même registre que `ioreg`. Pour les disques et les kexts, il utilise aussi `diskutil` et `kmutil`.

### 🟦 Quel port détecte le clavier ?

![USB · HS03](Screenshots/usb-18.png)

**Demo Keyboard → HS03** · `0xAA300000` · [📄 Extrait TXT](Examples/USB.txt)

<details>
<summary><b>Autres exemples · APFS + Kexts</b></summary>

### 🟢 Quel est le disque de démarrage ?

![APFS · disk0](Screenshots/storage-18.png)

**Orion Demo NVMe → disk0** · APFS · [📄 Extrait TXT](Examples/Storage.txt)

### 🟣 Quel kext est chargé ?

![DemoAudio · 2.1.0](Screenshots/kext-18.png)

**DemoAudio → 2.1.0** · `kmutil` · [📄 Extrait TXT](Examples/Kexts.txt)

</details>

Bluetooth distingue les appareils connectés et déconnectés. Son indique en rouge les kexts audio chargés et leurs versions. Cliquez sur une ligne Thunderbolt / USB4 pour les détails.

Vérifiez les mises à jour des kexts sur GitHub. 🟢 À jour · 🔴 Mise à jour disponible · ⚪ Non vérifié ou version locale supérieure. Le lien ouvre la publication de l’auteur, sans installation ni modification de l’EFI.

Stockage affiche une ligne par disque physique avec le format, la capacité totale et l’espace utilisé. Le point vert indique le disque de démarrage de macOS. Un tiret indique une valeur indisponible.

## Audits

Consultez les périphériques USB, écrans et connecteurs framebuffer, réseau, Bluetooth, stockage, son et kexts Hackintosh. Sélectionnez une ligne pour les détails ou exportez la liste avec le bouton TXT.

Utilisez **Recharger l’arborescence (⌘R)** pour actualiser la vue et retracer les lignes. Elles sont aussi redessinées à la restauration ou à la réouverture de la fenêtre.

Découvrez les appareils détectés par macOS, consultez leurs propriétés et repérez les déconnexions.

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

**Audits → USB**

Branchez un appareil USB à la fois. Le fichier TXT indique les changements en UTC et les ports HS ou SS disponibles.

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

Pour passer de 1.x à 2.2.2, installez l’application manuellement une fois. Les mises à jour 2.x utilisent une nouvelle clé de signature Sparkle. Activez la vérification quotidienne dans les réglages ou choisissez **Rechercher des mises à jour…**.

Testée sur Intel. Les tests de la version 2.2.2 sur Apple Silicon restent à faire. Signature locale sans notarisation Apple.

## Repérer un appareil USB

Sélectionnez `IOUSB` et branchez un appareil. Cliquez sur la nouvelle entrée verte à gauche pour lire ses propriétés à droite. Si les objets terminés sont visibles, l’entrée devient rouge à la déconnexion.


## Quel rapport choisir ?

### 1. Rapport complet

**Audits → DSDT · IOReg · PCI**

Confirmez pour enregistrer le ZIP et le dossier. DSDT.aml nécessite ACPI. DSDT.dsl et sa copie texte DSDT.dst nécessitent aussi une décompilation réussie avec iASL.

- `IOViewExplorer.ioreg` · `Audit.txt`
- `pcidevices.txt` · `pcidevices.json` · `pcidevices.plist` · `pcidevices.dsl`

### 2. Journal des déconnexions

**Audits → Audit minuté** · 1–60 min · TXT · UTC

> **Vérifiez les fichiers avant de les partager. Le ZIP complet peut contenir des numéros de série et des identifiants privés.**

[![Voir le tutoriel d’audit matériel](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Voir le tutoriel d’audit matériel](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Participer aux tests USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

**Xcode 26** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

© 2026 kaoskinkae


## 💙 Merci à la communauté Hackintosh

J’ai partagé des idées avec les deux projets. Merci à [Hackintool](https://github.com/benbaker76/Hackintool) pour son approche de l’analyse USB et PCI et à [About This Hack](https://github.com/2009-Nissan-Cube/About-This-Hack) pour la clarté de ses fiches.

**Nous évoluons en permanence.**  
[💬 Partager un test ou une idée](https://github.com/kaoskinkae/IOViewExplorer/issues/new) · kaoskinkae · Hackintosh España
