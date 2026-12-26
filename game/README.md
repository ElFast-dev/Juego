# Proyecto de producción

**Estado:** [TERMINADO] — prototipo técnico de exploración Android validado en CI y teléfono físico. El desarrollo del juego de gestión aún no ha comenzado.

El proyecto principal está en este directorio y permanece separado de `prototypes/voxel_android/`, la prueba técnica histórica.

## Base tecnológica

- Godot **4.8 estable**, edición Standard.
- Voxel Tools **GDExtension v1.7x**, fijada por URL y SHA-256.
- Exportación Android **Gradle**, bibliotecas nativas sin comprimir.
- SDK objetivo del APK de desarrollo: **36**.
- Arquitecturas ARM64-v8a y x86_64 para pruebas.
- Renderizador Mobile como configuración provisional del prototipo, no decisión definitiva del producto.

## Alcance implementado y validado

- Terreno voxel procedural de bloques con capas de césped, tierra y piedra.
- `VoxelMesherBlocky` y biblioteca de modelos con cuatro IDs (aire + tres materiales).
- `VoxelTerrain` y `VoxelViewer` unido a la cámara del jugador; generación y colisiones cercanas.
- Jugador `CharacterBody3D`, cámara en primera persona y cápsula de colisión.
- Aparición protegida: el terreno permanece oculto mientras Voxel Tools procesa las mallas del volumen inicial completo (48×32×48); el jugador no recibe entrada ni gravedad hasta que un raycast confirma una colisión real bajo la cápsula.
- Android: joystick virtual inferior izquierdo, botón circular de salto en la parte inferior derecha e interacción directa en cualquier otra zona libre de controles. Un toque corto coloca césped y mantener la pulsación rompe el voxel bajo ese punto; la vista puede moverse con arrastre y el objetivo de rotura se actualiza.
- Escritorio para depuración: WASD para moverse, barra espaciadora para saltar y ratón para mirar.
- Fondo de color, iluminación direccional y materiales sencillos sin texturas externas.

El prototipo de interacción voxel añade rotura y colocación directa de bloques como prueba técnica; aún no incluye colonos, edificios, economía, recursos, agua, inventario, guardado, progresión ni objetivos. Los parámetros de ruido, altura, velocidad, sensibilidad y distancia son provisionales.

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


### APK DEBUG vigente (validada por CI)

La ejecución [GitHub Actions 51893144729](https://github.com/ElFast-dev/Juego/actions/runs/51893144729) completó con éxito los dos jobs: validación de APK Android y verificación nativa ARM64.

- Artefacto: `juego-android-exploration-debug` (ID `17890698238`).
- Archivo: `juego-android-exploration-debug.apk`.
- Tamaño: **171.146.055 bytes**.
- SHA-256: `7b0f3f45206e71e2730f1624f6c8fac3f44133d171925c958850ed2cdbce4d3c`.
- ABI incluidas: ARM64-v8a y x86_64.
- Target SDK: 36; exportación Gradle; seis bibliotecas nativas sin compresión y compatibles con ELF de 16 KB.
- Retención del artefacto hasta el **25 de enero de 2027**.

La CI confirmó en headless el procesado completo de las mallas iniciales y los métodos de salto táctil y por teclado. El terreno se mantiene oculto hasta confirmar las mallas y la colisión real bajo el punto de aparición. El emulador Android API 36 x86_64 de 16 KB instaló y abrió la aplicación: `VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS`.

El ZIP del artefacto pasó `unzip -t`; el checksum incluido se comprobó con `sha256sum -c` y devolvió `OK`. Esta es una compilación DEBUG de pruebas, no una versión final.

**Antes de instalar:** desinstala la build DEBUG anterior, ya que cada ejecución de CI usa una clave de firma temporal diferente. La operación elimina los datos de esa instalación.

El director confirmó que probó esta build en su teléfono Android y que funcionan correctamente la aparición, el movimiento, la carga completa del terreno antes de mostrarlo, el botón de salto y el HUD sin rótulos. La validación física del prototipo de exploración queda cerrada; el rendimiento sostenido todavía no está medido.
