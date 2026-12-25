# Resultado de validación — prueba técnica Godot + Voxel Tools Android

**Fecha:** 2026-12-25  
**Estado:** [EN DESARROLLO]  
**Última ejecución con resultado Android:** https://github.com/ElFast-dev/Juego/actions/runs/51865829228  
**Ejecución vigente con nueva inspección ELF:** https://github.com/ElFast-dev/Juego/actions/runs/51866467400

## Entorno fijado

- Godot 4.8 estable.
- Voxel Tools GDExtension v1.7x.
- SDK de Android 36 y Build Tools 36.1.0.
- Java 17.
- APK de prueba con arquitecturas ARM64 y x86_64.
- Emulador objetivo: Android API 36, imagen `google_apis_ps16k`, ABI x86_64.

## Comprobaciones superadas

1. Godot 4.8 cargó la extensión Voxel Tools en ejecución headless en Linux x86_64.
2. Se registraron las clases de Voxel Tools necesarias.
3. Se creó una biblioteca de bloques y se configuraron `VoxelTerrain`, `VoxelGeneratorFlat`, `VoxelMesherBlocky` y `VoxelViewer`.
4. El área de terreno de prueba se generó; se leyó un vóxel sólido, se modificó a aire y se verificó la modificación.
5. Las cuatro bibliotecas Android debug/release de Voxel Tools para ARM64 y x86_64 pasaron la verificación ELF de segmentos PT_LOAD para páginas de memoria de 16 KB.
6. El APK se exportó correctamente desde Godot 4.8.
7. `zipalign -c -P 16 -v 4` verificó la alineación ZIP del APK.
8. `apkanalyzer` confirmó el target SDK 36 y las entradas nativas ARM64 y x86_64.
9. El emulador confirmó `getconf PAGE_SIZE = 16384`.
10. `adb install` instaló el APK con resultado `Success`.

## Resultado del arranque Android

La aplicación se lanzó, pero no llegó a inicializar Godot.

Logcat del workflow 51865829228:
- Android intentó iniciar `org.elfast.voxel.androidsmoke`.
- El proceso falló con `Fatal signal 7 (SIGBUS), code 2 (BUS_ADRERR)`.
- La traza nativa sitúa el fallo en `linker64`, en `__dl_memset_generic` / `ElfReader::Load` / `do_dlopen`, durante la inicialización `GodotLib.<clinit>`.
- El motor no llegó a inicializarse; no hay evidencia de que Voxel Tools se haya cargado dentro de Android.

Esto confirma que el problema ocurre al cargar una biblioteca nativa de Godot/runtime o una biblioteca requerida en ese punto. El log por sí solo no identifica qué archivo ELF concreto está causando el fallo.

## Verificación adicional incorporada

El verificador `prototypes/voxel_android/scripts/verify_android_libraries.py` ahora acepta un parámetro `--apk`. Con él:
- Lee todas las bibliotecas `.so` empaquetadas en `lib/arm64-v8a/` y `lib/x86_64/`.
- Verifica que sean ELF64 de la arquitectura esperada.
- Comprueba que los segmentos PT_LOAD estén alineados para páginas de 16 KB.
- Conserva la verificación anterior de las cuatro bibliotecas nativas de Voxel Tools.

El workflow 51866467400 incorpora esta comprobación después de exportar el APK y antes de la prueba en emulador. Si una biblioteca del motor —por ejemplo, `libgodot_android.so` o `libc++_shared.so`— no cumple el requisito, la CI lo identificará y se detendrá antes del arranque.

## Hallazgos y fuentes técnicas

La documentación de Godot indica que el soporte de 16 KB para sus bibliotecas Android se incorporó al actualizar a NDK r28b (28.1.13356709). La incidencia inicial de Godot describía precisamente los binarios `libgodot_android.so` y `libc++_shared.so` sin alineación de 16 KB; la PR #106358 incorporó el cambio.

- PR Godot: https://github.com/godotengine/godot/pull/106358
- Incidencia Godot: https://github.com/godotengine/godot/issues/106313
- Android: https://developer.android.com/guide/practices/page-sizes
- AOSP: https://source.android.com/docs/core/architecture/16kb-page-size/16kb

La prueba actual no debe asumir que las plantillas oficiales 4.8 contienen una biblioteca incorrecta; la inspección ELF añadida debe determinarlo.

## Siguiente paso

1. Obtener el resultado de la inspección de todas las bibliotecas nativas del APK.
2. Si se identifica una biblioteca del motor incompatible, investigar la versión NDK/plantillas exactas y la vía gratuita de recompilación soportada por Godot.
3. Repetir el APK en el emulador de 16 KB hasta que Godot inicie y el test voxel emita `VOXEL_ANDROID_SMOKE_TEST: PASS`.
4. No sustituir Godot ni Voxel Tools sin presentar primero una propuesta al director.

**Estado global:** [EN DESARROLLO]. El candidato todavía no está validado para Android.


## Diagnóstico adicional del APK precompilado (workflow 51866702076)

El workflow imprimió el manifiesto Android y los métodos de compresión de las bibliotecas nativas. El manifiesto declaró android:extractNativeLibs="true". Las bibliotecas del motor libgodot_android.so y libc++_shared.so se empaquetaron comprimidas (ZIP_DEFLATED, código 8) en ARM64 y x86_64. Las bibliotecas nativas de Voxel Tools se empaquetaron sin compresión (ZIP_STORED, código 0).

Todas las bibliotecas nativas de 64 bits pasaron la comprobación ELF estática de 16 KB. La compresión, por sí sola, no demuestra la causa del SIGBUS, pero permite definir una comparación controlada.

## Variante Gradle en curso

Se añadió un segundo preset, Android Gradle Debug, que activa Godot Gradle Build y establece compress_native_libraries=false. El workflow instala el android_source.zip oficial de Godot 4.8, exporta una segunda APK y exige:
- Todas las bibliotecas .so están en ZIP_STORED, sin compresión.
- Todas las bibliotecas superan la comprobación ELF de 16 KB.
- El APK pasa zipalign y tiene target SDK 36.
- La variante Gradle es la que se instala y ejecuta en el emulador de 16 KB.

La exportación Gradle mantiene las bibliotecas nativas precompiladas del motor; solo cambia su empaquetado. Por tanto, esta prueba permitirá comprobar si el cierre está relacionado con la forma de empaquetar las bibliotecas antes de plantear una recompilación del motor.

Documentación oficial:
- https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html
- https://docs.godotengine.org/en/4.8/classes/class_editorexportplatformandroid.html
- https://developer.android.com/build/releases/past-releases/agp-3-6-0-release-notes

Ejecución vigente: https://github.com/ElFast-dev/Juego/actions/runs/51867158308.


## Requisitos del entorno Gradle

Al revisar la documentación oficial de Godot 4.8 se detectó que el entorno Android de CI necesitaba más paquetes que los usados inicialmente. La guía manual oficial exige:
- JDK 17.
- Platform Tools.
- Android Platform 36.
- Build Tools 36.1.0.
- Command-line Tools latest.
- NDK 29.0.14206865.
- CMake 3.22.1.

Se actualizó la acción de setup Android para instalar todos estos componentes antes de exportar el preset Gradle. La ejecución 51867158308 no contiene este último ajuste; la siguiente ejecución será la que permita valorar la exportación Gradle con el entorno completo.

Fuente: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html
