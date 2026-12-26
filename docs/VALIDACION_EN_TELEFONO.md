# Validación del APK en un teléfono Android físico

**Estado:** [EN DESARROLLO]  
**Objetivo:** comprobar el runtime ARM64 real de Godot 4.8 + Voxel Tools GDExtension v1.7x.

## APK que debe utilizarse

Usa el archivo `voxel-android-gradle-debug.apk` adjunto en este chat. La compilación más reciente disponible al actualizar este documento procede del workflow [51869723289](https://github.com/ElFast-dev/Juego/actions/runs/51869723289) y está en el artefacto GitHub Actions `voxel-android-test-apk` (ID `17881182669`, disponible hasta el 25 de enero de 2027).

Incluye:
- ABI `arm64-v8a` para teléfonos Android ARM64.
- ABI `x86_64` usada por el emulador CI.
- Godot 4.8 y Voxel Tools GDExtension v1.7x.
- Exportación Gradle con bibliotecas nativas sin comprimir.
- Android target SDK 36.

No utilices el APK precompilado histórico: esa variante produjo SIGBUS en el emulador de 16 KB.

## Verificar la descarga

Tamaño del APK: **171.130.378 bytes**.

SHA-256 esperado:

`126a5ed9e8f2220e4135a30b6fb5b4cb435dcc14201f56c15b7cbc31a928f7b9`

En una computadora con SHA-256 disponible, ejecuta:

```sh
sha256sum voxel-android-gradle-debug.apk
```

La salida debe coincidir exactamente con el hash anterior. El archivo `.sha256` que acompaña al APK adjunto en este chat ya está corregido para poder utilizar también `sha256sum -c`.

## Instalar en Android

1. Descarga el APK en el teléfono.
2. Ábrelo desde Descargas o desde el aviso del navegador.
3. Si Android lo solicita, permite temporalmente instalar aplicaciones desde esa fuente.
4. Pulsa Instalar y luego Abrir.

Es una compilación DEBUG de prueba, no una versión final ni una app publicada en Google Play. Cada ejecución de CI genera una clave de depuración temporal; si existe una instalación anterior firmada con otra clave, Android puede pedir desinstalarla antes.

## Qué debe ocurrir

- La aplicación debe abrir sin cerrarse inmediatamente.
- La escena debe mostrar el terreno voxel generado.
- El script valida generación, lectura y modificación de un vóxel antes de dejar la escena visible.
- No hay controles ni mecánicas de juego en esta build.

## Qué reportar en el chat

Indica si se instaló, si abrió, si aparece el terreno, el modelo de teléfono y versión Android si los conoces, y cualquier mensaje de error. No hace falta preparar registros técnicos: el equipo de desarrollo investigará cualquier fallo.

La prueba x86_64 en emulador y la comprobación estática ARM64 en CI ya están superadas. Esta prueba física confirma la carga de las bibliotecas ARM64 en hardware real.
