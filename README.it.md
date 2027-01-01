![IOViewExplorer](Screenshots/Audits18.svg)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Creato da <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Assistenza alla programmazione · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

**macOS Tahoe 26+ · Intel · Apple Silicon**

**[Scarica la 2.2.2 · Universal](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Universal.zip)** · [Xcode + Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Source.zip)

## Novità della versione 2.2.2

Il pannello PCIe mostra solo le porte radice presenti in IOService su ciascun computer. Le porte occupate sono verdi. Il rapporto TXT indica lo stato di ogni porta.

Le porte HS e SS appaiono su righe separate, comprese quelle libere. Il conteggio e il rapporto TXT includono entrambi i gruppi.

Leggi le novità di ogni versione prima di installare l’aggiornamento. L’app ricorda la scelta per il download automatico e aggiorna il menu.

Apri **Grafica** per vedere la GPU di ogni monitor, risoluzione, frequenza, collegamento e framebuffer. Espandi i dettagli per gli ID PCI e i driver. Le verifiche VideoToolbox riguardano il sistema intero. Esporta il rapporto in TXT.

Per passare da 1.x a 2.2.2, installa manualmente l’app una volta. Gli aggiornamenti 2.x usano una nuova chiave di firma Sparkle. Attiva il controllo giornaliero nelle impostazioni o scegli **Cerca aggiornamenti…**.

I numeri interi appaiono in esadecimale. Cerca 1024 oppure 0x400. Fai clic destro su una proprietà per copiarne il nome, il valore completo o il valore decimale.

**Porte PCIe (RP)** mostra solo le porte radice presenti in IOService. La tabella elenca dispositivi collegati, modelli, identificativi e percorsi.

**Dispositivi USB collegati** mostra le porte HS e SS rilevate su righe separate. Il verde indica una porta occupata, il contorno una porta libera. Il rapporto TXT include entrambe. I dispositivi dello stesso hub condividono la porta a monte.

🌐 **Rete** · Fai clic su Ethernet o Wi-Fi per i dettagli. Per il Wi-Fi puoi vedere canale, modalità PHY e velocità di trasmissione se disponibili.

![Rete · Dati di esempio](Screenshots/network-182.png)

*Dati di esempio* · [📄 Rapporto di rete · TXT](Examples/Network.txt) · [📦 Note di rilascio](https://github.com/kaoskinkae/IOViewExplorer/releases/tag/v2.2.2)

👁️ **Privacy** · In Rete e Bluetooth, l’occhio rivela il MAC finché non chiudi i dettagli. Resta nascosto nel TXT. Controlla nomi e IP prima di condividere.

🌳 **Navigazione** · Il menu Vai indica come cambiare livello o spostarsi tra elementi dello stesso livello.

## 🔎 Perché le verifiche?

Segui un dispositivo USB dal registro I/O al rapporto TXT. IOViewExplorer legge tramite IOKit lo stesso registro di `ioreg`. Per dischi e kext usa anche `diskutil` e `kmutil`.

### 🟦 Quale porta rileva la tastiera?

![USB · HS03](Screenshots/usb-18.png)

**Demo Keyboard → HS03** · `0xAA300000` · [📄 Estratto TXT](Examples/USB.txt)

<details>
<summary><b>Altri esempi · APFS + Kexts</b></summary>

### 🟢 Da quale disco si avvia macOS?

![APFS · disk0](Screenshots/storage-18.png)

**Orion Demo NVMe → disk0** · APFS · [📄 Estratto TXT](Examples/Storage.txt)

### 🟣 Quale kext è caricato?

![DemoAudio · 2.1.0](Screenshots/kext-18.png)

**DemoAudio → 2.1.0** · `kmutil` · [📄 Estratto TXT](Examples/Kexts.txt)

</details>

Bluetooth distingue i dispositivi connessi e disconnessi. Audio evidenzia in rosso i kext caricati e le versioni. Fai clic su una riga Thunderbolt / USB4 per i dettagli.

Cerca gli aggiornamenti dei kext su GitHub. 🟢 Aggiornato · 🔴 Aggiornamento disponibile · ⚪ Non verificato o versione locale superiore. Download apre la pagina dell’autore senza installare kext o modificare la EFI.

Archiviazione mostra una riga per disco fisico con formato, capacità totale e spazio occupato. Il punto verde indica il disco di avvio di macOS. Un trattino indica un dato non disponibile.

## Verifiche

Consulta USB, monitor e connettori framebuffer, rete, Bluetooth, archiviazione, audio e kext Hackintosh. Seleziona una riga per i dettagli o esporta la lista con il pulsante TXT.

Usa **Ricarica albero (⌘R)** per aggiornare la vista e ridisegnare le linee. Le linee vengono ridisegnate anche quando ripristini o riapri la finestra.

Scopri quali dispositivi rileva macOS, consulta le proprietà e verifica quando si disconnettono.

La barra di stato conta le voci nuove (+), disconnesse (−) e modificate (~) anche nei rami chiusi. Attiva le icone in Impostazioni → Vista. Le immagini mostrano dati di esempio.

![IOViewExplorer 1.5.1 ☀](Screenshots/Claro.png)

![IOViewExplorer 1.5.1 ☾](Screenshots/Oscuro.png)

## Perché ho creato IOViewExplorer

IORegistryExplorer 3.0.2 (14) di Apple si è chiuso inaspettatamente sul mio sistema Intel con macOS Tahoe 26.7.4. Ho segnalato il problema ad Apple. Non avendo ricevuto risposta, ho deciso di creare IOViewExplorer.

Volevo mantenere la vista ad albero e vedere cosa cambiava scollegando un dispositivo.

**[Suggerisci una modifica](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=idea.md) · [Segnala un errore](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=bug.md)**

Indica versione dell’app, macOS, processore e passaggi. Evita dati personali e copie complete del registro.

## Novità 1.4

La barra compatta lascia più spazio ai dispositivi. Le frecce circolari accanto alla versione cercano aggiornamenti. Il blu indica il controllo quotidiano e il grigio quello manuale.

## Registro e verifiche

**Verifiche → USB**

Collega un dispositivo USB alla volta. Il TXT registra eventi in UTC e porte HS o SS quando disponibili.

L’albero numerato e l’elenco globale seguono gli ID del registro. Non indicano quando si avviano i driver.

## Colori dell’albero

| | Stato | Dall’ultima lettura |
|---|---|---|
| 🔴 **Rosso** | **Disconnesso** | Il ramo e le ultime proprietà restano nella cronologia. |
| 🟢 **Verde** | **Nuovo** | È comparsa una nuova voce. |
| 🟠 **Arancione** | **Modificato** | La voce è attiva. Controlla le proprietà evidenziate. |
| ⚪ **Normale** | **Attivo** | Nessuna modifica rilevata. Il colore segue il tema. |

## Installazione

Scarica lo ZIP Universal per Intel o Apple Silicon. Chiudi la versione precedente, decomprimi il file e sposta l’app in Applicazioni.

Per passare da 1.x a 2.2.2, installa manualmente l’app una volta. Gli aggiornamenti 2.x usano una nuova chiave di firma Sparkle. Attiva il controllo giornaliero nelle impostazioni o scegli **Cerca aggiornamenti…**.

Testata su Intel. La versione 2.2.2 deve ancora essere provata su Apple Silicon. Firma locale senza notarizzazione Apple.

## Come trovare un dispositivo USB

Seleziona `IOUSB` e collega un dispositivo. Fai clic sulla voce verde a sinistra per leggerne le proprietà a destra. Se visualizzi gli oggetti terminati, la voce diventa rossa quando scolleghi il dispositivo.


## Quale rapporto scegliere?

### 1. Rapporto completo

**Verifiche → DSDT · IOReg · PCI**

Conferma per salvare lo ZIP e la cartella. DSDT.aml richiede ACPI. DSDT.dsl e la copia testuale DSDT.dst richiedono anche la decompilazione con iASL.

- `IOViewExplorer.ioreg` · `Audit.txt`
- `pcidevices.txt` · `pcidevices.json` · `pcidevices.plist` · `pcidevices.dsl`

### 2. Registro delle disconnessioni

**Verifiche → Audit a tempo** · 1–60 min · TXT · UTC

> **Controlla i file prima di condividerli. Lo ZIP completo può contenere numeri di serie e identificatori privati.**

[![Guarda il tutorial di audit hardware](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Guarda il tutorial di audit hardware](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Partecipa ai test USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

**Xcode 26** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

© 2026 kaoskinkae


## 💙 Grazie alla comunità Hackintosh

Ho condiviso idee con entrambi i progetti. Grazie a [Hackintool](https://github.com/benbaker76/Hackintool) per l’analisi USB e PCI e ad [About This Hack](https://github.com/2009-Nissan-Cube/About-This-Hack) per la chiarezza delle schede dei dispositivi.

**Siamo in continua evoluzione.**  
[💬 Condividi una prova o un suggerimento](https://github.com/kaoskinkae/IOViewExplorer/issues/new) · kaoskinkae · Hackintosh España
