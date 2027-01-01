## 2.2.2 (51) · Puertos PCIe

**Puertos PCIe (RP)** muestra únicamente los puertos que aparecen en IOService en cada equipo. Los puertos con dispositivo se muestran en verde. El informe TXT incluye los puertos detectados y su estado.

## 2.2.1 (50) · Puertos USB HS y SS

**USB conectados** muestra los puertos HS y SS detectados en el equipo en filas separadas. El verde indica un puerto ocupado y el contorno señala uno libre. El informe TXT incluye ambos. Los dispositivos de un mismo hub comparten el puerto de conexión. Cuando el nombre de ACPI y el de IORegistry difieren, el TXT muestra los dos.

## 2.2 (49) · Historial en la ventana de actualización

Consulta las novedades de cada versión antes de instalar la actualización. La aplicación recuerda tu elección de descarga automática y la refleja en el menú.

## 2.1 (48) · Auditoría de gráficas

Abre **Auditorías → Gráficas** para ver qué GPU controla cada monitor, su resolución, frecuencia, conexión y framebuffer. Despliega los detalles para consultar identificadores PCI y controladores. Las comprobaciones de VideoToolbox corresponden al equipo completo. Puedes exportar el informe en TXT. La función complementaria se infiere de la configuración. No confirma el uso de Quick Sync ni el modo headless.

## 2.0 (47) · Nuevo canal de actualizaciones

Para pasar de 1.x a 2.0, instala la aplicación manualmente una vez. Las actualizaciones de 2.x usan una nueva clave de firma de Sparkle. Activa la comprobación diaria en Ajustes o elige **Buscar actualizaciones…**. Se conservan las funciones de la 1.8.15 y el identificador de la aplicación.

## 1.8.15 (46) · Hexadecimal y copia de propiedades

Los enteros se muestran en hexadecimal. Por ejemplo, si `connector-type` es un Number con valor 1024, verás `0x400`. Puedes buscar con ambos formatos y alternar entre HEX y DEC en el inspector.

Haz clic derecho en una propiedad para copiar el valor completo o el nombre. Para los enteros también puedes elegir «Copiar hexadecimal» o «Copiar decimal».

## 1.8.14 (45) · Puertos PCIe y USB conectados

**Puertos PCIe (RP)** muestra una línea desde RP01 hasta el último puerto raíz que identifica el equipo. La tabla incluye los dispositivos conectados con sus modelos, identificadores y rutas.

**USB conectados** incluye ahora la línea HS. El verde indica un puerto ocupado, el contorno señala un puerto detectado sin dispositivo y el gris indica que faltan datos. Cada auditoría tiene su propio informe TXT.

## 1.8.11 (42) · PCIe y USB

**PCIe (RP) y USB (HS)** tienen pestañas independientes. Cada una muestra los dispositivos conectados con su modelo e identificadores y permite exportar su propio TXT.

**HS01–HS20** es una escala de referencia. El verde indica un puerto ocupado, el contorno señala un puerto detectado sin dispositivo y el gris indica que macOS no aporta datos. Los contadores muestran cuántos puertos están ocupados y cuántos se han detectado.

## 1.8.8 (39) · PCIe, Ethernet y Bluetooth

**Puertos PCIe (RP)** combina ACPI e IOService. Un punto verde indica que se ha detectado un dispositivo. Si no se detecta ninguno, los campos quedan en blanco. Pulsa una fila para ver los detalles o exporta la lista en TXT.

**Ethernet** muestra la velocidad del enlace. **Bluetooth** busca la batería en IORegistry por dirección MAC cuando falta el porcentaje. La prueba con datos simulados ha pasado. Queda probarlo con un Magic Mouse físico.

## 1.8.6 (37) · IOService, Red, DSDT y Radeon

Pulsa Ethernet o Wi-Fi para ver los detalles. Usa el botón derecho para elegir la conexión principal. La MAC permanece oculta en el TXT. Los dos selectores azules de IOService responden en toda su anchura. En Radeon se consulta el nodo ATY y se distingue la entrada indicada por el EDID. Puedes añadir config.plist al ZIP de DSDT. Es opcional y puede contener identificadores privados.

## 1.8.2 (33) · Red y privacidad

Pulsa Ethernet o Wi-Fi para desplegar los datos de la conexión. Pulsa de nuevo para plegarlos. En Red y Bluetooth, el icono del ojo permite consultar temporalmente la dirección MAC. Vuelve a ocultarse al cerrar los detalles. El TXT siempre oculta las MAC. Revisa las IP y los nombres de redes y dispositivos antes de compartirlo.

El menú Ir agrupa «Nivel superior», «Primer elemento del nivel inferior», «Siguiente del mismo nivel» y «Anterior del mismo nivel». Las opciones de navegación conservan su función.

## 1.8 (31) · Auditorías de hardware

Pulsa una fila de **Red**, **Bluetooth** o **Thunderbolt / USB4** para ver sus datos. Red y Bluetooth ocultan las MAC también en el TXT. Revisa los nombres y las IP antes de compartirlo. Bluetooth distingue los dispositivos conectados de los que macOS recuerda como desconectados. Sonido destaca en rojo los kexts de audio cargados y sus versiones.

En **Kexts de Hackintosh**, pulsa **Buscar actualizaciones**. 🟢 Al día · 🔴 Hay una versión más reciente · ⚪ Sin verificar o versión local superior. **Descargas** abre la publicación del autor en GitHub. Comprueba la compatibilidad con macOS antes de elegir un archivo. La aplicación no instala kexts ni modifica la EFI.

El menú Ir usa «Siguiente del mismo nivel» y «Anterior del mismo nivel». Quedan ocultas la comparación de capturas, la exportación PCI limitada y el informe para la comunidad. Se mantiene la exportación completa DSDT · IOReg · PCI.

Pruebas en Intel. Faltan pruebas físicas en Apple Silicon y con periféricos Thunderbolt.

## 1.7 (21) · Physical storage

Storage shows one row per physical disk with its format, total capacity and used space. The green dot marks the macOS startup disk. A dash means usage could not be determined.

- APFS containers are counted once. Disk images are excluded.
- Usage bars turn orange at 75% and red above 90%. TXT reports include the startup disk indicator.
- Storage shows a loading message on first use and retains the list while refreshing.

## 1.6 (20) · Audits

- All audit tools now live under **Audits**. Open a live registry for hardware reports.
- Inspect monitors, framebuffer connectors, USB devices, network services, Bluetooth, storage, audio and Hackintosh kexts. Export a TXT report from each panel.
- Compare macOS display data with individual Intel connector overrides. Unknown fields appear as dashes. Raw EDID is optional and may contain serial numbers.
- Use the timed USB audit to identify HS and SS ports where available. The session saves a TXT log automatically.
- Preview the hardware report contents before saving a ZIP and folder. DSDT files depend on ACPI and iASL availability.
- Changing network priority requires confirmation and may interrupt connectivity. Kext detection uses the local Hackintool catalog when present and a smaller built-in list otherwise.
- Universal for macOS 26+. Tested on Intel. Physical testing of 1.6 on Apple Silicon is pending. The app is ad hoc signed and not notarized. Sparkle updates are signed.

## 1.5.1 (17)

- Keep parent branches and connecting lines visible during search. Matches appear in bold and parent entries in gray. The counter and navigation arrows only include matches. Clear the query with the × button.

## 1.5 (16)

- See new (+), disconnected (−) and modified (~) registry entries in the status bar, even when branches are collapsed. One device can have several entries.
- Enable **Settings → View → Show device icons** for CPU, GPU, audio, USB, Ethernet, Bluetooth and NVMe in tree and column views. Icons are off by default.
- Updated light and dark colors, selection highlighting and the monochrome moray menu bar icon.
- Universal build for macOS Tahoe 26 or later. Tested on Intel. Physical Apple Silicon testing of 1.5 is still pending.
- Download **IOViewExplorer-1.5-Universal.zip** to run the app. The Sparkle update is signed. The app uses an ad hoc signature and is not notarized by Apple.

## 1.4.1 (15)

- Restore branch guides when the main window returns from the Dock or reopens after closing.
- Move the refresh shortcut to File → Reload Tree (⌘R). Keep selection, expansion and scroll position for unchanged devices.
- Add a recovery test for minimizing, reopening and reloading the tree. Run `bash Tests/Restore/run.sh` in a macOS desktop session.

## 1.4 (14)

- Browse a compact tree with branch guides, a path selector and search navigation.
- Check for application updates beside the version number. Daily checks are optional.
- Keep Settings separate from live registry refreshes. Fix a window layout crash reproduced while switching tabs on Tahoe.
- Add a window regression test in Tests/Windows. Run it on a Mac with a desktop session using `bash Tests/Windows/run.sh`.

## 1.3 (10)

- Keep properties visible during refresh.
- Track USB events and label a port for each session.
- Compare snapshots by path in the selected plane. Duplicate paths show counts only.
- Export a protected PCI and USB report with an explicit list of exclusions.
- Number live entries by registry ID in a tree or a flat list. This does not measure driver startup times.

## 1.2 (8)

First signed upgrade offered to 1.1 users through Sparkle. Same app features as 1.1. A local Intel test with an isolated signing key and feed verified download, installation and relaunch. Apple Silicon testing is still pending. Install manually from 1.0.

## 1.1 (7)

Install 1.1 manually from 1.0. Sparkle offers daily checks and optional automatic downloads. The limited PCI export includes TXT and JSON without serial numbers, IORegistry snapshots or DSDT. Hardware combinations may still identify a machine. Full audits can include sensitive identifiers. Tested on Intel. Apple Silicon and end-to-end installation remain unverified.

# 1.0 · Hardware audit

Right-click a live entry to export a full hardware ZIP with an IORegistry snapshot, PCI reports and available ACPI tables. Separate timed TXT reports track removals. Universal binary, tested on Intel.

# 0.5 BETA

Per-plane history with retained removals, new and modified entries. Timed removal reports and general history export in TXT. Experimental live snapshot saving and optional daily GitHub release checks. [Help test USB changes](https://github.com/kaoskinkae/IOViewExplorer/issues/1).
 
# 0.4 BETA

First public Intel preview for macOS Tahoe. Includes live plane discovery, read-only snapshot import, a compact tree with branch guides, column navigation, nested property inspection, bookmarks, six languages and a menu bar icon.

Known limits include no snapshot export, no history of disconnected objects and no Apple Silicon validation.
