# Resultado de validación — prueba técnica Godot + Voxel Tools Android

**Estado:** [TERMINADO] — prueba técnica en emulador x86_64 de 16 KB.  
**Godot:** 4.8 estable.  
**Extensión:** Voxel Tools GDExtension v1.7x.  
**Ejecuciones satisfactorias:**
- Prueba inicial: https://github.com/ElFast-dev/Juego/actions/runs/51867158308
- Repetición con NDK/CMake explícitos: https://github.com/ElFast-dev/Juego/actions/runs/51867408578

## Alcance de la prueba

Proyecto aislado en `prototypes/voxel_android/`. No es el juego y no contiene mecánicas de producción. La prueba se autorizó únicamente para verificar la integración de Godot/Voxel Tools y su ejecución en Android.

## Resultado

**[TERMINADO]** La ejecución 51867158308 completó el workflow con resultado `success`, incluido el paso de instalación y ejecución en emulador Android API 36 con imagen `google_apis_ps16k`.

El log confirma:
- `adb shell getconf PAGE_SIZE` devuelve `16384`.
- El APK Gradle se instala con resultado `Success`.
- Godot crea `VkInstance` y `VkDevice` dentro de Android.
- La CI detecta `VOXEL_ANDROID_SMOKE_TEST: PASS` en Logcat y emite `VOXEL_ANDROID_EMULATOR_TEST: PASS`.
- El marcador de test se emite después de generar el terreno y leer/modificar un vóxel, de modo que la prueba de terreno se completó dentro de Android.

## Verificaciones completadas

1. Godot 4.8 carga Voxel Tools en Linux x86_64.
2. Las clases Voxel Tools necesarias se registran y pueden instanciarse.
3. Se genera un terreno de bloques; se lee un bloque sólido, se cambia a aire y se comprueba la modificación.
4. Las cuatro bibliotecas Android debug/release de Voxel Tools para ARM64 y x86_64 pasan la verificación ELF de páginas de 16 KB.
5. El APK de referencia se exporta y se comprueba.
6. Todas las bibliotecas nativas de 64 bits del APK pasan la comprobación ELF, incluida la congruencia según `p_align`.
7. La variante Gradle exporta con target SDK 36.
8. Las seis bibliotecas nativas del APK Gradle se empaquetan sin compresión (ZIP_STORED).
9. Las bibliotecas nativas pasan la verificación ELF de 16 KB.
10. El APK Gradle pasa `zipalign -c -P 16 -v 4`.
11. El manifiesto Gradle declara `android:extractNativeLibs="false"`.
12. El APK se instala y ejecuta en el emulador Android con páginas de memoria de 16 KB.

## Comparación: plantillas precompiladas frente a Gradle

### APK con plantillas precompiladas

- Manifiesto: `android:extractNativeLibs="true"`.
- `libgodot_android.so` y `libc++_shared.so` estaban comprimidas (ZIP_DEFLATED).
- El APK se instalaba, pero el proceso terminaba con SIGBUS dentro de `linker64` durante la inicialización de Godot.

### APK exportado con Gradle

Preset `Android Gradle Debug`:
- `gradle_build/use_gradle_build=true`.
- `gradle_build/compress_native_libraries=false`.
- `gradle_build/target_sdk="36"`.

Resultado:
- Manifiesto: `android:extractNativeLibs="false"`.
- Todas las bibliotecas nativas (Godot, libc++ y Voxel Tools) quedan ZIP_STORED, sin compresión.
- El APK pasa alineación ZIP y ELF de 16 KB.
- La aplicación arranca en el emulador, Godot inicializa Vulkan y la prueba voxel devuelve PASS.

La comparación valida la combinación de empaquetado Gradle y bibliotecas nativas sin compresión. No demuestra por separado qué atributo del manifiesto u opción ZIP fue la única causa del cierre anterior.

## Entorno de compilación

El workflow instala explícitamente:
- OpenJDK 17.
- Android Platform 36.
- Build Tools 36.1.0.
- Platform Tools.
- Command-line Tools latest.
- NDK 29.0.14206865.
- CMake 3.22.1.

La repetición 51867408578 instaló explícitamente NDK 29.0.14206865 y CMake 3.22.1, volvió a exportar el APK Gradle, comprobó bibliotecas nativas sin compresión y completó la instalación/ejecución en el emulador Android de 16 KB con resultado `success`.

## Limitaciones

- El emulador de CI utiliza ABI x86_64. Además, el director informó que la APK se instaló y abrió en un teléfono Android ARM64 físico sin fallos reportados; no se registraron el modelo ni la versión Android.
- No se han medido FPS, consumo de memoria, temperatura, batería ni estabilidad prolongada en un dispositivo real.
- No se ha definido el rango mínimo de dispositivos Android del producto.
- La adopción de Godot 4.8 como motor de producción y Voxel Tools GDExtension v1.7x como tecnología voxel fue aprobada expresamente por el director después de la prueba física.
- No se ha iniciado desarrollo de mecánicas del juego.

## Conclusión

**[TERMINADO]** Godot 4.8 + Voxel Tools GDExtension v1.7x pueden cargar y ejecutar la prueba voxel en un emulador Android API 36 con páginas de memoria de 16 KB cuando se utiliza el preset Gradle con bibliotecas nativas sin comprimir.

**[TERMINADO]** La prueba básica de runtime ARM64 físico se completó según el reporte del director: la APK se instaló y abrió sin fallos reportados. La superficie blanca inferior y el fondo gris superior son coherentes con la escena plana sin texturas ni entorno personalizado.

**Pendiente para evaluar el rendimiento de producción:** medir rendimiento sostenido, memoria, temperatura y consumo de batería en dispositivos objetivo. La selección tecnológica ya está aprobada; los resultados de rendimiento no deben presumirse y podrán motivar propuestas de ajuste que deberán presentarse al director.

## Fuentes técnicas

- Godot 4.8 — Gradle builds: https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html
- Godot 4.8 — exportación Android: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html
- Android — empaquetado de bibliotecas nativas: https://developer.android.com/build/releases/past-releases/agp-3-6-0-release-notes
- Android — páginas de memoria de 16 KB: https://developer.android.com/guide/practices/page-sizes
- GitHub Actions satisfactoria (prueba inicial): https://github.com/ElFast-dev/Juego/actions/runs/51867158308
- GitHub Actions satisfactoria (NDK/CMake explícitos): https://github.com/ElFast-dev/Juego/actions/runs/51867408578


## Validación ARM64 nativa en CI

El job `arm64-static-validation` usa `ubuntu-24.04-arm`, runner estándar gratuito para repositorios públicos. En el workflow [51869037088](https://github.com/ElFast-dev/Juego/actions/runs/51869037088), el host se confirmó como `aarch64`, Voxel Tools v1.7x descargó con SHA-256 verificado y las bibliotecas Android ARM64 debug/release superaron la verificación ELF de 16 KB (`p_align=0x4000`).

Esta validación es estática y no ejecuta el APK en Android ARM64. El runner no expone KVM para iniciar Cuttlefish en este entorno. La ejecución ARM64 física se completó aparte: el director confirmó que instaló y abrió la APK sin fallos.

## Entrega del APK en el chat

Se utiliza `actions/upload-artifact@v4.6.2`, fijada por SHA, para publicar tres archivos después de las comprobaciones estáticas y antes de iniciar el emulador:
- `voxel-android-gradle-debug.apk`.
- `voxel-android-gradle-debug.apk.sha256`.
- `voxel-android-install.txt`.

La retención del artefacto es de 30 días. La publicación se realiza antes de la ejecución del emulador, de modo que la descarga no depende de la duración o disponibilidad de esa máquina virtual. La escena permanece visible en Android después del smoke test; en Linux headless el test termina automáticamente.

## Primera APK publicada (histórica)

La ejecución [51869131034](https://github.com/ElFast-dev/Juego/actions/runs/51869131034) publicó el artefacto ID `17881177388`. Su APK tenía SHA-256 `a5aedc58719f7673ed4104ec759e9545b2133eb2f8e02d7ad42fd6efbf64710f`. Esta entrega se conserva como registro histórico; no es la APK vigente.

## APK vigente descargada y verificada

La ejecución [51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047) publicó la APK después de que pasaran las comprobaciones estáticas y el empaquetado Gradle.

Resultados confirmados:
- El runner ARM64 informó `aarch64`.
- Las bibliotecas Android ARM64 debug/release pasaron la comprobación ELF de 16 KB con `p_align=0x4000`.
- El APK contiene las ABI `arm64-v8a` y `x86_64`.
- Las seis bibliotecas nativas del APK Gradle pasaron ELF 16 KB y están sin compresión.
- El APK Gradle pasó `zipalign -c -P 16 -v 4` y declara target SDK 36.
- El archivo checksum se puede validar desde la carpeta extraída con `sha256sum -c voxel-android-gradle-debug.apk.sha256`; el resultado fue `OK`.

Artefacto:
- ID: `17881194864`.
- Nombre: `voxel-android-test-apk`.
- Retención hasta: 25 de enero de 2027.
- Archivo principal: `voxel-android-gradle-debug.apk`.
- Tamaño: 171130374 bytes.
- SHA-256: `b0195f1ff2ad66b7050e2113a45df99382cebc47d413e41db8188ce8cc4d9b64`.

Al actualizar este informe, el paso de instalación y ejecución en el emulador Android de 16 KB seguía en curso; el job ARM64 y todas las fases de exportación y validación previas habían terminado correctamente. La ejecución anterior [51869723289](https://github.com/ElFast-dev/Juego/actions/runs/51869723289) ya había completado satisfactoriamente el smoke test del emulador.

## Corrección del archivo checksum

La generación del sidecar se corrigió en el commit [71f3fe5](https://github.com/ElFast-dev/Juego/commit/71f3fe566eba16be957db879fd3abd3d6726f56c) para escribir únicamente el nombre del APK, de modo que funcione después de extraer el ZIP. La descarga del artifact `17881194864` confirmó la corrección: `sha256sum -c voxel-android-gradle-debug.apk.sha256` devolvió `OK`.

## Estado de esta fase

**[TERMINADO]** CI ARM64 estático y empaquetado APK Gradle con bibliotecas nativas sin compresión.  
**[TERMINADO]** APK universal del workflow 51870598047, descargada, extraída y checksum verificado.  
**[EN DESARROLLO]** Smoke test del emulador Android API 36 de 16 KB de la ejecución 51870598047 (al actualizar este informe).  
**[EN DESARROLLO]** Instalación y prueba del APK en un teléfono físico ARM64.


## Validación física en teléfono ARM64

**[TERMINADO]** El director confirmó que instaló y abrió la APK en su teléfono Android físico ARM64 sin cierres ni errores de ejecución reportados. La pantalla mostró una zona blanca en la parte inferior y un fondo gris en la parte superior.

La observación es coherente con la configuración de la prueba, no un indicio suficiente de fallo:
- `VoxelGeneratorFlat` está configurado con altura `0.0` y tipo sólido `1`, generando una superficie plana.
- El script instancia `VoxelBlockyModelCube` pero no le asigna un atlas de texturas ni un material visual personalizado.
- `project.godot` no declara un `WorldEnvironment`; Godot 4.8 documenta `Color(0.3, 0.3, 0.3, 1)` como color de limpieza predeterminado del viewport: https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html
- La guía de Voxel Tools v1.7x explica que los modelos cúbicos necesitan asignación de atlas/material para disponer de texturas personalizadas: https://github.com/Zylann/godot_voxel/blob/v1.7x/doc/source/blocky_terrain.md

No se reportaron modelo del teléfono, versión de Android, tamaño de página del dispositivo ni captura de pantalla. Por eso se considera validado el arranque ARM64 básico, pero no el rendimiento sostenido ni el comportamiento térmico.

## Recomendación tecnológica

**[PROPUESTA]** Adoptar Godot 4.8 estable y Voxel Tools GDExtension v1.7x como base tecnológica de producción. La compatibilidad funcional básica se verificó en Linux, Android x86_64 con páginas de 16 KB, validaciones ELF estáticas en runner ARM64 y arranque ARM64 físico según el reporte del director. Esto elimina los principales riesgos de integración detectados en la prueba inicial. No demuestra todavía que un mundo grande ni una simulación de colonia compleja mantengan el rendimiento esperado; esas métricas requieren un prototipo autorizado y mediciones en dispositivos objetivo.

La aprobación definitiva de la tecnología corresponde al director.
