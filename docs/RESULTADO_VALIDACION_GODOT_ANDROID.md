# Resultado parcial — prueba técnica Godot + Voxel Tools Android

**Fecha:** 2026-12-25  
**Estado:** [EN DESARROLLO]  
**Workflow más reciente:** https://github.com/ElFast-dev/Juego/actions/runs/51865135725 (fallo de comprobación getconf, con el emulador ya arrancado).

## Entorno fijado

- Godot 4.8 estable.
- Voxel Tools GDExtension v1.7x.
- SDK de Android 36 y Build Tools 36.1.0.
- Java 17.
- APK de prueba con arquitecturas ARM64 y x86_64.
- Emulador objetivo: Android API 36, imagen `google_apis_ps16k`, ABI x86_64.

## Comprobaciones que han pasado

1. Godot 4.8 cargó la extensión Voxel Tools en ejecución headless en Linux x86_64.
2. Se registraron las clases de Voxel Tools necesarias para la prueba.
3. Se creó una biblioteca de bloques y se configuraron `VoxelTerrain`, `VoxelGeneratorFlat`, `VoxelMesherBlocky` y `VoxelViewer`.
4. El área de terreno de prueba se generó; se leyó un vóxel sólido, se modificó a aire y se verificó la modificación.
5. Las cuatro bibliotecas Android debug/release para ARM64 y x86_64 pasaron la verificación ELF de segmentos PT_LOAD para páginas de memoria de 16 KB.
6. El APK se exportó correctamente desde Godot 4.8.
7. `zipalign -c -P 16 -v 4` verificó la alineación del APK.
8. `apkanalyzer` confirmó el target SDK 36 y las entradas nativas ARM64 y x86_64.

## Ajuste necesario descubierto durante la prueba

Godot exige habilitar la importación ETC2/ASTC para exportar a Android. Se habilitó `rendering/textures/vram_compression/import_etc2_astc=true` en el proyecto de prueba.

También fue necesario pasar a Godot una ruta absoluta para la salida del APK y usar `apkanalyzer` en vez de `aapt dump badging` para evitar el error del parser de manifiesto.

## Comprobaciones pendientes

El workflow `51865135725` finalizó con fallo en la lectura de `getconf PAGE_SIZE`: el comando devolvió una cadena vacía. El emulador sí arrancó y ADB lo reconoció. La nueva versión del workflow conserva `getconf` y añade el respaldo `KernelPageSize` de `/proc/self/smaps`. Todavía no se ha confirmado:

- que uno de los métodos documentados (`getconf PAGE_SIZE` o `KernelPageSize` en `/proc/self/smaps`) confirme `16384` bytes;
- que el APK se instale y arranque en el emulador;
- que Logcat registre `VOXEL_ANDROID_SMOKE_TEST: PASS`.

Por tanto, el resultado global sigue siendo **[EN DESARROLLO]**, no [TERMINADO]. No se ha probado aún en un teléfono físico ARM64 ni se ha medido rendimiento móvil.

## Próximo criterio de cierre

Marcar la prueba técnica como [TERMINADO] solo si el workflow concluye con éxito y los tres puntos pendientes quedan confirmados. Si el runtime Android falla, registrar el error y no cambiar de motor o extensión sin autorización del director.


## Incidencia y corrección en curso

El log del workflow 51865135725 muestra que el emulador terminó el arranque (ADB: `emulator-5554 device`) pero la salida de `adb shell getconf PAGE_SIZE` fue vacía. La comprobación detuvo el script antes de instalar el APK. No se ha observado un error de carga de Voxel Tools en Android, porque la aplicación todavía no se llegó a iniciar.

AOSP documenta `KernelPageSize` en `/proc/<pid>/smaps` como otra forma de obtener el tamaño de página. Se añadió ese respaldo al workflow; la prueba solo continúa si muestra `16 kB`.

Fuente: https://source.android.com/docs/core/architecture/16kb-page-size/getting-page-size

