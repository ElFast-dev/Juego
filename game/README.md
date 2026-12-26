# Proyecto de producción

**Estado:** [EN DESARROLLO] — prototipo de exploración voxel en primera persona para Android.

El proyecto principal está en este directorio y permanece separado de `prototypes/voxel_android/`, la prueba técnica histórica.

## Base tecnológica

- Godot **4.8 estable**, edición Standard.
- Voxel Tools **GDExtension v1.7x**, fijada por URL y SHA-256.
- Exportación Android **Gradle**, bibliotecas nativas sin comprimir.
- SDK objetivo del APK de desarrollo: **36**.
- Arquitecturas ARM64-v8a y x86_64 para pruebas.
- Renderizador Mobile como configuración provisional del prototipo, no decisión definitiva del producto.

## Alcance implementado en desarrollo

- Terreno voxel procedural de bloques con capas de césped, tierra y piedra.
- `VoxelMesherBlocky` y biblioteca de modelos con cuatro IDs (aire + tres materiales).
- `VoxelTerrain` y `VoxelViewer` unido a la cámara del jugador; generación y colisiones cercanas.
- Jugador `CharacterBody3D`, cámara en primera persona y cápsula de colisión.
- Aparición protegida: el terreno permanece oculto mientras Voxel Tools procesa las mallas del volumen inicial completo (48×32×48); el jugador no recibe entrada ni gravedad hasta que un raycast confirma una colisión real bajo la cápsula.
- Android: joystick virtual inferior izquierdo, botón circular de salto en la parte inferior derecha y arrastre en el resto de la mitad derecha para mirar. No se muestran textos de ayuda sobre los controles.
- Escritorio para depuración: WASD para moverse, barra espaciadora para saltar y ratón para mirar.
- Fondo de color, iluminación direccional y materiales sencillos sin texturas externas.

No incluye colonos, edificios, economía, recursos, agua, construcción, excavación, inventario, guardado, progresión ni objetivos. Los parámetros de ruido, altura, velocidad, sensibilidad y distancia son provisionales.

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

La CI comprueba el arranque headless, la zona táctil del salto, la entrada por barra espaciadora y el procesado de todas las mallas del volumen inicial. El terreno no se hace visible y el jugador no recibe controles hasta superar además el raycast de colisión de aparición. Después exporta y comprueba bibliotecas ELF/ZIP de 16 KB, SDK 36, bibliotecas sin compresión y arranque en emulador Android x86_64 de 16 KB.

Las APK DEBUG se firman con una clave temporal distinta en cada ejecución. **Desinstala la build DEBUG anterior antes de instalar una nueva**, ya que se reutiliza el identificador provisional `org.elfast.juego.dev` y Android no admite actualizar entre claves diferentes. Esta operación elimina los datos de esa instalación.


### APK DEBUG validada por CI

La ejecución vigente [GitHub Actions 51887459720](https://github.com/ElFast-dev/Juego/actions/runs/51887459720) completó con éxito tanto el job de APK Android como la validación nativa ARM64. Esta build corrige la aparición: el jugador queda inmóvil hasta que un raycast detecta la colisión real del suelo.

- Artefacto: `juego-android-exploration-debug` (ID `17888089655`).
- Archivo: `juego-android-exploration-debug.apk`.
- Tamaño: **171.142.891 bytes**.
- SHA-256: `76ed1fa18e8d61320659b47e5db2d5da8bc77e6b7d6cbf36d6f8e5b821de87f0`.
- ABI incluidas: ARM64-v8a y x86_64.
- Retención del artefacto hasta el **25 de enero de 2027**.

La CI confirmó `VOXEL_PLAYER_SPAWN_COLLISION: PASS` y `VOXEL_EXPLORATION_PROTOTYPE: PASS` en headless, y `VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS` en un emulador Android API 36 con páginas de memoria de 16 KB. También verificó las bibliotecas ELF, la alineación del APK, target SDK 36 y las seis bibliotecas nativas sin compresión.

El director debe desinstalar la build DEBUG anterior antes de instalar esta nueva, ya que cada ejecución de CI genera una clave de firma temporal distinta. La prueba física de esta nueva APK todavía está pendiente.

