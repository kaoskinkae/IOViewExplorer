![IOViewExplorer 1.2 de kaoskinkae](Screenshots/Header.png)

<p align="center"><a href="https://github.com/kaoskinkae"><img src="https://avatars.githubusercontent.com/u/42205017?v=4" width="38" height="38" align="middle" alt="kaoskinkae"></a> Creado por <strong>kaoskinkae</strong> &nbsp; · &nbsp; <img src="Screenshots/Codex.png" width="40" height="40" align="middle" alt="Codex"> Asistencia en programación · <strong>Codex</strong></p>

[English](README.md) · **Español** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md)

# IOViewExplorer 1.2

## Colores del árbol

| | Estado | ¿Qué ha pasado desde la última lectura? |
|---|---|---|
| 🔴 **Rojo** | **Desconectado** | La entrada desapareció. El historial conserva la rama y sus últimas propiedades. |
| 🟢 **Verde** | **Nuevo** | Se ha detectado una entrada nueva en el registro. |
| 🟠 **Naranja** | **Modificado** | La entrada sigue activa. Revisa las propiedades resaltadas. |
| ⚪ **Normal** | **Activo** | Sin cambios detectados. El texto se adapta al tema claro u oscuro. |

[![Ver cómo exportar una auditoría de hardware](Screenshots/Auditoria-ES.jpg)](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4)

[▶ Ver cómo exportar una auditoría de hardware](https://raw.githubusercontent.com/kaoskinkae/IOViewExplorer/main/Screenshots/Auditoria-IOViewExplorer-ES.mp4) · Español (España) · 00:57 · MP4 · IOReg, DSDT (AML / DSL), PCI

Desde la 1.1, selecciona **IOViewExplorer → Buscar actualizaciones…**.

Desde la 1.0 instala la 1.2 manualmente. Sparkle permite buscar actualizaciones a diario y activar la descarga automática. La exportación PCI reducida incluye TXT y JSON sin números de serie, capturas ni DSDT.

**Xcode** · `sh Tools/dependency.sh` → `IOViewExplorer.xcodeproj`

[Comunidad Hackintosh · Participa en las pruebas USB](https://github.com/kaoskinkae/IOViewExplorer/issues/1)

Explora el registro de entrada y salida de macOS en tiempo real o abre una captura `.ioreg` para examinarla sin modificarla. Aplicación independiente de kaoskinkae, desarrollada en SwiftUI e IOKit.

**[Descargar 1.2 Universal · ZIP](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.2/IOViewExplorer-1.2-Universal.zip)** · [Proyecto Xcode y fuentes Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v1.2/IOViewExplorer-1.2-Source.zip) · [Comunicar un fallo](https://github.com/kaoskinkae/IOViewExplorer/issues/new)

## Exportar auditoría de hardware · ZIP

1. Abre el registro **en vivo**. Si estás viendo un archivo, elige **Archivo → Volver al registro en vivo**.
2. Haz clic derecho en cualquier dispositivo y elige **Exportar auditoría…**. También está en **Archivo**. Se exporta el equipo completo, aunque solo selecciones una rama. Espera a que termine cualquier auditoría temporizada.
3. Elige dónde guardar el ZIP. Finder mostrará el resultado. El nombre identifica el procesador cuando está disponible, por ejemplo Intel o Apple-M1-Pro-ARM64.

| Archivo | Contenido |
|---|---|
| Audit.txt | Procesador, versión de macOS, recuento PCI y disponibilidad de la DSDT |
| IOViewExplorer.ioreg | Captura de los planos en vivo |
| pcidevices.txt, .json, .plist y .dsl | Inventario PCI, rutas inferidas, propiedades y ejemplo SSDT |
| DSDT.aml | Tabla binaria si el firmware la expone |
| DSDT.dsl y DSDT.dst | Texto descompilado con iASL y copia del mismo texto |

**Privacidad.** El ZIP puede incluir números de serie, UUID y otros datos del equipo. No lo publiques completo. Comparte únicamente fragmentos revisados.

En Apple Silicon no se espera DSDT. La descompilación usa iASL de MaciASL, Hackintool o Homebrew si está instalado. Los nombres PCI dependen de la base local pci.ids. Los archivos PCI son referencias para revisar antes de modificar una EFI. La exportación no cambia la configuración.

## Auditoría temporizada · TXT

🔴 Las bajas conservan la rama y sus últimas propiedades. 🟢 Las altas se marcan al detectarlas. 🟠 Las claves modificadas se destacan durante una lectura. Las entradas sin cambios recuperan su color habitual.

**Registro → Auditoría temporizada** permite elegir entre 1 y 60 minutos. Elige un destino para el TXT. Se intentará leer el plano activo cada segundo. El informe solo incluye bajas, hora UTC y tiempo observado. El historial general incluye también altas y cambios. Una conexión muy breve puede pasar inadvertida.

**Archivo → Guardar captura** (⌘S) guarda los planos en vivo. Las capturas pueden contener identificadores privados.

![Controlador USB en el árbol de dispositivos y sus propiedades](Screenshots/Explorer.png)

## Cómo explorar un dispositivo

1. Selecciona IOService y busca XHC con ⌘F. El nombre del controlador USB depende de tu equipo.
2. Selecciona una entrada y borra la búsqueda para ver sus antecesores. La cifra de la derecha indica cuántos hijos directos tiene. En la imagen son diez.
3. Despliega los diccionarios y las listas del panel derecho. Filtra por clave o valor y selecciona una propiedad para copiarla o comparar texto y hexadecimal cuando sea posible.
4. Guarda la ruta como marcador con ⌘D o cópiala con ⇧⌘C. Cambia a IOUSB para examinar la jerarquía USB o a IOPower para las relaciones de energía.

## Diferencias con IORegistryExplorer 3.0.2

En el Mac Intel de prueba con Tahoe 26.7.4 observamos un cierre inesperado del original. Las comprobaciones finales de IOViewExplorer se completaron sin errores al leer el registro, abrir una captura de siete planos y volver al registro en vivo. Todos los identificadores estables que enumeró ioreg estaban presentes. Los resultados pueden variar según el equipo y el archivo.

La versión 1.2 incorpora seis idiomas, una barra lateral opcional, ramas con contadores y un modo oscuro independiente. El guardado es experimental. Falta validar la apertura en la herramienta de Apple. [Comparación detallada en inglés](COMPARISON.md).

## Instalación y ajustes

Requiere macOS 26 o posterior. Binario universal para Intel y Apple Silicon. Pruebas físicas realizadas solo en Intel. Tiene firma local y carece de notarización de Apple, por lo que macOS puede bloquear su apertura. Cierra la versión anterior, descomprime el ZIP y mueve IOViewExplorer a Aplicaciones.

En **Ajustes** puedes elegir árbol o columnas, plano y marcador de inicio, ajustar la búsqueda y elegir intervalos de 2 a 60 segundos. En **General** encontrarás el idioma y el modo oscuro.

Para modificar la aplicación, abre IOViewExplorer.xcodeproj en Xcode 26 o ejecuta `sh Tools/build.sh` en la carpeta de las fuentes con las herramientas de línea de comandos de Apple y el SDK de macOS 26.

Retira números de serie y UUID antes de compartir informes. IOViewExplorer es un proyecto independiente inspirado en IORegistryExplorer de Apple.

© 2026 kaoskinkae. Todos los derechos reservados.

<details>
<summary>El huevo de Pascua de IOViewExplorer</summary>

En **IOViewExplorer → Acerca de IOViewExplorer**, pulsa sobre el logotipo. La morena asomará la cabeza entre las rocas. Pulsa de nuevo para volver al logotipo.

![La morena en su cueva](Screenshots/Moray.gif)
</details>
