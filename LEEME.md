# IOViewExplorer 1.5.1 · versión local de prueba

Para macOS 26 o posterior. Compilación universal con firma local. Sin notarización. Para compilar usa `sh Tools/build.sh`. Para abrir el proyecto con Xcode 26 ejecuta primero `sh Tools/dependency.sh`.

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

En Registro → Auditoría USB elige la duración y escribe una etiqueta opcional como «Frontal izquierdo». La sesión observa todo IOUSB. Prueba un puerto por sesión y deja unos segundos entre acciones. El TXT incluye la etiqueta, la hora UTC, el identificador de ubicación, fabricante, producto, puerto, código de velocidad y versión USB cuando estén disponibles. El código de velocidad no mide el rendimiento. El signo = marca las entradas iniciales, + las altas, − las bajas y ~ los cambios de los campos registrados. El intervalo aproximado de un segundo puede omitir eventos breves.

## Comparar dos capturas

Selecciona un plano presente en ambos archivos. En Archivo → Comparar capturas elige primero la captura anterior y luego la nueva. Abre el HTML local en el navegador y busca una ruta o propiedad. Verde marca altas, rojo bajas y naranja propiedades modificadas. El signo de interrogación marca rutas duplicadas que no se pueden emparejar con certeza. La comparación usa rutas, así que un traslado puede aparecer como baja y alta. El HTML puede contener información personal.

## Compartir un informe

Usa el botón derecho → Informe protegido para la comunidad o activa la casilla de protección al exportar. Audit.txt y Report.html indican las exclusiones. El ZIP protegido solo contiene esos dos informes y los listados PCI en TXT y JSON. Incluye datos técnicos numéricos de PCI y USB. Excluye números de serie, UUID, direcciones MAC, nombres personales, capturas completas y tablas ACPI. Revisa los datos antes de enviarlos. Una configuración de hardware puede ser reconocible.

La exportación completa, las comparaciones y los archivos de sesiones USB son independientes del modo protegido. No los compartas sin revisarlos.
