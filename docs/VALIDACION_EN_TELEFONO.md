# Validación del APK en un teléfono Android físico

**Estado:** [EN DESARROLLO]  
**Objetivo:** comprobar el runtime ARM64 real de Godot 4.8 + Voxel Tools GDExtension v1.7x.

## APK que debe utilizarse

Usa el archivo `voxel-android-gradle-debug.apk` adjunto en este chat. La compilación vigente procede del workflow [51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047) y está en el artefacto GitHub Actions `voxel-android-test-apk` (ID `17881194864`, disponible hasta el 25 de enero de 2027).

Incluye:
- ABI `arm64-v8a` para teléfonos Android ARM64.
- ABI `x86_64` usada por el emulador CI.
- Godot 4.8 y Voxel Tools GDExtension v1.7x.
- Exportación Gradle con bibliotecas nativas sin comprimir.
- Android target SDK 36.

No utilices el APK precompilado histórico: esa variante produjo SIGBUS en el emulador de 16 KB.

## Verificar la descarga

Tamaño del APK: **171.130.374 bytes**.

SHA-256 esperado:

`b0195f1ff2ad66b7050e2113a45df99382cebc47d413e41db8188ce8cc4d9b64`

El archivo `.sha256` incluido en el ZIP está preparado para verificarse al lado del APK con:

```sh
sha256sum -c voxel-android-gradle-debug.apk.sha256
```

Esta verificación ya se ejecutó después de extraer el artefacto y devolvió `OK`.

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
