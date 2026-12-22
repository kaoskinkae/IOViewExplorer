# IOViewExplorer 1.7

Almacenamiento muestra una fila por disco físico con formato, capacidad total y espacio ocupado. El punto verde identifica el disco de arranque de macOS. Una raya indica que no se pudo calcular la ocupación.

Para macOS 26 o posterior. Compilación universal con firma local. Sin notarización. Para compilar usa `sh Tools/build.sh`. Para abrir el proyecto con Xcode 26 ejecuta primero `sh Tools/dependency.sh`.

## Auditorías

El menú superior Auditorías reúne el registro de cambios por tiempo, USB, monitores y framebuffer, comparación de capturas y exportaciones de hardware, PCI y comunidad. Al abrir una captura guardada solo se ofrece la comparación.

Las fichas son informativas. Selecciona una fila para ver sus detalles. Usa la flecha circular para actualizar y el icono TXT para guardar todas las páginas. El informe puede contener rutas, nombres y direcciones de red. Revísalo antes de compartirlo.

- **USB conectados** muestra dispositivos y su rama HS o SS cuando está identificada. La auditoría USB temporizada crea un TXT de cambios al finalizar el tiempo elegido. Durante la sesión puedes consultar los segundos restantes en Auditorías.
- **Red** indica la ruta IPv4 principal con una estrella. Al seleccionar un servicio activo de menor prioridad puedes ponerlo primero en el orden de macOS tras confirmar. Esto puede requerir autorización y afectar a la conexión. La ruta activa depende de la disponibilidad.
- **Bluetooth** muestra el controlador y los periféricos conectados que comunica macOS.
- **Almacenamiento** enumera volúmenes. Varios volúmenes APFS pueden compartir espacio. La barra representa el espacio usado.
- **Sonido** combina códecs HDA, identificadores y dispositivos de Core Audio.
- **Kexts de Hackintosh** usa el catálogo local de Hackintool si está disponible y una lista propia más limitada en los demás casos. Solo se examinan las extensiones cargadas, /Library/Extensions y EFI/OC/Kexts de volúmenes ya montados. No monta la EFI. Cargado indica detección mediante kmutil. Instalado indica que se ha encontrado un archivo.
- **DSDT · IOReg · PCI** permite aceptar la creación del ZIP con una carpeta junto a él o exportar solo texto. El ZIP incluye IOViewExplorer.ioreg, Audit.txt y pcidevices en TXT, JSON, PLIST y DSL. DSDT.aml requiere ACPI. DSDT.dsl y su copia DSDT.dst requieren una descompilación correcta con iASL. Elige un nombre de carpeta nuevo.

## Monitores y framebuffer en la 1.6

**Monitores** muestra una ilustración del monitor seleccionado y su modo de pantalla. **Conectores** separa el puerto, tipo y DisplayPipe comunicados por macOS de los valores inyectados para Intel. El índice, Bus ID, Pipe y Flags de la derecha corresponden al parche configurado, que puede diferir del estado efectivo. No se modifican los conectores. Los datos no disponibles se indican con un guion.

La lectura de parches individuales usa los formatos de [WhateverGreen](https://github.com/acidanthera/WhateverGreen/blob/master/WhateverGreen/kern_fb.hpp). No se interpretan bloques de varios conectores ni se deduce el Bus ID del número de puerto.

Abre **Auditorías → Monitores y framebuffer** en el registro en vivo. Selecciona una salida para consultar la GPU, el controlador, el monitor y los identificadores disponibles. La columna Framebuffer indica el índice de la salida gráfica. Puerto se obtiene de port-number y Bus ID de bus-id. Un guion indica que el dato no está disponible. El tipo refleja lo que declara el controlador y puede diferir del conector físico por adaptadores o parches.

Abre la auditoría antes de conectar el monitor. Prueba una salida cada vez y espera al menos dos segundos entre cambios. Escribe una etiqueta física en la fila que cambia. Las etiquetas de rutas IOService se guardan en este Mac. En las pantallas sin ruta identificada solo duran la sesión. Los cambios muy rápidos pueden pasar inadvertidos.

El verde indica una conexión, el rojo conserva el último monitor desconectado, el naranja indica cambios y el gris indica que no se detecta monitor. Si dos pantallas comparten identificadores, pueden aparecer aparte de los puertos para evitar atribuirles una conexión incorrecta.

El ZIP contiene GPU-Info.txt, Connectors.txt, Displays.txt, Changes.txt y Framebuffer.plist. Los EDID originales son opcionales y pueden incluir identificadores privados. Antes de compartir revisa también las rutas, los nombres y las etiquetas. Esta herramienta solo lee el registro.

## Novedades visuales de la 1.5

Activa **Ajustes → Visualización → Mostrar iconos de dispositivos** para identificar CPU, GPU, audio, USB, Ethernet, Bluetooth y NVMe en el árbol y en las columnas. La opción viene desactivada. La identificación se basa en el nombre y la clase de cada entrada. Las entradas sin coincidencia quedan sin icono.

La barra inferior cuenta las entradas del plano completo, incluidas las ramas plegadas y las bajas que conserves en el historial. Un dispositivo físico puede tener varias entradas. La búsqueda muestra además el número de coincidencias.

- **Verde (+)** indica una entrada recién conectada.
- **Rojo (−)** indica una entrada desconectada que sigue en el historial.
- **Naranja (~)** indica una entrada con propiedades modificadas.

Cada entrada cuenta una sola vez. Los colores se adaptan al modo claro y oscuro. La morena monocromática se adapta a la barra de menús de macOS. Si tienes activado el icono cuadrado, desmarca esa opción en el menú de la morena para ver el nuevo diseño.

## ¿Qué se registró primero?

En el registro en vivo, abre Visualización → Orden de registro. El árbol numerado mantiene cada dispositivo bajo su controlador y ordena los hijos de cada rama por ID ascendente. La lista global permite comparar entradas de ramas diferentes. Pulsa de nuevo la opción marcada para regresar a la vista habitual.

El número junto al nombre es la posición del identificador en el conjunto de entradas del plano, incluidas las bajas visibles. Puede cambiar al borrar el historial. No equivale al orden en que los controladores terminaron de arrancar. Las capturas guardadas pueden usar identificadores internos y por eso esta opción solo está disponible en vivo.

## Comprobar un puerto USB

En Auditorías → Auditoría USB elige la duración y escribe una etiqueta opcional como «Frontal izquierdo». La sesión observa todo IOUSB. Prueba un puerto por sesión y deja unos segundos entre acciones. El TXT incluye la etiqueta, la hora UTC, el identificador de ubicación, fabricante, producto, puerto, código de velocidad y versión USB cuando estén disponibles. El código de velocidad no mide el rendimiento. El signo = marca las entradas iniciales, + las altas, − las bajas y ~ los cambios de los campos registrados. El intervalo aproximado de un segundo puede omitir eventos breves.

## Comparar dos capturas

Selecciona un plano presente en ambos archivos. En Auditorías → Comparar capturas elige primero la captura anterior y luego la nueva. Elige TXT para un listado de texto o HTML para buscar los cambios. Abre el HTML local en el navegador y busca una ruta o propiedad. Verde marca altas, rojo bajas y naranja propiedades modificadas. El signo de interrogación marca rutas duplicadas que no se pueden emparejar con certeza. La comparación usa rutas, así que un traslado puede aparecer como baja y alta. El HTML puede contener información personal.

## Compartir un informe

Abre Auditorías → Informe protegido para la comunidad. Audit.txt y Report.html indican las exclusiones. El ZIP protegido solo contiene esos dos informes y los listados PCI en TXT y JSON. Incluye datos técnicos numéricos de PCI y USB. Excluye números de serie, UUID, direcciones MAC, nombres personales, capturas completas y tablas ACPI. Revisa los datos antes de enviarlos. Una configuración de hardware puede ser reconocible.

La exportación completa, las comparaciones y los archivos de sesiones USB son independientes del modo protegido. No los compartas sin revisarlos.
