![IOViewExplorer](Screenshots/Header.png)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Creato da <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Assistenza alla programmazione · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

# IOViewExplorer 1.5.1

Usa **Ricarica albero (⌘R)** per aggiornare la vista e ridisegnare le linee. Le linee vengono ridisegnate anche quando ripristini o riapri la finestra.

Scopri quali dispositivi rileva macOS, consulta le proprietà e verifica quando si disconnettono.

**macOS Tahoe 26+ · Intel · Apple Silicon (M1)**

**[Scarica la 1.5.1 · Universal](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.5.1/IOViewExplorer-1.5.1-Universal.zip)** · [Xcode + Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.5.1/IOViewExplorer-1.5.1-Source.zip)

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

Le proprietà restano visibili durante gli aggiornamenti. Confronta due istantanee dal menu File e consulta il rapporto HTML privato. L’audit USB registra connessioni e disconnessioni. Lo ZIP protetto esclude istantanee, tabelle ACPI e identificatori personali. Controlla i dati prima di condividerli.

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

Se usi la versione 1.0, installa la nuova versione manualmente. Con la 1.1 / 1.2 / 1.3 / 1.4 scegli **IOViewExplorer → Cerca aggiornamenti…**.

I test sono stati eseguiti su Intel. Un utente conferma il funzionamento su Mac M1. Apple non ha autenticato l’app e macOS potrebbe bloccarne l’apertura.

## Come trovare un dispositivo USB

Seleziona `IOUSB` e collega un dispositivo. Fai clic sulla voce verde a sinistra per leggerne le proprietà a destra. Se visualizzi gli oggetti terminati, la voce diventa rossa quando scolleghi il dispositivo.


## Quale rapporto scegliere?

### 1. Rapporto completo

Nel registro in tempo reale, fai clic destro su un dispositivo e scegli **Esporta audit…**. Lo ZIP contiene un riepilogo, una copia del registro e l’elenco dei dispositivi PCI di tutto il Mac.

### 2. Solo dispositivi PCI

Scegli **Esporta PCI senza numeri di serie…** per ottenere due file, TXT e JSON.

### 3. Registro delle disconnessioni

Scegli **Audit a tempo** nel menu Registro. Imposta una durata da 1 a 60 minuti e scegli dove salvare il file TXT. Il TXT elenca solo le voci scomparse. Consulta la cronologia per vedere le aggiunte e le modifiche.

> **Controlla i file prima di condividerli. Lo ZIP completo può contenere numeri di serie e identificatori privati.**

[![Guarda il tutorial di audit hardware](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Guarda il tutorial di audit hardware](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Partecipa ai test USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

**Xcode 26** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

© 2026 kaoskinkae
