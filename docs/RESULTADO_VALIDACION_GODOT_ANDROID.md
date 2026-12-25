# Resultado parcial — prueba técnica Godot + Voxel Tools Android

**Fecha:** 2026-12-25  
**Estado:** [EN DESARROLLO]  
**Workflow:** https://github.com/ElFast-dev/Juego/actions/runs/51863831844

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

El workflow vigente `51863831844` está en el paso «Instalar y ejecutar en emulador Android de 16 KB». Se añadió un paso para habilitar los permisos KVM del runner Linux, siguiendo la recomendación de la acción del emulador. Todavía no se ha confirmado:

- que `adb shell getconf PAGE_SIZE` devuelva `16384`;
- que el APK se instale y arranque en el emulador;
- que Logcat registre `VOXEL_ANDROID_SMOKE_TEST: PASS`.

Por tanto, el resultado global sigue siendo **[EN DESARROLLO]**, no [TERMINADO]. No se ha probado aún en un teléfono físico ARM64 ni se ha medido rendimiento móvil.

## Próximo criterio de cierre

Marcar la prueba técnica como [TERMINADO] solo si el workflow concluye con éxito y los tres puntos pendientes quedan confirmados. Si el runtime Android falla, registrar el error y no cambiar de motor o extensión sin autorización del director.
