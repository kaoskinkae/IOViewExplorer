![IOViewExplorer 2.2.2 de kaoskinkae](Screenshots/Audits18.svg)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Creado por <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Asistencia en programación · <strong>Codex</strong></p>

[🇬🇧 English](README.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md) · [🇮🇹 Italiano](README.it.md) · [🇵🇹 Português](README.pt.md)

**macOS Tahoe 26+ · Intel · Apple Silicon**

**[Descargar 2.2.2 Universal · ZIP](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Universal.zip)** · [Proyecto Xcode y fuentes Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v2.2.2/IOViewExplorer-2.2.2-Source.zip) · [Comunicar un fallo](https://github.com/kaoskinkae/IOViewExplorer/issues/new)

## Novedades de la 2.2.2

Puertos PCIe muestra solo los puertos raíz presentes en IOService en cada equipo. El verde indica los ocupados. El TXT incluye cada puerto y su estado.

USB conectados muestra los puertos HS y SS en filas separadas, incluidos los libres. El contador y el informe TXT incluyen ambos grupos.

Consulta las novedades de cada versión antes de instalar la actualización. La aplicación recuerda tu elección de descarga automática y la refleja en el menú.

Abre **Auditorías → Gráficas** para ver qué GPU controla cada monitor, su resolución, frecuencia, conexión y framebuffer. Despliega los detalles para consultar identificadores PCI y controladores. Las comprobaciones de VideoToolbox corresponden al equipo completo. Puedes exportar el informe en TXT.

Para pasar de 1.x a 2.2.2, instala la aplicación manualmente una vez. Las actualizaciones de 2.x usan una nueva clave de firma de Sparkle. Activa la comprobación diaria en Ajustes o elige **Buscar actualizaciones…**.

Los enteros se muestran en hexadecimal. Puedes buscar 1024 o 0x400. Haz clic derecho en una propiedad para copiar su nombre, el valor completo o su representación decimal.

**Puertos PCIe (RP)** muestra solo los puertos raíz presentes en IOService. La tabla incluye los dispositivos conectados con sus modelos, identificadores y rutas.

**USB conectados** muestra los puertos HS y SS detectados en el equipo en filas separadas. El verde indica un puerto ocupado y el contorno señala uno libre. El informe TXT incluye ambos. Los dispositivos de un mismo hub comparten el puerto de conexión.

🌐 **Red** · Pulsa Ethernet o Wi-Fi para desplegar la conexión. En Wi-Fi puedes consultar el canal, el modo PHY y la velocidad de transmisión cuando estén disponibles.

![Red · Datos ficticios](Screenshots/network-182.png)

*Datos ficticios* · [📄 Informe de red · TXT](Examples/Network.txt) · [📦 Notas de la versión](https://github.com/kaoskinkae/IOViewExplorer/releases/tag/v2.2.2)

👁️ **Privacidad** · En Red y Bluetooth, pulsa el ojo para ver la MAC hasta que cierres los detalles. El TXT la mantiene oculta. Revisa nombres e IP antes de compartirlo.

🌳 **Navegación** · El menú Ir indica cómo subir, bajar o moverte entre elementos del mismo nivel.

## 🔎 ¿Por qué hacemos auditorías?

Sigue el recorrido de un dispositivo USB desde el registro de E/S hasta un TXT. IOViewExplorer lee mediante IOKit el mismo registro que muestra `ioreg`. Para los discos y los kexts también consulta herramientas de macOS como `diskutil` y `kmutil`.

### 🟦 ¿En qué puerto aparece el teclado?

![USB · HS03](Screenshots/usb-18.png)

**Demo Keyboard → HS03** · `0xAA300000` · [📄 Extracto del TXT](Examples/USB.txt)

<details>
<summary><b>Más ejemplos · APFS + Kexts</b></summary>

### 🟢 ¿Desde qué disco arranca macOS?

![APFS · disk0](Screenshots/storage-18.png)

**Orion Demo NVMe → disk0** · APFS · [📄 Extracto del TXT](Examples/Storage.txt)

### 🟣 ¿Qué kext se ha cargado?

![DemoAudio · 2.1.0](Screenshots/kext-18.png)

**DemoAudio → 2.1.0** · `kmutil` · [📄 Extracto del TXT](Examples/Kexts.txt)

</details>

Bluetooth distingue los dispositivos conectados y desconectados. Sonido destaca en rojo los kexts de audio cargados y sus versiones. Pulsa una fila de Thunderbolt / USB4 para ver los detalles.

En **Kexts de Hackintosh**, pulsa **Buscar actualizaciones**. 🟢 Al día · 🔴 Hay una versión más reciente · ⚪ Sin verificar o versión local superior. **Descargas** abre la publicación del autor en GitHub. Comprueba la compatibilidad con macOS antes de elegir un archivo. La aplicación no instala kexts ni modifica la EFI.

Almacenamiento muestra una fila por disco físico con formato, capacidad total y espacio ocupado. El punto verde identifica el disco de arranque de macOS. Una raya indica que no se pudo calcular la ocupación.

## Auditorías

Consulta USB conectados, monitores y conectores de framebuffer, red, Bluetooth, almacenamiento, sonido y kexts de Hackintosh. Selecciona una fila para ver la ficha y usa el icono TXT para exportar la lista.

Usa **Archivo → Recargar árbol (⌘R)** para recuperar las líneas de las ramas y actualizar el árbol. También se redibujan al restaurar o volver a abrir la ventana.

Consulta qué dispositivos detecta macOS, revisa sus propiedades y averigua cuándo se desconectan.

La barra inferior cuenta las altas (+), bajas (−) y entradas modificadas (~), incluso en ramas plegadas. Activa los iconos en Ajustes → Visualización. Las capturas usan datos de ejemplo.

![IOViewExplorer 1.5.1 ☀](Screenshots/Claro.png)

![IOViewExplorer 1.5.1 ☾](Screenshots/Oscuro.png)

## Por qué creé IOViewExplorer

IORegistryExplorer 3.0.2 (14) de Apple se cerró inesperadamente en mi equipo Intel con macOS Tahoe 26.7.4. Notifiqué el fallo a Apple. Al no recibir respuesta, decidí crear IOViewExplorer.

Quería conservar el árbol familiar y ver qué cambiaba al desconectar un dispositivo. IOViewExplorer es una aplicación independiente de kaoskinkae escrita en Swift.

**[Proponer una mejora](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=idea.md) · [Comunicar un error](https://github.com/kaoskinkae/IOViewExplorer/issues/new?template=bug.md)**

Indica la versión de la app, macOS, el procesador y los pasos para reproducir el fallo. Evita publicar volcados completos o datos personales.

## Novedades 1.4

La barra compacta deja más espacio para los dispositivos. Pulsa las flechas circulares junto a la versión para buscar actualizaciones de la aplicación. El azul indica búsqueda diaria y el gris, manual.

## Registro y auditorías

**Auditorías → USB**

En Auditoría USB conecta un dispositivo cada vez. El TXT registra los cambios en hora UTC e identifica los puertos HS o SS cuando están disponibles.

En Visualización puedes numerar el árbol o ver una lista global por ID de registro. Ese orden no indica cuándo arrancó cada controlador. [Guía de la 1.3](LEEME.md)

## Colores del árbol

| | Estado | ¿Qué ha pasado desde la última lectura? |
|---|---|---|
| 🔴 **Rojo** | **Desconectado** | La entrada desapareció. El historial conserva la rama y sus últimas propiedades. |
| 🟢 **Verde** | **Nuevo** | Se ha detectado una entrada nueva en el registro. |
| 🟠 **Naranja** | **Modificado** | La entrada sigue activa. Revisa las propiedades resaltadas. |
| ⚪ **Normal** | **Activo** | Sin cambios detectados. El texto se adapta al tema claro u oscuro. |

## Instalación

Descarga el ZIP Universal para Intel o Apple Silicon. Cierra la versión anterior, descomprime el ZIP y mueve la aplicación a Aplicaciones.

Para pasar de 1.x a 2.2.2, instala la aplicación manualmente una vez. Las actualizaciones de 2.x usan una nueva clave de firma de Sparkle. Activa la comprobación diaria en Ajustes o elige **Buscar actualizaciones…**.

Probada en Intel. Falta la prueba física de la 2.2.2 en Apple Silicon. La aplicación tiene firma local y carece de notarización de Apple.

## Cómo localizar un dispositivo USB

Selecciona `IOUSB` y conecta un dispositivo. Busca la entrada verde en el árbol de la izquierda. Selecciónala para ver sus propiedades a la derecha. Si tienes activada la opción de mostrar objetos finalizados, la entrada aparecerá en rojo cuando desconectes el dispositivo.


## ¿Qué informe necesitas?

### 1. Informe completo del equipo

Termina la auditoría temporizada antes de exportar un informe completo. Si abriste una captura, vuelve al registro en vivo desde **Archivo**.

**Auditorías → DSDT · IOReg · PCI**

Pulsa Acepto para guardar un ZIP y una carpeta. DSDT.aml requiere ACPI. DSDT.dsl y su copia de texto DSDT.dst requieren además que iASL complete la descompilación.

- `IOViewExplorer.ioreg` · `Audit.txt`
- `pcidevices.txt` · `pcidevices.json` · `pcidevices.plist` · `pcidevices.dsl`

### 2. Registro de desconexiones

**Auditorías → Auditoría temporizada** · 1–60 min · TXT · UTC

La aplicación consulta la vista seleccionada aproximadamente una vez por segundo. Puede pasar por alto eventos muy breves. El TXT indica la hora de detección de cada desconexión (UTC) y cuántos segundos estuvo visible la entrada.

> **Revisa los archivos antes de compartirlos. El ZIP completo puede contener números de serie y otros identificadores privados.**

[![Ver cómo exportar una auditoría de hardware](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Ver cómo exportar una auditoría de hardware](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

[Participa en las pruebas USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

## Archivos del informe completo

| Archivo | Contenido |
|---|---|
| Audit.txt | Procesador, versión de macOS, recuento PCI y disponibilidad de la DSDT |
| IOViewExplorer.ioreg | Copia del registro en el momento de la exportación |
| pcidevices.txt, .json, .plist y .dsl | Inventario PCI, rutas inferidas, propiedades y ejemplo SSDT |
| DSDT.aml | Tabla binaria si el firmware la expone |
| DSDT.dsl y DSDT.dst | Texto descompilado con iASL y copia del mismo texto |

**Privacidad.** El ZIP puede incluir números de serie, UUID y otros datos del equipo. No lo publiques completo. Comparte únicamente fragmentos revisados.

En Apple Silicon no se espera DSDT. La descompilación usa iASL de MaciASL, Hackintool o Homebrew si está instalado. Los nombres PCI dependen de la base local pci.ids. Los archivos PCI son referencias para revisar antes de modificar una EFI. La exportación no cambia la configuración.

**Archivo → Guardar captura** (⌘S) guarda los planos en vivo. Las capturas pueden contener identificadores privados.


## Cómo explorar un dispositivo

1. Selecciona IOService y busca XHC con ⌘F. El nombre del controlador USB depende de tu equipo.
2. Selecciona una entrada y borra la búsqueda para ver sus antecesores. La cifra de la derecha indica cuántos hijos directos tiene. En la imagen son diez.
3. Despliega los diccionarios y las listas del panel derecho. Filtra por clave o valor y selecciona una propiedad para copiarla o comparar texto y hexadecimal cuando sea posible.
4. Guarda la ruta como marcador con ⌘D o cópiala con ⇧⌘C. Cambia a IOUSB para examinar la jerarquía USB o a IOPower para las relaciones de energía.

## Diferencias con IORegistryExplorer 3.0.2

En el Mac Intel de prueba con Tahoe 26.7.4 observamos un cierre inesperado del original. Las comprobaciones finales de IOViewExplorer se completaron sin errores al leer el registro, abrir una captura de siete planos y volver al registro en vivo. Encontramos todos los identificadores estables que mostraba el comando `ioreg`. Los resultados pueden variar según el equipo y el archivo.

IOViewExplorer incluye seis idiomas, una barra lateral opcional, ramas con contadores y un modo oscuro independiente. El guardado es experimental. Falta validar la apertura en la herramienta de Apple. [Comparación detallada en inglés](COMPARISON.md).

## Ajustes y código fuente


En **Ajustes** puedes elegir árbol o columnas, plano y marcador de inicio, ajustar la búsqueda y elegir intervalos de 2 a 60 segundos. En **General** encontrarás el idioma y el modo oscuro.

Para modificar la aplicación, ejecuta `sh Tools/dependency.sh` antes de abrir IOViewExplorer.xcodeproj en Xcode 26 o ejecuta `sh Tools/build.sh` en la carpeta de las fuentes con las herramientas de línea de comandos de Apple y el SDK de macOS 26.

Retira números de serie y UUID antes de compartir informes. IOViewExplorer es un proyecto independiente inspirado en IORegistryExplorer de Apple.

© 2026 kaoskinkae. Todos los derechos reservados.

<details>
<summary>El huevo de Pascua de IOViewExplorer</summary>

En **IOViewExplorer → Acerca de IOViewExplorer**, pulsa sobre el logotipo. La morena asomará la cabeza entre las rocas. Pulsa de nuevo para volver al logotipo.

![La morena en su cueva](Screenshots/Moray.gif)
</details>


## 💙 Gracias a la comunidad Hackintosh

He compartido ideas con ambos proyectos. Gracias a [Hackintool](https://github.com/benbaker76/Hackintool) por inspirar la forma de analizar USB y PCI, y a [About This Hack](https://github.com/2009-Nissan-Cube/About-This-Hack) por la claridad de sus fichas de dispositivos.

**Estamos en continua evolución.**  
[💬 Comparte una prueba o una sugerencia](https://github.com/kaoskinkae/IOViewExplorer/issues/new) · kaoskinkae · Hackintosh España
