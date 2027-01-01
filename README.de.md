![IOViewExplorer](Screenshots/Audits18.svg)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Entwickelt von <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Programmierhilfe · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

**macOS Tahoe 26+ · Intel · Apple Silicon**

**[2.2.2 herunterladen · Universal](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Universal.zip)** · [Xcode + Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Source.zip)

## Neu in Version 2.2.2

Die PCIe-Ansicht zeigt nur die in IOService vorhandenen Root-Ports des jeweiligen Rechners. Belegte Ports sind grün. Der TXT-Bericht enthält den Status jedes Ports.

HS- und SS-Anschlüsse erscheinen in getrennten Zeilen, auch wenn sie frei sind. Zähler und TXT-Bericht berücksichtigen beide Gruppen.

Lies vor der Installation, was sich in jeder Version geändert hat. Die App speichert deine Einstellung für automatische Downloads und aktualisiert das Menü.

Unter **Grafikkarten** sehen Sie die GPU für jedes Display, Auflösung, Bildfrequenz, Anschluss und Framebuffer. Die Details enthalten PCI-IDs und Treiber. Die VideoToolbox-Prüfung gilt für das gesamte System. Export als TXT möglich.

Installiere 2.2.2 beim Wechsel von 1.x einmal manuell. Updates für 2.x verwenden einen neuen Sparkle-Signaturschlüssel. Aktiviere die tägliche Prüfung in den Einstellungen oder wähle **Nach Updates suchen…**.

Ganze Zahlen erscheinen hexadezimal. Suche nach 1024 oder 0x400. Ein Rechtsklick kopiert den Namen, den vollständigen Wert oder die Dezimaldarstellung über das Kontextmenü.

**PCIe-Ports (RP)** zeigt nur die in IOService vorhandenen Root-Ports. Die Tabelle enthält angeschlossene Geräte, Modelle, Kennungen und Pfade.

**Verbundene USB-Geräte** zeigt die erkannten HS- und SS-Anschlüsse in getrennten Zeilen. Grün bedeutet belegt, ein Rahmen kennzeichnet freie Anschlüsse. Der TXT-Bericht enthält beide. Geräte am selben Hub teilen sich einen Anschluss.

🌐 **Netzwerk** · Klicke auf Ethernet oder WLAN für Details. Bei WLAN siehst du Kanal, PHY-Modus und Übertragungsrate, sofern verfügbar.

![Netzwerk · Beispieldaten](Screenshots/network-182.png)

*Beispieldaten* · [📄 Netzwerkbericht · TXT](Examples/Network.txt) · [📦 Versionshinweise](https://github.com/kaoskinkae/IOViewExplorer/releases/tag/v2.2.2)

👁️ **Datenschutz** · Das Auge zeigt die MAC-Adresse in Netzwerk und Bluetooth bis zum Schließen der Details. Im TXT bleibt sie verborgen. Prüfe Namen und IP-Adressen vor dem Teilen.

🌳 **Navigation** · Das Menü „Gehe zu“ beschreibt den Wechsel zwischen Ebenen und Einträgen derselben Ebene.

## 🔎 Warum Hardwareprüfungen?

Verfolge ein USB-Gerät vom I/O-Register bis zum TXT-Bericht. IOViewExplorer liest über IOKit dasselbe Register wie `ioreg`. Für Laufwerke und Kexts nutzt die App auch `diskutil` und `kmutil`.

### 🟦 Welcher Port erkennt die Tastatur?

![USB · HS03](Screenshots/usb-18.png)

**Demo Keyboard → HS03** · `0xAA300000` · [📄 TXT-Auszug](Examples/USB.txt)

<details>
<summary><b>Weitere Beispiele · APFS + Kexts</b></summary>

### 🟢 Von welchem Laufwerk startet macOS?

![APFS · disk0](Screenshots/storage-18.png)

**Orion Demo NVMe → disk0** · APFS · [📄 TXT-Auszug](Examples/Storage.txt)

### 🟣 Welcher Kext wurde geladen?

![DemoAudio · 2.1.0](Screenshots/kext-18.png)

**DemoAudio → 2.1.0** · `kmutil` · [📄 TXT-Auszug](Examples/Kexts.txt)

</details>

Bluetooth unterscheidet verbundene und getrennte Geräte. Ton zeigt geladene Audio-Kexts mit Version in Rot. Klicke für Details auf einen Thunderbolt- oder USB4-Eintrag.

Prüfe Kext-Updates auf GitHub. 🟢 Aktuell · 🔴 Update verfügbar · ⚪ Ungeprüft oder lokal neuer. Downloads öffnet die Veröffentlichung des Autors. Die App installiert keine Kexts und ändert die EFI nicht.

Der Speicherbereich zeigt pro physischem Laufwerk Format, Gesamtkapazität und belegten Platz. Der grüne Punkt markiert das macOS-Startlaufwerk. Ein Strich steht für einen unbekannten Wert.

## Prüfungen

Wähle USB-Geräte, Monitore und Framebuffer, Netzwerk, Bluetooth, Speicher, Ton oder Hackintosh-Kexts. Wähle eine Zeile für Details. Das TXT-Symbol exportiert die Liste.

Mit **Baum neu laden (⌘R)** aktualisierst du den Baum und zeichnest die Linien neu. Beim Wiederherstellen oder erneuten Öffnen des Fensters werden sie automatisch neu gezeichnet.

Prüfe, welche Geräte macOS erkennt, welche Eigenschaften sie haben und wann die Verbindung getrennt wird.

Die Statusleiste zählt neue (+), getrennte (−) und geänderte (~) Einträge auch in eingeklappten Zweigen. Gerätesymbole lassen sich unter Einstellungen → Ansicht aktivieren. Die Bilder zeigen Beispieldaten.

![IOViewExplorer 1.5.1 ☀](Screenshots/Claro.png)

![IOViewExplorer 1.5.1 ☾](Screenshots/Oscuro.png)

## Warum IOViewExplorer entstand

Apples IORegistryExplorer 3.0.2 (14) stürzte auf meinem Intel-Rechner mit macOS Tahoe 26.7.4 ab. Ich meldete den Absturz an Apple. Als ich keine Antwort erhielt, entschied ich mich, IOViewExplorer zu entwickeln.

Ich wollte die vertraute Baumansicht behalten und Änderungen beim Trennen eines Geräts sehen.

**[Verbesserung vorschlagen](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=idea.md) · [Fehler melden](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=bug.md)**

Bitte App-Version, macOS, Prozessor und Schritte angeben. Keine persönlichen Daten oder vollständigen Abbilder hochladen.

## Neu in 1.4

Die kompakte Symbolleiste lässt mehr Platz für Geräte. Die Kreispfeile neben der Version suchen nach App-Updates. Blau steht für tägliche Prüfungen, Grau für manuelle.

## Registrierung und Prüfberichte

**Prüfungen → USB**

Schließe jeweils ein USB-Gerät an. Der TXT-Bericht enthält die UTC-Zeit und verfügbare HS- oder SS-Ports.

Baum und Gesamtliste lassen sich nach Registrierungs-ID sortieren. Die Startzeiten der Treiber sind daraus nicht ersichtlich.

## Farben im Baum

| | Status | Seit der letzten Abfrage |
|---|---|---|
| 🔴 **Rot** | **Getrennt** | Der Zweig und seine letzten Eigenschaften bleiben im Verlauf. |
| 🟢 **Grün** | **Neu** | Ein neuer Eintrag wurde erkannt. |
| 🟠 **Orange** | **Geändert** | Der Eintrag ist aktiv. Prüfe die hervorgehobenen Eigenschaften. |
| ⚪ **Standard** | **Aktiv** | Keine Änderung erkannt. Die Textfarbe folgt dem Design. |

## Installation

Lade die Universal-ZIP-Datei für Intel oder Apple Silicon herunter. Beende die alte Version, entpacke die Datei und verschiebe die App in den Ordner Programme.

Installiere 2.2.2 beim Wechsel von 1.x einmal manuell. Updates für 2.x verwenden einen neuen Sparkle-Signaturschlüssel. Aktiviere die tägliche Prüfung in den Einstellungen oder wähle **Nach Updates suchen…**.

Auf Intel getestet. Tests der 2.2.2 auf Apple Silicon stehen aus. Die App ist lokal signiert und nicht von Apple notarisiert.

## USB-Gerät finden

Wähle `IOUSB` und schließe ein Gerät an. Klicke links auf den grünen Eintrag, um rechts die Eigenschaften zu sehen. Wenn beendete Objekte sichtbar sind, wird der Eintrag beim Trennen rot.


## Welcher Bericht passt?

### 1. Vollständiger Bericht

**Prüfungen → DSDT · IOReg · PCI**

Bestätige, um ZIP und Ordner zu speichern. DSDT.aml erfordert ACPI. DSDT.dsl und die Textkopie DSDT.dst erfordern auch eine erfolgreiche Dekompilierung mit iASL.

- `IOViewExplorer.ioreg` · `Audit.txt`
- `pcidevices.txt` · `pcidevices.json` · `pcidevices.plist` · `pcidevices.dsl`

### 2. Getrennte Verbindungen

**Prüfungen → Zeitprüfung** · 1–60 min · TXT · UTC

> **Prüfe die Dateien vor der Weitergabe. Das vollständige Archiv kann Seriennummern und private Kennungen enthalten.**

[![Video zur Hardwareprüfung ansehen](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Video zur Hardwareprüfung ansehen](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Bei USB-Tests helfen](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

**Xcode 26** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

© 2026 kaoskinkae


## 💙 Danke an die Hackintosh-Community

Ich habe Ideen mit beiden Projekten geteilt. Danke an [Hackintool](https://github.com/benbaker76/Hackintool) für die Anregungen zur USB- und PCI-Analyse und an [About This Hack](https://github.com/2009-Nissan-Cube/About-This-Hack) für die übersichtlichen Geräteinformationen.

**Wir entwickeln uns ständig weiter.**  
[💬 Tests und Vorschläge teilen](https://github.com/kaoskinkae/IOViewExplorer/issues/new) · kaoskinkae · Hackintosh España
