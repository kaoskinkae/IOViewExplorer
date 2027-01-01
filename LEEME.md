# IOViewExplorer 2.2.2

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


Almacenamiento muestra una fila por disco físico con formato, capacidad total y espacio ocupado. El punto verde identifica el disco de arranque de macOS. Una raya indica que no se pudo calcular la ocupación.

Para macOS 26 o posterior. Compilación universal con firma local. Sin notarización. Para compilar usa `sh Tools/build.sh`. Para abrir el proyecto con Xcode 26 ejecuta primero `sh Tools/dependency.sh`.

## Auditorías

Pulsa una fila de **Red**, **Bluetooth** o **Thunderbolt / USB4** para ver sus datos. Red y Bluetooth ocultan las MAC también en el TXT. Revisa los nombres y las IP antes de compartirlo. Bluetooth distingue los dispositivos conectados de los que macOS recuerda como desconectados. Sonido destaca en rojo los kexts de audio cargados y sus versiones.

En **Kexts de Hackintosh**, pulsa **Buscar actualizaciones**. 🟢 Al día · 🔴 Hay una versión más reciente · ⚪ Sin verificar o versión local superior. **Descargas** abre la publicación del autor en GitHub. Comprueba la compatibilidad con macOS antes de elegir un archivo. La aplicación no instala kexts ni modifica la EFI.

Las fichas son informativas. Selecciona una fila para ver sus detalles. Usa la flecha circular para actualizar y el icono TXT para guardar todas las páginas. El informe puede contener rutas, nombres y direcciones de red. Revísalo antes de compartirlo.

- **USB conectados** muestra dispositivos y su rama HS o SS cuando está identificada. La auditoría USB temporizada crea un TXT de cambios al finalizar el tiempo elegido. Durante la sesión puedes consultar los segundos restantes en Auditorías.
- **Red** indica la ruta IPv4 principal con una estrella. Al seleccionar un servicio activo de menor prioridad puedes ponerlo primero en el orden de macOS tras confirmar. Esto puede requerir autorización y afectar a la conexión. La ruta activa depende de la disponibilidad.
- **Bluetooth** muestra el controlador y los periféricos conectados y desconectados que comunica macOS.
- **Almacenamiento** enumera discos físicos. La barra representa el espacio usado.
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

