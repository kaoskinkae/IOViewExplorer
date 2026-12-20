![IOViewExplorer BETA de kaoskinkae](Screenshots/Header.png)

[English](README.md) · **Español** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md)

# IOViewExplorer 0.4 BETA

Explora el registro de entrada y salida de macOS en tiempo real o abre una captura `.ioreg` para examinarla sin modificarla. Aplicación independiente de kaoskinkae, desarrollada en SwiftUI e IOKit.

**[Descargar BETA para Intel · ZIP](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v0.4-beta/IOViewExplorer-0.4-BETA-Intel.zip)** · [Proyecto Xcode y fuentes Swift](https://github.com/kaoskinkae/IOViewExplorer/releases/download/v0.4-beta/IOViewExplorer-0.4-BETA-Source.zip) · [Comunicar un fallo](https://github.com/kaoskinkae/IOViewExplorer/issues/new)

![Controlador USB en el árbol de dispositivos y sus propiedades](Screenshots/Explorer.png)

## Cómo explorar un dispositivo

1. Selecciona IOService y busca XHC con ⌘F. El nombre del controlador USB depende de tu equipo.
2. Selecciona una entrada y borra la búsqueda para ver sus antecesores. La cifra de la derecha indica cuántos hijos directos tiene. En la imagen son diez.
3. Despliega los diccionarios y las listas del panel derecho. Filtra por clave o valor y selecciona una propiedad para copiarla o comparar texto y hexadecimal cuando sea posible.
4. Guarda la ruta como marcador con ⌘D o cópiala con ⇧⌘C. Cambia a IOUSB para examinar la jerarquía USB o a IOPower para las relaciones de energía.

## Diferencias con IORegistryExplorer 3.0.2

En el Mac Intel de prueba con Tahoe 26.7.4 observamos un cierre inesperado del original. Las comprobaciones finales de IOViewExplorer se completaron sin errores al leer el registro, abrir una captura de siete planos y volver al registro en vivo. Todos los identificadores estables que enumeró ioreg estaban presentes. Los resultados pueden variar según el equipo y el archivo.

La beta incorpora seis idiomas, una barra lateral opcional, ramas con contadores y un modo oscuro independiente. A diferencia del original, todavía no guarda capturas ni conserva el historial de objetos desconectados. [Comparación detallada en inglés](COMPARISON.md).

## Instalación y ajustes

Requiere macOS 26 o posterior. El ZIP de la aplicación es para Intel. Tiene firma local y carece de notarización de Apple, por lo que macOS puede bloquear su apertura. Cierra la versión anterior, descomprime el ZIP y mueve IOViewExplorer a Aplicaciones.

En **Ajustes** puedes elegir árbol o columnas, plano y marcador de inicio, ajustar la búsqueda y elegir intervalos de 2 a 60 segundos. En **General** encontrarás el idioma y el modo oscuro.

Para modificar la aplicación, abre IOViewExplorer.xcodeproj en Xcode 26 o ejecuta `sh Tools/build.sh` en la carpeta de las fuentes con las herramientas de línea de comandos de Apple y el SDK de macOS 26.

Retira números de serie y UUID antes de compartir informes. IOViewExplorer es un proyecto independiente inspirado en IORegistryExplorer de Apple.

© 2026 kaoskinkae. Todos los derechos reservados.

<details>
<summary>El huevo de Pascua de IOViewExplorer</summary>

En **IOViewExplorer → Acerca de IOViewExplorer**, pulsa sobre el logotipo. La morena asomará la cabeza entre las rocas. Pulsa de nuevo para volver al logotipo.

![La morena en su cueva](Screenshots/Moray.gif)
</details>
