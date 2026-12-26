# Investigación técnica: prototipo voxel de exploración en Android

> **Fecha de consulta:** 2026-12-25. **Tecnología:** Godot 4.8 + Voxel Tools GDExtension v1.7x.

## Objetivo

Crear una escena Android visible y recorrible en primera persona con terreno voxel procedural, colisiones y controles táctiles. No se incorporan mecánicas de gestión.

## Generación del terreno: alternativas

### VoxelGeneratorNoise2D integrado

Genera un heightmap mediante ruido 2D. La configuración oficial para bloques usa canal `TYPE`, recurso de ruido y `VoxelMesherBlocky` con modelos de aire y cubo.

Ventajas: configuración pequeña, generación integrada y menos código. Límite: el generador de altura proporciona un único tipo sólido bajo la superficie; no permite por sí solo diferenciar por capas los tres IDs de material requeridos aquí.

### VoxelGeneratorScript + FastNoiseLite

Permite implementar `_generate_block` y `_get_used_channels_mask`. El buffer de salida se genera por bloque; `VoxelTerrain` procesa bloques de 16×16×16. Voxel Tools ejecuta generadores en hilos de trabajo, por lo que no deben consultar el SceneTree ni usar APIs inseguras desde esos métodos.

Ventajas: permite escribir en canal `TYPE` césped, tierra y piedra según la profundidad, con semilla reproducible y sin dependencias adicionales. Coste: GDScript procesa los vóxeles del bloque y puede ser más lento que el generador nativo; el prototipo limita el cálculo a tres capas y chunks cercanos.

**Decisión inicial, sustituida tras la prueba real:** se intentó `VoxelGeneratorScript` por la necesidad de tres tipos de bloque, pero la CI con Godot 4.8 + Voxel Tools v1.7x no reconoció la clase base GDExtension durante la carga dinámica del script, incluso con `@tool`. La implementación vigente usa buffers de bloque, descrita en la sección 9.

## Malla, colisiones y jugador

- `VoxelMesherBlocky` combina modelos por chunks y elimina caras internas ocultas; la documentación indica que no hace greedy meshing.
- `VoxelBlockyLibrary` asigna índices: 0 aire, 1 césped, 2 tierra, 3 piedra.
- `VoxelTerrain` carga bloques según un `VoxelViewer` unido a la cámara; el visor solicita geometría y colisiones.
- `CharacterBody3D` con cápsula y `move_and_slide()` controla movimiento y colisiones.
- Los chunks y la distancia de visión inicial se mantienen modestos para una prueba móvil. Aún no existe un objetivo FPS ni un presupuesto de memoria aprobado.

## Controles táctiles

Se usan `InputEventScreenTouch` y `InputEventScreenDrag`. El índice de cada evento permite separar el dedo del joystick (región inferior izquierda) del dedo de cámara (mitad derecha). Para apuntado se utiliza `screen_relative`, delta sin escalar recomendado por Godot cuando cambia la escala de contenido. El HUD se dibuja mediante `Control`, sin imágenes externas. WASD y ratón quedan disponibles para depuración de escritorio.

## Renderizador

Godot 4.8 ofrece Mobile y Compatibility como alternativas relevantes para Android. Mobile reduce funciones frente a Forward+ y está optimizado para escenas sencillas en dispositivos con GPU moderna y Vulkan; Compatibility utiliza OpenGL y alcanza hardware móvil más antiguo, sujeto a las funciones soportadas.

Se configura Mobile solo para evaluar este prototipo en la ruta Vulkan ya probada. No se toma una decisión definitiva hasta comparar compatibilidad y rendimiento en los dispositivos objetivo.

## Validación automatizada

La escena comprueba las clases de Voxel Tools, crea el terreno, espera a que se procese el área inicial y lee muestras de los tres materiales. En headless termina con código 0; en Android permanece abierta. GitHub Actions exporta con Gradle, verifica ELF/ZIP de 16 KB, target SDK 36 y arranca en un emulador Android x86_64 de 16 KB. Estas pruebas no sustituyen la comprobación física de los controles, FPS, temperatura o consumo en el teléfono del director.

## Fuentes oficiales

- Voxel Tools Quick start: https://voxel-tools.readthedocs.io/en/latest/quick_start/
- Voxel Tools Blocky terrains: https://voxel-tools.readthedocs.io/en/latest/blocky_terrain/
- VoxelGeneratorScript: https://voxel-tools.readthedocs.io/en/latest/api/VoxelGeneratorScript/
- VoxelGeneratorNoise2D: https://voxel-tools.readthedocs.io/en/latest/api/VoxelGeneratorNoise2D/
- VoxelTerrain: https://voxel-tools.readthedocs.io/en/latest/api/VoxelTerrain/
- VoxelViewer: https://voxel-tools.readthedocs.io/en/latest/api/VoxelViewer/
- Godot InputEventScreenTouch: https://docs.godotengine.org/en/4.8/classes/class_inputeventscreentouch.html
- Godot InputEventScreenDrag: https://docs.godotengine.org/en/stable/classes/class_inputeventscreendrag.html
- Godot 4.8 renderers: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
- Godot 4.8 system requirements: https://docs.godotengine.org/en/4.8/about/system_requirements.html
