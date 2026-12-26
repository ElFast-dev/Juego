# Proyecto de producción

**Estado:** [EN DESARROLLO] — prototipo de exploración validado físicamente; interacción directa de bloques implementada y validada en CI, pendiente de prueba táctil física. El desarrollo del juego de gestión aún no ha comenzado.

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
- Jugador `CharacterBody3D`, cámara en primera persona y cápsula de colisión.
- Aparición protegida: el terreno permanece oculto mientras Voxel Tools procesa las mallas del volumen inicial completo (48×32×48); el jugador no recibe entrada ni gravedad hasta que un raycast confirma una colisión real bajo la cápsula.
- Android: joystick virtual inferior izquierdo, botón circular de salto en la parte inferior derecha y arrastre de cámara. El HUD no contiene botones separados para romper o colocar.
- Escritorio para depuración: WASD para moverse, barra espaciadora para saltar y ratón para mirar.
- Fondo de color, iluminación direccional y materiales sencillos sin texturas externas.

## Interacción voxel en validación física

La interacción directa está implementada y ha pasado CI: un toque corto coloca césped (ID 1) en la celda contigua a la cara tocada; mantener la pulsación 0,7 segundos rompe el bloque bajo el punto de contacto. El rayo se recalcula mientras se mantiene, por lo que al mover la vista cambia el objetivo. No hay botones separados para romper/colocar. El alcance máximo provisional es de 6 unidades desde el jugador; el cálculo descuenta la separación entre cuerpo y cámara. La prueba táctil física de esta nueva build queda pendiente.

No se incluyen inventario, recogida de bloques ni guardado persistente; tampoco colonos, edificios, economía, recursos, agua, progresión ni objetivos. Los parámetros técnicos de rotura y alcance siguen siendo provisionales.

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

La CI comprueba el arranque headless, la zona táctil del salto, la entrada por barra espaciadora, el raycast voxel, el alcance, la rotura y la colocación de césped, y el remeshing después de editar. El terreno no se hace visible y el jugador no recibe controles hasta superar además el raycast de colisión de aparición. Después exporta y comprueba bibliotecas ELF/ZIP de 16 KB, SDK 36, bibliotecas sin compresión y arranque en emulador Android x86_64 de 16 KB.

Las APK DEBUG se firman con una clave temporal distinta en cada ejecución. **Desinstala la build DEBUG anterior antes de instalar una nueva**, ya que se reutiliza el identificador provisional `org.elfast.juego.dev` y Android no admite actualizar entre claves diferentes. Esta operación elimina los datos de esa instalación.


### APK DEBUG vigente — interacción voxel

La ejecución [GitHub Actions 51899076529](https://github.com/ElFast-dev/Juego/actions/runs/51899076529) completó ambos jobs con \`success\`.

- Artefacto: \`juego-android-exploration-debug\` (ID \`17892973062\`).
- Archivo: \`juego-android-exploration-debug.apk\`.
- Tamaño: **171.153.775 bytes**.
- SHA-256: \`d280e1f86091171941df6e873090e64d8fd234f6606abf074bf3bf384becba4e\`.
- ABI ARM64-v8a y x86_64; target SDK 36; exportación Gradle; seis bibliotecas nativas sin compresión y compatibles con ELF de 16 KB.
- Retención del artefacto hasta el **25 de enero de 2027**.

CI headless confirmó \`VOXEL_BLOCK_INTERACTION: PASS\` y \`VOXEL_EDITED_TERRAIN_MESHES: PASS\`; el emulador Android API 36 x86_64 de 16 KB confirmó \`VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS\`. El ZIP del artefacto y el APK pasaron \`unzip -t\`, y el checksum interno devolvió \`OK\`.

**Pendiente:** prueba en teléfono físico de la colocación, rotura dinámica al mover la vista y sensaciones del alcance (6 unidades) y tiempo (0,7 s). Desinstala la APK DEBUG anterior antes de instalar esta nueva, porque usa una clave de firma temporal distinta.
