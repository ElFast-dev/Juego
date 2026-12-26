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

- El emulador de CI utiliza ABI x86_64. Las bibliotecas ARM64 pasaron las comprobaciones ELF estáticas, pero aún no se ejecutan en un teléfono ARM64 físico.
- No se han medido FPS, consumo de memoria, temperatura, batería ni estabilidad prolongada en un dispositivo real.
- No se ha definido el rango mínimo de dispositivos Android del producto.
- Esta validación no aprueba todavía Godot 4.8 como motor definitivo de producción.
- No se ha iniciado desarrollo de mecánicas del juego.

## Conclusión

**[TERMINADO]** Godot 4.8 + Voxel Tools GDExtension v1.7x pueden cargar y ejecutar la prueba voxel en un emulador Android API 36 con páginas de memoria de 16 KB cuando se utiliza el preset Gradle con bibliotecas nativas sin comprimir.

**Pendiente antes de cerrar la evaluación de producción:** ejecutar la misma prueba en hardware ARM64 físico y medir rendimiento móvil. La decisión final del motor sigue correspondiendo al director.

## Fuentes técnicas

- Godot 4.8 — Gradle builds: https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html
- Godot 4.8 — exportación Android: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html
- Android — empaquetado de bibliotecas nativas: https://developer.android.com/build/releases/past-releases/agp-3-6-0-release-notes
- Android — páginas de memoria de 16 KB: https://developer.android.com/guide/practices/page-sizes
- GitHub Actions satisfactoria (prueba inicial): https://github.com/ElFast-dev/Juego/actions/runs/51867158308
- GitHub Actions satisfactoria (NDK/CMake explícitos): https://github.com/ElFast-dev/Juego/actions/runs/51867408578


## Validación ARM64 nativa en CI

El job `arm64-static-validation` usa `ubuntu-24.04-arm`, runner estándar gratuito para repositorios públicos. En el workflow [51869037088](https://github.com/ElFast-dev/Juego/actions/runs/51869037088), el host se confirmó como `aarch64`, Voxel Tools v1.7x descargó con SHA-256 verificado y las bibliotecas Android ARM64 debug/release superaron la verificación ELF de 16 KB (`p_align=0x4000`).

Esta validación es estática y no ejecuta el APK en Android ARM64. El runner no expone KVM para iniciar Cuttlefish en este entorno. El runtime ARM64 se comprobará con el APK universal en el teléfono físico.

## Entrega del APK en el chat

Se añadió `actions/upload-artifact@v4.6.2`, fijada por SHA, para publicar tres archivos después de las comprobaciones estáticas y antes de iniciar el emulador:
- `voxel-android-gradle-debug.apk`.
- `voxel-android-gradle-debug.apk.sha256`.
- `voxel-android-install.txt`.

La retención es de 30 días. El APK se publica antes de la ejecución del emulador, de modo que la descarga no depende de la duración o disponibilidad de esa máquina virtual. La escena permanece visible en Android después del smoke test; en Linux headless el test termina automáticamente.

## Primera APK publicada (histórica)

La ejecución [51869131034](https://github.com/ElFast-dev/Juego/actions/runs/51869131034) completó todos sus jobs y publicó el artefacto ID `17881177388`. Su APK tenía SHA-256 `a5aedc58719f7673ed4104ec759e9545b2133eb2f8e02d7ad42fd6efbf64710f`. Esta entrega se conserva como registro histórico; no es la APK vigente descrita a continuación.

## APK vigente descargada y verificada

La ejecución más reciente completada al actualizar este informe es [51869723289](https://github.com/ElFast-dev/Juego/actions/runs/51869723289), con ambos jobs en `success`.

Resultados confirmados:
- El runner ARM64 informó `aarch64`.
- Las bibliotecas Android ARM64 debug/release pasaron la comprobación ELF de 16 KB con `p_align=0x4000`.
- El APK Android contiene las ABI `arm64-v8a` y `x86_64`.
- Las seis bibliotecas nativas incluidas en el APK Gradle pasaron la comprobación ELF de 16 KB.
- Las seis bibliotecas nativas están sin compresión.
- El APK Gradle pasó `zipalign -c -P 16 -v 4` y declara target SDK 36.
- El emulador Android API 36 confirmó páginas de 16 KB (`getconf PAGE_SIZE = 16384`), instaló la APK y completó el smoke test con `VOXEL_ANDROID_EMULATOR_TEST: PASS`.

Artefacto:
- ID: `17881182669`.
- Nombre: `voxel-android-test-apk`.
- Retención hasta: 25 de enero de 2027.
- Archivo principal: `voxel-android-gradle-debug.apk`.
- Tamaño: 171130378 bytes.
- SHA-256: `126a5ed9e8f2220e4135a30b6fb5b4cb435dcc14201f56c15b7cbc31a928f7b9`.

El artefacto se descargó y extrajo. El hash publicado dentro del archivo `.sha256` coincidió con el APK. Para la copia adjunta en el chat se normalizó además el nombre relativo del archivo checksum y se verificó de nuevo con `sha256sum -c`.

## Corrección del archivo checksum

Al probar la estructura del artefacto se detectó que el sidecar `.sha256` se generaba con una ruta interna del repositorio, que no existe al extraer el ZIP. La generación se corrigió en el commit [71f3fe5](https://github.com/ElFast-dev/Juego/commit/71f3fe566eba16be957db879fd3abd3d6726f56c), para escribir solo el nombre del APK. La ejecución de CI [51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047) estaba en curso al actualizar este documento; la corrección ya se comprobó localmente, pero su validación en el nuevo artefacto queda pendiente de que termine esa ejecución.

## Estado de esta fase

**[TERMINADO]** CI ARM64 estático y emulador Android x86_64 de 16 KB.  
**[TERMINADO]** APK universal de la ejecución 51869723289, descargada y verificada.  
**[EN DESARROLLO]** Validación de la corrección del sidecar en la ejecución 51870598047.  
**[EN DESARROLLO]** Instalación y prueba del APK en un teléfono físico ARM64.
