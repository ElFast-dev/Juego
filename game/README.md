# Proyecto de producción

**Estado:** [EN DESARROLLO] — revisión de controles táctiles verificada en CI y emulador Android; validación física pendiente. El desarrollo del juego de gestión aún no ha comenzado.

El proyecto principal está en este directorio y permanece separado de `prototypes/voxel_android/`, la prueba técnica histórica.

## Base tecnológica

- Godot **4.8 estable**, edición Standard.
- Voxel Tools **GDExtension v1.7x**, fijada por URL y SHA-256.
- Exportación Android **Gradle**, bibliotecas nativas sin comprimir.
- SDK objetivo del APK de desarrollo: **36**.
- Arquitecturas ARM64-v8a y x86_64 para pruebas.
- Renderizador Mobile como configuración provisional del prototipo, no decisión definitiva del producto.

## Alcance de exploración implementado y validado

- Terreno voxel procedural de bloques con capas de césped, tierra y piedra.
- `VoxelMesherBlocky` y biblioteca de modelos con cuatro IDs (aire + tres materiales).
- `VoxelTerrain` y `VoxelViewer` unido a la cámara del jugador; generación y colisiones cercanas.
- Jugador `CharacterBody3D`, cámara en primera persona y cápsula de colisión de **1,85 m**; la escena y el controlador comparten esta medida.
- Aparición protegida: el terreno permanece oculto mientras Voxel Tools procesa las mallas del volumen inicial completo (48×32×48); el jugador no recibe entrada ni gravedad hasta que un raycast confirma una colisión real bajo la cápsula.
- Android: joystick virtual inferior izquierdo, botón circular de salto en la parte inferior derecha y arrastre de cámara. El HUD no contiene botones separados para romper o colocar.
- Escritorio para depuración: WASD para moverse, barra espaciadora para saltar y ratón para mirar.
- Fondo de color, iluminación direccional y materiales sencillos sin texturas externas.

## Interacción voxel y controles táctiles

Durante una pulsación mantenida (más de 0,18 s), el mismo dedo desplaza el cursor por la pantalla y gira la cámara a la vez; el rayo se recalcula usando la nueva posición y orientación, por lo que permite continuar rompiendo bloques contiguos sin levantar el dedo. También se conserva la opción de girar la cámara con un segundo dedo. Un arrastre rápido antes de 0,18 s puede convertirse en cámara y cancelar la interacción para no colocar accidentalmente. Cada bloque nuevo tiene su temporizador propio de 0,7 s. Un toque de hasta 0,18 s coloca césped (ID 1); entre 0,18 y 0,7 s se cancela; mantener 0,7 s rompe. Se conserva el alcance de 8 bloques.

**La construcción se permite mientras se camina, se retrocede, se desplaza lateralmente o se salta.** La zona del joystick ahora es circular (radio táctil 1,55× el radio visible) para no reservar un rectángulo enorme de pantalla. Se puede mantener el movimiento con un dedo y tocar el mundo con otro. La colocación solo se bloquea cuando el nuevo bloque se superpone al volumen del cuerpo; el espacio bajo los pies queda disponible si el jugador está suficientemente elevado.

Se retiró el cubo verde temporal que aparecía al romper. Sin esa cubierta puede verse un hueco de malla durante un instante mientras Voxel Tools regenera de forma asíncrona los chunks vecinos; subir el presupuesto de remallado puede afectar los FPS y no se modifica sin mediciones. La revisión superó CI y emulador (run #30); la prueba táctil en teléfono sigue pendiente.

La minería cercana se corrigió usando la cápsula física real en vez de una caja de seguridad de 1,04 m de ancho que impedía romper bloques laterales. La protección corporal usa la cápsula de radio 0,34 m y altura 1,85 m. El bloque que sostiene los pies ya no se protege: puede romperse y el jugador cae por gravedad. La CI incorpora una prueba de arrastre del mismo dedo al bloque lateral y otra de rotura del suelo de apoyo.

No se incluyen inventario, recogida de bloques ni guardado persistente; tampoco colonos, edificios, economía, recursos, agua, progresión ni objetivos. El alcance de 8 bloques está aprobado; el umbral de toque de 0,18 s y la rotura de 0,7 s siguen siendo parámetros técnicos de prueba.

## Investigación técnica

El prototipo genera un parche finito de 48×48×32 vóxeles. Cada columna se calcula con FastNoiseLite en el hilo principal; los 18 bloques de 16³ resultantes se cargan mediante `VoxelTerrain.try_set_block_data()`. Esta solución sustituye la subclase dinámica de `VoxelGeneratorScript`, que no se pudo resolver como clase base GDScript durante el arranque con Godot 4.8 + Voxel Tools v1.7x. No es todavía un mundo infinito ni un sistema definitivo de streaming.

Se evaluaron los generadores nativos y `VoxelGeneratorScript`. El generador personalizado no pudo resolverse como clase base GDScript durante la carga dinámica del arranque. Para mantener un prototipo verificable se usa un constructor `RefCounted` que crea `VoxelBuffer` en el hilo principal y los entrega a `VoxelTerrain.try_set_block_data()`. `VoxelGeneratorNoise2D` sigue siendo una alternativa si se acepta una superficie de un solo tipo sólido.

[Informe de investigación](../docs/INVESTIGACION_PROTOTIPO_EXPLORACION_ANDROID.md).

## Preparación local

Requisitos Android: Godot 4.8 Standard, Python 3.10+, JDK 17, SDK Platform 36, Build Tools 36.1.0, Platform Tools, NDK 29.0.14206865, CMake 3.22.1 y plantillas oficiales de exportación Godot 4.8.

Desde la raíz del repositorio:

```sh
python3 game/tools/install_voxel_tools.py
godot --editor --path game
godot --path game
```

En escritorio, mueve con WASD y mira con ratón. En Android, utiliza el joystick inferior izquierdo y arrastra el lado derecho de la pantalla.

## Exportación Android y CI

Preset: **Android Gradle Debug**. Salida:

`game/build/juego-android-exploration-debug.apk`

La CI comprueba el arranque headless, el gesto combinado de minería y cámara con el mismo dedo, el arrastre del mismo dedo al bloque lateral sin cancelar minería, la rotura del bloque bajo los pies, la construcción con movimiento/salto, la rotura cercana a 0,5 m, la altura de cápsula de 1,85 m, el alcance de 8 bloques y la protección del cuerpo. El terreno no se hace visible y el jugador no recibe controles hasta superar además el raycast de colisión de aparición. Después exporta y comprueba bibliotecas ELF/ZIP de 16 KB, SDK 36, bibliotecas sin compresión y arranque en emulador Android x86_64 de 16 KB.

El arranque reintenta la inserción de los bloques mientras el visor voxel prepara la región; si algo falla, la aplicación muestra el error en pantalla en lugar de cerrarse silenciosamente. La prueba Android realiza una instalación limpia y comprueba que el proceso sigue activo después de la primera apertura.

Las APK DEBUG se firman con una clave temporal distinta en cada ejecución. **Desinstala la build DEBUG anterior antes de instalar una nueva**, ya que se reutiliza el identificador provisional `org.elfast.juego.dev` y Android no admite actualizar entre claves diferentes. Esta operación elimina los datos de esa instalación.


### APK DEBUG vigente — arrastre de minería y rotura del bloque inferior

La ejecución [GitHub Actions #38](https://github.com/ElFast-dev/Juego/actions/runs/51915501820) completó ambos trabajos con **success**, incluida la instalación y el arranque en el emulador Android API 36 x86_64 con páginas de 16 KB.

- Artefacto: juego-android-exploration-debug (ID 17899895205).
- Archivo: juego-android-exploration-debug.apk.
- Tamaño: **171.163.907 bytes**.
- SHA-256: a40e433f2c8237bb920465b0cebefcd4a89746ee0a50bac7f6e212da7a82a4d8.
- ABI ARM64-v8a y x86_64; target SDK 36; bibliotecas nativas sin compresión y compatibles con ELF de 16 KB.
- Retención hasta el **25 de enero de 2027**.

La CI headless confirmó la minería cercana, rotura consecutiva de dos bloques, arrastre del mismo dedo hacia el bloque contiguo sin cancelar la interacción y rotura del bloque bajo los pies. El emulador registró VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS. El ZIP pasó unzip -t y el checksum se verificó con sha256sum -c.

**Instalación:** desinstala la APK DEBUG anterior antes de instalar esta, ya que cada ejecución de CI usa una clave de firma temporal distinta. La validación táctil física en el teléfono del director sigue pendiente.
