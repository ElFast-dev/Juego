# Proyecto de producción

**Estado:** [TERMINADO] — base técnica inicial de producción compilada y validada; todavía sin funcionalidades jugables.

Este directorio contiene el proyecto principal de Godot. Está separado deliberadamente de `prototypes/voxel_android/`, que permanece como una prueba técnica histórica e independiente.

## Base tecnológica

- Godot **4.8 estable**, edición Standard.
- Voxel Tools **GDExtension v1.7x**, descargada desde el release fijado y verificada por SHA-256.
- Exportación Android **Gradle** con `gradle_build/compress_native_libraries=false`.
- Importación de texturas ETC2/ASTC habilitada, requerida por Godot para exportar a Android.
- SDK objetivo para el APK de desarrollo: **36**.
- Arquitecturas ARM64-v8a y x86_64 habilitadas para la validación técnica y el emulador. Esto no fija todavía las arquitecturas de distribución del producto.

El renderizador, el lenguaje de scripting adicional, la versión mínima de Android y los objetivos de rendimiento siguen pendientes en el GDD. El proyecto no fuerza una selección de renderizador.

## Preparar el proyecto

Requisitos para el flujo Android local:
- Godot 4.8 Standard.
- Python 3.10 o posterior.
- JDK 17.
- Android SDK Platform 36, Build Tools 36.1.0, Platform Tools, NDK 29.0.14206865 y CMake 3.22.1.
- Plantillas oficiales de exportación Godot 4.8, incluido `android_source.zip` para Gradle.

Desde la raíz del repositorio, instala la dependencia voxel:

```sh
python3 game/tools/install_voxel_tools.py
```

El instalador descarga el archivo oficial, valida su SHA-256 y extrae el complemento en `game/addons/zylann.voxel/`. Los binarios de terceros no se versionan en Git; la licencia MIT se conserva en `game/licenses/VOXEL_TOOLS_LICENSE.txt`.

Después, abre `game/project.godot` con Godot 4.8 o ejecuta:

```sh
godot --editor --path game
```

Para iniciar la escena vacía:

```sh
godot --path game
```

La escena principal solo comprueba que la extensión esté disponible. Si falta o no registra `VoxelTerrain`, la inicialización falla explícitamente. No hay todavía jugador, cámara, terreno, controles, colonia, economía, agua ni otras mecánicas.

## Exportar a Android

En Godot, selecciona el preset **Android Gradle Debug** y exporta. El APK de desarrollo se genera en:

`game/build/juego-android-gradle-debug.apk`

El preset usa Gradle, SDK objetivo 36 y bibliotecas nativas sin comprimir. El identificador `org.elfast.juego.dev` y el nombre `Juego - Desarrollo` son valores internos provisionales para pruebas; no constituyen el nombre ni el identificador definitivo de publicación.

La CI reproduce la descarga verificada de dependencias, la comprobación de carga del proyecto, la exportación Gradle, la verificación ELF de 16 KB, la alineación del APK y el arranque en un emulador Android x86_64 con páginas de memoria de 16 KB. Publica el APK DEBUG como artefacto de GitHub Actions durante 30 días.

### APK DEBUG validada

La ejecución [GitHub Actions 51875475008](https://github.com/ElFast-dev/Juego/actions/runs/51875475008) pasó todas las etapas, incluida la instalación y el arranque en el emulador Android de 16 KB.

- Artefacto: `juego-android-production-debug` (ID `17882783474`).
- Archivo: `juego-android-gradle-debug.apk`.
- Tamaño: **171.127.624 bytes**.
- SHA-256: `072f618765e7eb065cecb01446aae51d3774efc68dd1da1155e55817b207abd9`.
- Retención hasta el **25 de enero de 2027**.

Es una build DEBUG de la escena vacía que solo verifica el arranque de Godot y la carga de Voxel Tools. El director confirmó que la instaló y abrió correctamente en un teléfono Android físico. La pantalla gris es esperada: todavía no hay cámara, terreno ni contenido visual. No contiene mecánicas y la prueba no mide aún rendimiento sostenido, temperatura ni consumo.


## Estructura actual

- `project.godot`: configuración inicial del proyecto.
- `scenes/main.tscn`: escena principal vacía.
- `scripts/production_bootstrap.gd`: comprobación técnica de Voxel Tools al iniciar.
- `export_presets.cfg`: preset Android Gradle Debug.
- `tools/install_voxel_tools.py`: instalación reproducible de la extensión fijada.
- `tools/verify_android_libraries.py`: verificación de bibliotecas Android y APK.
- `tools/android_emulator_smoke.sh`: instalación, arranque y comprobación POSIX dentro del emulador Android.
- `licenses/`: avisos y textos de licencia de Godot y Voxel Tools.

Los directorios de caché, compilación, proyecto Gradle generado y dependencia descargada se excluyen mediante `.gitignore`.
