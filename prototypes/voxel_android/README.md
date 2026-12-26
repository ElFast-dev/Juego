# Prueba técnica: Godot 4.8 + Voxel Tools en Android

**Estado:** [TERMINADO] — prueba técnica superada en emulador Android x86_64 de 16 KB.  
**Propósito:** documentar la validación técnica de la base tecnológica aprobada para producción.  
**No es el juego ni contiene mecánicas de producción.**

Esta prueba está aislada del futuro proyecto jugable. Su única finalidad es comprobar que:

1. Godot 4.8 estable puede ejecutar el proyecto y cargar Voxel Tools GDExtension.
2. Las clases esenciales de Voxel Tools se registran y pueden instanciarse.
3. Puede configurarse un terreno voxel de bloques, generarse alrededor de un visor y editarse un vóxel.
4. Las bibliotecas Android ARM64 y x86_64 incluidas en Voxel Tools cumplen la alineación ELF de 16 KB.
5. Todas las bibliotecas nativas de 64 bits incluidas en el APK final, incluidas las bibliotecas del propio motor Godot, cumplen la alineación ELF de 16 KB.
6. Se comparan las plantillas APK precompiladas y la exportación Gradle con bibliotecas nativas sin comprimir.
7. La variante Gradle puede instalarse e inicializar Godot y Voxel Tools en un emulador Android con páginas de memoria de 16 KB.

## Dependencias fijadas

- Godot: **4.8-stable**, descarga oficial Linux x86_64.
  - URL: https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
  - SHA-256: `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893`
- Plantillas de exportación Godot: **4.8-stable**.
  - URL: https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz
  - SHA-256: `b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78`
- Voxel Tools: **GDExtension v1.7x** (Godot 4.5+).
  - URL: https://github.com/Zylann/godot_voxel/releases/download/v1.7x/GodotVoxelExtension.zip
  - SHA-256: `600737572a5e25541ba6f503e842a3717ba19afafa5474510a6ceff995a1d2d8`
  - Licencia: MIT. Aviso y texto: https://github.com/Zylann/godot_voxel/blob/v1.7x/LICENSE.md

Las dependencias descargadas se verifican mediante SHA-256 y no se guardan en el repositorio. Los APK, plantillas, SDK, claves de prueba y bibliotecas extraídas son artefactos temporales.

## Ejecutar la prueba voxel en Linux

Requisitos:
- Linux x86_64.
- Godot 4.8 estable.
- Python 3.10 o superior.
- El paquete Voxel Tools GDExtension v1.7x extraído en la raíz de este proyecto, de modo que exista `addons/zylann.voxel/voxel.gdextension`.

Pasos:

1. Descargar las dependencias usando las URL y los SHA-256 anteriores.
2. Extraer Godot y el plugin.
3. Ejecutar la prueba principal en modo headless:

```sh
godot --headless --path prototypes/voxel_android --verbose
```

El script termina el proceso con código cero si puede generar el terreno y modificar un vóxel. Ante un fallo, termina con código distinto de cero.

4. Comprobar los binarios Android:

```sh
python3 prototypes/voxel_android/scripts/verify_android_libraries.py \
  --project prototypes/voxel_android

python3 prototypes/voxel_android/scripts/verify_android_libraries.py \
  --project prototypes/voxel_android \
  --apk prototypes/voxel_android/build/voxel-android-debug.apk
```

El verificador exige las bibliotecas debug/release ARM64 y x86_64 de Voxel Tools, valida su arquitectura ELF y comprueba la alineación de sus segmentos PT_LOAD para páginas de 16 KB. Con `--apk`, inspecciona además todas las bibliotecas `.so` de ARM64 y x86_64 que contiene el APK final, incluidas las bibliotecas del motor.

## Exportar localmente para Android

Además de Godot y Voxel Tools, se necesita:
- JDK 17.
- Android SDK con Platform 36, Build Tools 36.1.0, Platform Tools, Command-line Tools latest, NDK 29.0.14206865 y CMake 3.22.1.
- Las plantillas oficiales de exportación Godot 4.8.
- Un emulador Android compatible con una imagen de sistema de páginas de 16 KB, o un dispositivo físico adecuado.

La configuración del SDK en Godot se realiza en los ajustes del editor con las rutas del JDK y Android SDK. Para exportar la prueba:

1. Extraer `templates/android_debug.apk` y `templates/android_release.apk` del archivo de plantillas oficial.
2. Colocarlos en `build/android_debug.apk` y `build/android_release.apk` respectivamente.
3. Crear una clave de depuración temporal y configurar las variables de entorno de firma documentadas por Godot.
4. Abrir/exportar el preset Android Debug definido en export_presets.cfg.

Para probar la variante Gradle:
1. Instalar android_source.zip en el directorio de plantillas de Godot 4.8 y crear version.txt con el valor 4.8.stable.
2. Configurar las mismas rutas del Android SDK y JDK.
3. Exportar el preset Android Gradle Debug con la clave de depuración. Este preset utiliza compress_native_libraries=false.

Los dos presets empaquetan ARM64 y x86_64 exclusivamente para permitir la prueba en el emulador x86_64. Esto no define todavía las arquitecturas del producto final.

## Automatización

El workflow `.github/workflows/voxel-android-validation.yml` realiza las comprobaciones en este orden:

1. Descargar versiones fijadas de Godot y Voxel Tools.
2. Verificar bibliotecas Android ARM64 y x86_64.
3. Ejecutar la prueba voxel Linux headless.
4. Descargar y verificar las plantillas oficiales Godot 4.8.
5. Configurar JDK 17, Android Platform 36, Build Tools 36.1.0, Platform Tools, Command-line Tools latest, NDK 29.0.14206865 y CMake 3.22.1.
6. Exportar el APK precompilado de referencia.
7. Verificar todas las bibliotecas nativas del APK, incluida la biblioteca de Godot.
8. Comprobar el manifiesto y el método de compresión de cada biblioteca nativa de la variante precompilada.
9. Exportar el preset Gradle con compress_native_libraries=false.
10. Verificar que todas las bibliotecas nativas Gradle están sin comprimir, cumplen la alineación ELF de 16 KB y que el APK está alineado y orientado a API 36.
11. En el runner Linux, preparar los permisos de KVM si /dev/kvm está disponible.
12. Arrancar un emulador Android API 36 con imagen google_apis_ps16k.
13. Confirmar el tamaño de página (16.384 bytes), instalar el APK Gradle y comprobar el resultado de la prueba voxel en Logcat.

El workflow usa acciones de código abierto fijadas a commits concretos. Los SDK y emuladores Android tienen sus propias condiciones de licencia; no se introducen servicios de pago ni claves persistentes.

## Qué valida y qué no

**Incluido en la prueba**
- Carga del plugin en Godot 4.8 sobre Linux x86_64.
- Registro de las clases Voxel Tools usadas por la prueba.
- Construcción de una biblioteca mínima de bloques.
- Configuración de VoxelTerrain, VoxelGeneratorFlat, VoxelMesherBlocky y VoxelViewer.
- Generación de datos, lectura y edición de un vóxel.
- Existencia y compatibilidad ELF de 16 KB para las bibliotecas Android debug/release ARM64 y x86_64 de Voxel Tools.
- Compatibilidad ELF de 16 KB para todas las bibliotecas nativas de 64 bits empaquetadas en el APK final, incluyendo `libgodot_android.so` y cualquier runtime nativo.
- Exportación y alineación del APK.
- Instalación y ejecución en emulador Android con páginas de memoria de 16 KB.

**No incluido**
- No implementa controles, personajes, colonia, economía, agua ni ninguna mecánica del juego.
- No demuestra rendimiento sostenido en teléfonos físicos de distintas gamas.
- La prueba básica de arranque ARM64 físico se completó según el reporte del director; todavía no se ha medido rendimiento ni estabilidad prolongada en un dispositivo real.
- No determina la gama mínima de dispositivos Android objetivo.
- No demuestra rendimiento sostenido de un mundo grande ni de una simulación compleja en dispositivos objetivo.

## Criterio de aprobación de esta prueba técnica

La prueba técnica se considera terminada para el alcance autorizado cuando:
- El workflow automatizado pase de principio a fin.
- El proyecto cargue Voxel Tools y la prueba voxel termine correctamente.
- Los binarios Android incluidos sean compatibles con páginas de 16 KB.
- Todas las bibliotecas nativas del APK, tanto del motor como de las extensiones, superen la comprobación ELF de 16 KB.
- El APK se exporte, esté alineado correctamente, se instale y ejecute el test voxel en el emulador de 16 KB.
- La APK instale y arranque en un teléfono Android ARM64 físico sin cierres ni fallos de ejecución.
- Se documenten las limitaciones de rendimiento que sigan pendientes.

Un fallo no se debe ocultar ni resolver cambiando silenciosamente de tecnología. Cualquier sustitución de Voxel Tools o cambio de motor se presentará al director antes de implementarse.

## Resultado de la prueba técnica

**[TERMINADO]** La ejecución [51867158308](https://github.com/ElFast-dev/Juego/actions/runs/51867158308) pasó todas las fases, incluida la instalación y ejecución del APK Gradle en el emulador Android API 36 con páginas de 16 KB. El log contiene el marcador `VOXEL_ANDROID_EMULATOR_TEST: PASS`.

**[TERMINADO]** La repetición [51867408578](https://github.com/ElFast-dev/Juego/actions/runs/51867408578) también pasó usando la configuración explícita de NDK 29.0.14206865 y CMake 3.22.1.

La prueba se ejecutó en Android x86_64 de 16 KB y también se abrió en un teléfono ARM64 físico según el reporte del director, sin fallos reportados. La pantalla mostró una superficie blanca abajo y un fondo gris arriba, coherentes con la escena plana sin texturas personalizadas ni `WorldEnvironment`. No se han medido rendimiento sostenido, memoria, temperatura o batería en hardware real. El director aprobó Godot 4.8 + Voxel Tools GDExtension v1.7x como base tecnológica de producción el 2026-12-25; los objetivos de rendimiento a escala siguen pendientes.

La variante Gradle con `compress_native_libraries=false` es la que debe usarse para reproducir la prueba Android de 16 KB. La variante APK precompilada original se conserva como referencia histórica; terminó con SIGBUS en el emulador.


### Verificación del tamaño de página

El workflow intenta el método recomendado por Android:
`adb shell getconf PAGE_SIZE`.

Si el comando no está disponible o no devuelve un valor, utiliza el método alternativo documentado por AOSP:
`adb shell "grep -m 1 '^KernelPageSize:' /proc/self/smaps"`.

La salida debe indicar `16 kB`. Cualquier otro valor o una salida no verificable detiene la prueba.
Fuente: https://source.android.com/docs/core/architecture/16kb-page-size/getting-page-size


### Incidencia detectada en el emulador

En el workflow 51865829228, el emulador confirmó un tamaño de página de 16384 bytes, el APK se instaló correctamente y Android intentó iniciar Godot. El proceso terminó con `SIGBUS` dentro de `linker64` durante la carga de `GodotLib`, antes de que el motor y Voxel Tools llegaran a inicializarse.

Por ese motivo, el verificador se amplió para revisar también las bibliotecas nativas del motor incluidas en el APK final. No se debe asumir que el fallo corresponde a Voxel Tools hasta identificar la biblioteca ELF afectada.


## Diagnóstico del APK precompilado

En el workflow 51866702076, el manifiesto del APK precompilado declaró android:extractNativeLibs=true. Las bibliotecas del motor libgodot_android.so y libc++_shared.so se empaquetaron comprimidas (ZIP_DEFLATED); las bibliotecas de Voxel Tools se empaquetaron sin compresión (ZIP_STORED). Todas superaron la verificación ELF estática de 16 KB, pero el APK precompilado seguía terminando con SIGBUS durante la inicialización de Godot.

## Comparación Gradle añadida

El preset Android Gradle Debug exporta con gradle_build/use_gradle_build=true y gradle_build/compress_native_libraries=false. La CI comprueba explícitamente que todas las bibliotecas .so del APK Gradle tengan compresión ZIP_STORED antes de instalarlo en el emulador de 16 KB.

La comparación está en curso: https://github.com/ElFast-dev/Juego/actions/runs/51867158308


## Verificación ARM64 de CI

El workflow ejecuta `arm64-static-validation` en `ubuntu-24.04-arm`, un runner Linux ARM64 estándar disponible para repositorios públicos sin coste dentro de las condiciones de GitHub Actions. Confirma el host `aarch64`, descarga Voxel Tools v1.7x con SHA-256 fijado y verifica sus bibliotecas Android ARM64/x86_64.

Esta prueba demuestra alineación ELF desde un host ARM64, pero no ejecuta Android. El runtime ARM64 básico se confirmó aparte cuando el director instaló y abrió la APK en su teléfono físico, sin fallos reportados. GitHub ARM64 runner no expone KVM para arrancar Cuttlefish Android ARM64 en este entorno.

## Descargar e instalar el APK de prueba

GitHub Actions publica el artefacto `voxel-android-test-apk` después de que la exportación y las verificaciones estáticas del APK Gradle pasen. El workflow actualizado adelanta esa publicación antes de arrancar el emulador, para que la descarga no dependa de su tiempo de inicio. El artefacto contiene:
- `voxel-android-gradle-debug.apk`: APK universal con ARM64-v8a y x86_64.
- `voxel-android-gradle-debug.apk.sha256`: hash SHA-256.
- `voxel-android-install.txt`: instrucciones.

El artefacto dura 30 días. La APK ya generada y entregada en este chat procede de la ejecución 51869131034 y completó también el test del emulador. Es DEBUG, firmada con una clave temporal de CI, y no es una versión final.

En tu teléfono: descarga el APK desde el chat, ábrelo desde Descargas, permite temporalmente instalar desde esa fuente si Android lo solicita, pulsa Instalar y luego Abrir. La escena no contiene controles ni mecánicas de juego; muestra el terreno voxel después de validar su generación y edición, y permanece abierta.


## APK publicada para prueba física

La ejecución satisfactoria [51869131034](https://github.com/ElFast-dev/Juego/actions/runs/51869131034) publicó el artefacto `voxel-android-test-apk` (ID `17881177388`), disponible hasta el 25 de enero de 2027.

La APK que se entrega en el chat:
- Nombre: `voxel-android-gradle-debug.apk`.
- Tamaño: 171.130.378 bytes.
- SHA-256: `a5aedc58719f7673ed4104ec759e9545b2133eb2f8e02d7ad42fd6efbf64710f`.
- Arquitecturas: ARM64-v8a y x86_64.
- Nombre de aplicación en Android: Voxel Tools Android Smoke Test.

La ejecución 51870598047 pasó el test del emulador de 16 KB y el job estático ARM64. El arranque en teléfono ARM64 físico también se completó según el reporte del director.


## Resultado en teléfono ARM64 físico

**[TERMINADO]** Según el reporte del director, la APK se instaló y abrió correctamente en su teléfono Android ARM64, sin cierres ni fallos reportados.

La pantalla mostró:
- Superficie blanca en la parte inferior.
- Fondo gris en la parte superior.

La escena de smoke test está configurada deliberadamente como una comprobación técnica mínima:
- `VoxelGeneratorFlat` crea una superficie horizontal con altura 0.
- El script instancia un cubo voxel sin asignar textura, atlas ni material personalizado.
- No hay un `WorldEnvironment`; Godot 4.8 utiliza por defecto `Color(0.3, 0.3, 0.3, 1)` como color de limpieza del viewport.

Por tanto, el fondo gris y la superficie clara son compatibles con la escena actual. Esta prueba no busca presentar el aspecto artístico del videojuego.

## Evaluación de tecnología

**[APROBADO]** Godot 4.8 estable + Voxel Tools GDExtension v1.7x quedan adoptados como base tecnológica de producción por aprobación expresa del director el 2026-12-25. La integración y el arranque Android ARM64 básico están comprobados. Falta perfilar mundos y cargas de trabajo representativos en los dispositivos objetivo antes de fijar objetivos de rendimiento.
