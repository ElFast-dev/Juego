# Proyecto de producción

**Estado:** [EN DESARROLLO] — prototipo de exploración validado físicamente; correcciones de interacción directa validadas en CI/emulador, pendiente de confirmación en teléfono físico. El desarrollo del juego de gestión aún no ha comenzado.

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

La interacción directa mantiene el diseño aprobado: toque breve coloca césped (ID 1), pulsación mantenida rompe el bloque bajo el punto de contacto y el objetivo se actualiza al mover la vista. Las cinco correcciones reportadas pasaron CI y emulador: la colocación queda bloqueada al caminar/saltar; el intervalo 0,18–0,7 s cancela sin colocar; el alcance es de 8 bloques; el dedo restante recupera la cámara al liberar el segundo; y la cobertura visual temporal reduce el hueco del remallado mientras se protege el bloque de apoyo. La validación física de estas correcciones queda pendiente.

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

La CI comprueba el arranque headless, los gestos que evitan colocación accidental, recuperación de cámara multitáctil, alcance de 8 bloques, rotura/colocación, cobertura visual temporal, protección del apoyo del jugador y remeshing después de editar. El terreno no se hace visible y el jugador no recibe controles hasta superar además el raycast de colisión de aparición. Después exporta y comprueba bibliotecas ELF/ZIP de 16 KB, SDK 36, bibliotecas sin compresión y arranque en emulador Android x86_64 de 16 KB.

Las APK DEBUG se firman con una clave temporal distinta en cada ejecución. **Desinstala la build DEBUG anterior antes de instalar una nueva**, ya que se reutiliza el identificador provisional `org.elfast.juego.dev` y Android no admite actualizar entre claves diferentes. Esta operación elimina los datos de esa instalación.


### APK DEBUG vigente — correcciones de interacción

La ejecución [GitHub Actions 51904717583](https://github.com/ElFast-dev/Juego/actions/runs/51904717583) completó ambos jobs con \`success\`.

- Artefacto: \`juego-android-exploration-debug\` (ID \`17895685569\`).
- Archivo: \`juego-android-exploration-debug.apk\`.
- Tamaño: **171.160.183 bytes**.
- SHA-256: \`80376b879fd768e9a64be5f9116eaac6bed154e97982d2634460bfb3877c6be1\`.
- ABI ARM64-v8a y x86_64; target SDK 36; seis bibliotecas nativas sin compresión y ELF compatibles con 16 KB.
- Retención hasta el **25 de enero de 2027**.

CI headless y el emulador Android API 36 x86_64 de 16 KB confirmaron los marcadores de gestos, cancelación, cobertura visual, protección del bloque de apoyo, interacción y remeshing. El checksum interno de la APK se verificó con \`sha256sum -c\`; el ZIP y la APK pasaron \`unzip -t\`.

**Pendiente:** prueba física en el teléfono de las cinco correcciones. Desinstala la APK DEBUG anterior antes de instalar esta nueva, porque cada ejecución de CI usa una clave de firma temporal distinta.
