# Prueba técnica: Godot 4.8 + Voxel Tools en Android

**Estado:** [EN DESARROLLO]  
**Propósito:** validar la compatibilidad técnica del candidato aprobado.  
**No es el juego ni contiene mecánicas de producción.**

Esta prueba está aislada del futuro proyecto jugable. Su única finalidad es comprobar que:

1. Godot 4.8 estable puede abrir el proyecto y cargar Voxel Tools GDExtension.
2. Las clases esenciales de Voxel Tools se registran y pueden instanciarse.
3. Puede configurarse un terreno voxel de bloques, generarse alrededor de un visor y editarse un vóxel.
4. El paquete de Voxel Tools incluye bibliotecas Android ARM64 y que sus segmentos ELF cumplen alineación de 16 KB.

## Dependencias fijadas

- Godot: **4.8-stable**, descarga oficial Linux x86_64.
  - URL: https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
  - SHA-256: `df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893`
- Voxel Tools: **GDExtension v1.7x** (Godot 4.5+).
  - URL: https://github.com/Zylann/godot_voxel/releases/download/v1.7x/GodotVoxelExtension.zip
  - SHA-256: `600737572a5e25541ba6f503e842a3717ba19afafa5474510a6ceff995a1d2d8`
  - Licencia: MIT. Aviso y texto: https://github.com/Zylann/godot_voxel/blob/v1.7x/LICENSE.md

Las dependencias no se copian ni modifican en el repositorio. El flujo de validación las descarga y verifica sus hashes antes de usarlas.

## Ejecutar localmente

Requisitos:
- Linux x86_64.
- Godot 4.8 estable.
- Python 3.10 o superior.
- El paquete Voxel Tools GDExtension v1.7x extraído en la raíz de este proyecto, de modo que exista `addons/zylann.voxel/voxel.gdextension`.

Pasos:

1. Descargar las dependencias usando las URL y los SHA-256 anteriores.
2. Extraer Godot y el plugin.
3. Abrir este proyecto una vez con Godot para importar recursos.
4. Ejecutar la escena principal o el script de prueba en modo headless:

```sh
godot --headless --editor --path prototypes/voxel_android --import --quit
godot --headless --path prototypes/voxel_android --script res://tests/voxel_smoke.gd
```

5. Comprobar los binarios Android:

```sh
python3 prototypes/voxel_android/scripts/verify_android_libraries.py \
  --project prototypes/voxel_android
```

El flujo automatizado de GitHub Actions reproduce estos pasos con las versiones fijadas.

## Qué valida y qué no

**Incluido**
- Carga del plugin en Godot 4.8 sobre Linux x86_64.
- Registro de las clases Voxel Tools usadas por la prueba.
- Construcción de una biblioteca mínima de bloques.
- Configuración de VoxelTerrain, VoxelGeneratorFlat, VoxelMesherBlocky y VoxelViewer.
- Generación de datos, lectura y edición de un vóxel.
- Existencia de binarios Android ARM64 y compatibilidad de segmentos ELF con páginas de 16 KB.

**No incluido**
- No implementa controles, personajes, colonia, economía, agua ni ninguna mecánica del juego.
- No demuestra rendimiento en un teléfono real.
- No demuestra todavía la instalación y ejecución del APK en un dispositivo Android físico.
- La comprobación ELF no sustituye la verificación de alineación ZIP del APK final ni una prueba en un entorno Android de páginas de 16 KB.

## Criterio de aprobación

La prueba solo podrá considerarse terminada cuando:
- El flujo automatizado pase.
- El plugin cargue sin errores y la prueba de terreno termine correctamente.
- Los binarios Android ARM64 necesarios estén presentes y sean compatibles con páginas de 16 KB.
- Se realice una validación final en Android (emulador o dispositivo real), o se documenten expresamente las limitaciones pendientes.

Un fallo no se debe ocultar ni resolver cambiando silenciosamente de tecnología. Cualquier sustitución de Voxel Tools o cambio de motor se presentará al director antes de implementarse.
