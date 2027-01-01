![IOViewExplorer 2.2.2 by kaoskinkae](Screenshots/Audits18.svg)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Created by <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Coding assistance · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

**macOS Tahoe 26+ · Intel · Apple Silicon**

[![Download 2.2.2 Universal](Screenshots/Download-en.svg)](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Universal.zip)

[Xcode project and Swift source](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Source.zip) · [Compare with IORegistryExplorer](COMPARISON.md) · [Changelog](CHANGELOG.md) · [Report a bug](https://github.com/kaoskinkae/IOViewExplorer/issues/new)

## What’s new in 2.2.2

The PCIe panel now lists only the root ports present in IOService on each computer. Green marks occupied ports. The TXT report includes each port and its status.

Connected USB devices now shows HS and SS ports separately, including empty ports. The counter and TXT report include both groups.

Read the changes for each version before installing an update. The app remembers your automatic download preference and keeps the menu in sync.

Open **Audits → Graphics** to see which GPU drives each display, its resolution, refresh rate, connection and framebuffer. Expand the details for PCI IDs and drivers. VideoToolbox checks apply to the whole system. Export the results as TXT.

Install 2.2.2 manually once when moving from 1.x. A new Sparkle signing key protects updates for 2.x. Enable daily checks in Settings or use **Check for updates…**.

Integer properties appear in hexadecimal. Search for 1024 or 0x400. Right-click a property to copy its name, full value or decimal representation.

**PCIe ports (RP)** shows only the root ports present in IOService. The table lists connected devices with their models, IDs and paths.

**Connected USB devices** shows the HS and SS ports reported by your computer in separate rows. Green means occupied. An outline marks an empty port. The TXT report includes both. Devices on the same hub share one upstream port.

🌐 **Network** · Select Ethernet or Wi-Fi to expand the connection. For Wi-Fi, check the channel, PHY mode and transmit rate when available.

![Network · Sample data](Screenshots/network-182.png)

*Sample data* · [📄 Network report · TXT](Examples/Network.txt) · [📦 Release notes](https://github.com/kaoskinkae/IOViewExplorer/releases/tag/v2.2.2)

👁️ **Privacy** · Use the eye in Network or Bluetooth to reveal a MAC address until you close the details. TXT reports keep it hidden. Review names and IP addresses before sharing.

🌳 **Navigation** · The Go menu now describes how to move up, down or between entries at the same level.

## 🔎 Why audits?

Follow a USB device from the live I/O Registry to a TXT report. IOViewExplorer reads the same registry as `ioreg` through IOKit. Storage and kext reports also use macOS tools such as `diskutil` and `kmutil`.

### 🟦 Which port sees my keyboard?

![USB · HS03](Screenshots/usb-18.png)

**Demo Keyboard → HS03** · `0xAA300000` · [📄 TXT excerpt](Examples/USB.txt)

<details>
<summary><b>More examples · APFS + Kexts</b></summary>

### 🟢 Which disk runs macOS?

![APFS · disk0](Screenshots/storage-18.png)

**Orion Demo NVMe → disk0** · APFS · [📄 TXT excerpt](Examples/Storage.txt)

### 🟣 Which kext loaded?

![DemoAudio · 2.1.0](Screenshots/kext-18.png)

**DemoAudio → 2.1.0** · `kmutil` · [📄 TXT excerpt](Examples/Kexts.txt)

</details>

Bluetooth distinguishes connected and offline devices. Sound highlights loaded audio kexts and their versions in red. Click a Thunderbolt / USB4 row for details.

In **Hackintosh kexts**, check for updates on GitHub. 🟢 Current · 🔴 Update available · ⚪ Unverified or newer local build. Downloads opens the author’s release page. Check compatibility before downloading. The app does not install kexts or edit your EFI.

Storage shows one row per physical disk with its format, total capacity and used space. The green dot marks the macOS startup disk. A dash means usage could not be determined.

## Audits

Inspect connected USB devices, displays and framebuffer connectors, network, Bluetooth, storage, audio and Hackintosh kexts. Select a row for details or use the TXT icon to export the list.

Use **File → Reload Tree (⌘R)** to redraw the branch lines and refresh the tree. The lines also redraw when you restore or reopen the window.

See which devices macOS detects, check their properties and find out when a device disconnects.

The status bar counts new (+), disconnected (−) and modified (~) entries, including collapsed branches. Turn on device icons in Settings → View. The screenshots use sample data.

![IOViewExplorer 1.5.1 ☀](Screenshots/Claro.png)

![IOViewExplorer 1.5.1 ☾](Screenshots/Oscuro.png)

## Why I built IOViewExplorer

Apple’s IORegistryExplorer 3.0.2 (14) closed unexpectedly on my Intel system running macOS Tahoe 26.7.4. I reported the crash to Apple. When I received no reply, I decided to build IOViewExplorer.

I wanted to keep the familiar tree and see what changed when I unplugged a device. IOViewExplorer is an independent Swift app by kaoskinkae.

**[Suggest an improvement](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=idea.md) · [Report a bug](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=bug.md)**

Include the app version, macOS version, chip and steps to reproduce. Keep raw dumps and personal identifiers private.

## What’s new in 1.4

The compact toolbar leaves more room for devices. Use the circular arrows beside the version to check for app updates. Blue means daily checks are on. Grey means manual checks.

## Registry and audit features

**Audits → USB**

Plug in one device at a time. The timed USB report logs changes in UTC and includes HS or SS port names when available.

View can number the tree or show a global list by registry ID. This order does not establish driver startup times.

## Tree colors

| | State | What happened since the last refresh? |
|---|---|---|
| 🔴 **Red** | **Disconnected** | The entry disappeared. Its branch and last properties remain in history. |
| 🟢 **Green** | **Added** | A new entry appeared in the registry. |
| 🟠 **Orange** | **Modified** | The entry is still present. Check the highlighted properties. |
| ⚪ **Default** | **Active** | No change detected. Text follows the light or dark theme. |

## Installation

Download the Universal ZIP for Intel or Apple Silicon. Quit the old version, unzip the file and move the app to Applications.

Install 2.2.2 manually once when moving from 1.x. A new Sparkle signing key protects updates for 2.x. Enable daily checks in Settings or use **Check for updates…**.

Tested on Intel. Physical testing of 2.2.2 on Apple Silicon is pending. The app is ad hoc signed and not notarized by Apple.

## Find a USB device

Select `IOUSB`. Connect a device and look for a green entry on the left. Select it to see its properties on the right. When you disconnect it, the entry turns red if you show disconnected devices.


## Which report do you need?

### 1. Complete hardware report

Finish any timed audit before you export a full report. If you opened a saved file, choose **File → Return to live registry**.

**Audits → DSDT · IOReg · PCI**

Confirm to save a ZIP and a folder. DSDT.aml needs ACPI. DSDT.dsl and its text copy DSDT.dst also require successful iASL disassembly.

- `IOViewExplorer.ioreg` · `Audit.txt`
- `pcidevices.txt` · `pcidevices.json` · `pcidevices.plist` · `pcidevices.dsl`

### 2. Disconnect log

**Audits → Timed audit** · 1–60 min · TXT · UTC

The app checks the selected view about once per second. It can miss short events. The TXT file shows when each removal was detected (UTC) and how long the entry was visible.

> **Read the report before sharing it. The full ZIP may contain serial numbers and other private identifiers.**

[![Watch the hardware audit tutorial](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Watch the hardware audit tutorial](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Help test USB devices](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

## Files in the full report

| File | Contents |
|---|---|
| Audit.txt | CPU, macOS version, PCI count and DSDT availability |
| IOViewExplorer.ioreg | A copy of the device registry at the time of export |
| pcidevices.txt, .json, .plist and .dsl | PCI inventory, inferred paths, properties and a reference SSDT |
| DSDT.aml | Binary table when exposed by firmware |
| DSDT.dsl and DSDT.dst | iASL creates the DSL text file. The DST file contains the same text. |

**Privacy.** The ZIP can contain serial numbers, UUIDs and other identifiers. Keep it private and share only redacted excerpts.

Apple Silicon normally has no DSDT. Disassembly requires an existing iASL from MaciASL, Hackintool or Homebrew. PCI names depend on a local pci.ids database. Check inferred paths and existing methods before using PCI examples in an EFI. Exporting does not modify your system configuration.

**File → Save snapshot** (⌘S) exports live planes. Snapshots can contain private identifiers.


The USB controller in the screenshot above has ten immediate children. The tree on the left shows the controller under the PCI bus. The right pane lists the selected entry's keys, types and values. Expand **device-properties** to inspect individual keys without copying the entire dictionary.

### Follow a device across the registry

1. Start in **IOService** and search for `XHC` to locate a USB controller. Names depend on the hardware.
2. Select the entry and clear the search to see its ancestors. Copy its path with ⇧⌘C or bookmark it with ⌘D.
3. Switch to **IOUSB** for the USB hierarchy. Use **IODeviceTree** for firmware nodes or **IOPower** for power relationships. The available planes come from the Mac or the open file.
4. Filter properties by key or value. Select a data field to compare readable UTF-8 with the underlying bytes when available.

### Make the view your own

In **Settings → View**, switch between tree and columns, choose a startup plane and bookmark, and decide whether branches open expanded. Search can include classes and paths. Refresh intervals range from 2 to 60 seconds. Opening a saved file pauses live updates. Enable dark mode or change the language under **General**.

## Open a saved snapshot


Choose a registry view (called a plane), search for a device with ⌘F and select a row to inspect its properties. Expand arrays and dictionaries or switch between text and hexadecimal values. Use File → Open (⌘O) to inspect a snapshot and File → Return to live registry to reconnect. Open Settings with ⌘, to change the language, appearance or startup view.

## Tested on macOS Tahoe 26.7.4

On our Intel Mac, we read the registry, opened a snapshot with seven views and returned to live data. All three steps completed without errors. All stable IDs reported by ioreg across seven planes were present. Hardware and counts vary. Snapshot saving is experimental. Opening exported snapshots in Apple’s reader still needs verification.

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


## 💙 Thanks to the Hackintosh community

I’ve shared ideas with both projects. Thank you to [Hackintool](https://github.com/benbaker76/Hackintool) for inspiring the USB and PCI workflow, and to [About This Hack](https://github.com/2009-Nissan-Cube/About-This-Hack) for the clarity of its device summaries.

**We’re always evolving.**  
[💬 Share a test or suggestion](https://github.com/kaoskinkae/IOViewExplorer/issues/new) · kaoskinkae · Hackintosh España
