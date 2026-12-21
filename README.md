![IOViewExplorer 1.2 by kaoskinkae](Screenshots/Header.png)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Created by <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Coding assistance · <strong>Codex</strong></p>

**🇬🇧 English** · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

# IOViewExplorer 1.2

## Tree colors

| | State | What happened since the last refresh? |
|---|---|---|
| 🔴 **Red** | **Disconnected** | The entry disappeared. Its branch and last properties remain in history. |
| 🟢 **Green** | **Added** | A new entry appeared in the registry. |
| 🟠 **Orange** | **Modified** | The entry is still present. Check the highlighted properties. |
| ⚪ **Default** | **Active** | No change detected. Text follows the light or dark theme. |

[![Watch the hardware audit tutorial](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Watch the hardware audit tutorial](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

From 1.1, choose **IOViewExplorer → Check for updates…**.

Install 1.2 manually from 1.0. Sparkle offers daily checks and optional automatic downloads. The limited PCI export includes TXT and JSON without serial numbers, IORegistry snapshots or DSDT.

**Xcode** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

[Hackintosh community · Help test USB tracking](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

Explore the live macOS I/O Registry and inspect saved `.ioreg` snapshots in a read-only viewer.

[![Download 1.2 Universal](Screenshots/Download-en.svg)](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.2/IOViewExplorer-1.2-Universal.zip)

[Xcode project and Swift source](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.2/IOViewExplorer-1.2-Source.zip) · [Compare with IORegistryExplorer](COMPARISON.md) · [Changelog](CHANGELOG.md) · [Report a bug](https://github.com/kaoskinkae/IOViewExplorer/issues/new)

**SwiftUI + IOKit** · macOS Tahoe 26+ · Intel + Apple Silicon (Universal) · English, Spanish, French, German, Italian and Portuguese

## Export a hardware audit · ZIP

1. Open the **live registry**. If viewing a file, choose **File → Return to live registry**.
2. Right-click any device and choose **Export hardware audit…**, also available under **File**. The report covers the whole Mac regardless of the selected branch. Finish any timed audit first.
3. Choose a destination. Finder reveals the ZIP, named for the processor when available, such as Intel or Apple-M1-Pro-ARM64.

| File | Contents |
|---|---|
| Audit.txt | CPU, macOS version, PCI count and DSDT availability |
| IOViewExplorer.ioreg | Live registry planes |
| pcidevices.txt, .json, .plist and .dsl | PCI inventory, inferred paths, properties and a reference SSDT |
| DSDT.aml | Binary table when exposed by firmware |
| DSDT.dsl and DSDT.dst | iASL disassembly and an identical text copy |

**Privacy.** The ZIP can contain serial numbers, UUIDs and other identifiers. Keep it private and share only redacted excerpts.

Apple Silicon normally has no DSDT. Disassembly requires an existing iASL from MaciASL, Hackintool or Homebrew. PCI names depend on a local pci.ids database. Check inferred paths and existing methods before using PCI examples in an EFI. Exporting does not modify your system configuration.

## Timed audit · TXT

🔴 Removed entries retain their branch and last properties. 🟢 New entries appear in green. 🟠 Changed properties are highlighted for one refresh. Unchanged entries return to their normal color.

**Registry → Timed audit** samples the selected plane about once a second for 1 to 60 minutes. Choose a TXT destination before starting. The report lists removals, UTC detection times and observed durations. Export the general history separately for additions and property changes. Brief events between samples can be missed.

**File → Save snapshot** (⌘S) exports live planes. Snapshots can contain private identifiers.

![USB controller selected in the IOService tree](Screenshots/Explorer.png)

The USB controller in this example has ten immediate children. The left pane shows where it sits below the PCI bus. The right pane lists the selected entry's keys, types and values. Expand **device-properties** to inspect individual keys without copying the entire dictionary.

### Follow a device across the registry

1. Start in **IOService** and search for `XHC` to locate a USB controller. Names depend on the hardware.
2. Select the entry and clear the search to see its ancestors. Copy its path with ⇧⌘C or bookmark it with ⌘D.
3. Switch to **IOUSB** for the USB hierarchy. Use **IODeviceTree** for firmware nodes or **IOPower** for power relationships. The available planes come from the Mac or the open file.
4. Filter properties by key or value. Select a data field to compare readable UTF-8 with the underlying bytes when available.

### Make the view your own

In **Settings → View**, switch between tree and columns, choose a startup plane and bookmark, and decide whether branches open expanded. Search can include classes and paths. Refresh intervals range from 2 to 60 seconds. Opening a saved file pauses live updates. Enable dark mode or change the language under **General**.

## Getting started

Quit any earlier copy. Unzip the app, move it to Applications and launch it. The universal build is locally signed and has not been notarized by Apple. macOS may block it. You can also build from the source below.

Choose a registry plane, search for a device with ⌘F and select a row to inspect its properties. Expand arrays and dictionaries or switch between text and hexadecimal values. Use File → Open (⌘O) to inspect a snapshot and File → Return to live registry to reconnect. Open Settings with ⌘, to change the language, appearance or startup view.

## Tested on macOS Tahoe 26.7.4

The Intel test Mac completed live registry reads, opening a seven-plane snapshot and switching back to live data without errors in the final checks. All stable IDs reported by ioreg across seven planes were present. Hardware and counts vary. Snapshot saving is experimental. Compatibility with Apple’s reader and Apple Silicon remains unverified.

## Build and modify

Run `sh Tools/dependency.sh` before opening IOViewExplorer.xcodeproj in Xcode 26 or use the macOS 26 SDK and Command Line Tools from the source directory.

```sh
sh Tools/build.sh
open IOViewExplorer.app
```

The build script compiles for Intel and Apple Silicon and signs locally. To run the registry checks, use the commands below. Optionally pass a local snapshot path to the test executable.

```sh
swiftc Sources/History.swift Sources/Snapshot.swift Sources/Registry.swift Sources/Archive.swift Tests/main.swift -o registry-tests
./registry-tests
```

Please remove serial numbers, UUIDs and other identifiers before sharing screenshots or diagnostic information.

Independent software by kaoskinkae, inspired by Apple's IORegistryExplorer. Apple is not affiliated with this project.

© 2026 kaoskinkae. All rights reserved.


<details>
<summary>Hidden in About IOViewExplorer</summary>

Click the app icon in **IOViewExplorer → About IOViewExplorer**. Watch the moray peek out of its rocky cave. Click again to return to the logo.

![Moray in its cave](Screenshots/Moray.gif)
</details>
