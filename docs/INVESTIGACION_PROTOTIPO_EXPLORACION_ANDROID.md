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


## 10. Corrección de aparición bajo el terreno

En la primera build física de exploración se observó que el jugador podía quedar bajo la superficie. La secuencia de arranque anterior añadía el `CharacterBody3D` con gravedad activa antes de insertar los bloques en `VoxelTerrain`. Mientras se procesaban mallas y colisiones, el cuerpo podía caer sin encontrar suelo.

La documentación de Voxel Tools indica que las colisiones se construyen junto con la malla y que `is_area_meshed()` solo informa del estado del procesamiento de malla; no garantiza por sí solo que una consulta física encuentre suelo en el punto de aparición.

**Corrección técnica aplicada:**
1. Desactivar `_physics_process` del jugador antes de añadirlo a la escena y mantener su velocidad en cero.
2. Generar e insertar los 18 bloques y esperar a que el área inicial esté procesada.
3. Verificar césped, tierra y piedra mediante lectura de VoxelTool.
4. Ejecutar raycasts verticales en el punto de aparición, excluyendo el RID del propio jugador y filtrando la capa de colisión del terreno.
5. Solo cuando el raycast encuentra la superficie, colocar la base de la cápsula 0,06 unidades por encima del contacto, poner la velocidad a cero y reactivar el movimiento/gravedad.
6. Fallar la prueba de CI si no aparece una colisión real bajo el jugador.

El log debe contener `VOXEL_PLAYER_SPAWN_COLLISION: PASS`. El smoke test Android también exige este marcador, para no aceptar una build que simplemente arranque pero deje al jugador sin suelo.

La ejecución [GitHub Actions 51887459720](https://github.com/ElFast-dev/Juego/actions/runs/51887459720) completó ambos jobs con `success`. El log registra `VOXEL_PLAYER_SPAWN_COLLISION: PASS` en headless y en la ejecución Android; el emulador de 16 KB concluyó `VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS`. La APK resultante tiene SHA-256 `76ed1fa18e8d61320659b47e5db2d5da8bc77e6b7d6cbf36d6f8e5b821de87f0`.


## 11. Procesado de mallas iniciales y salto

### Espera de mallas: alternativas y decisión

Se compararon tres enfoques para evitar enseñar bloques mientras sus mallas siguen procesándose:

1. Demora fija: sencilla, pero depende de la velocidad del dispositivo y no demuestra que el terreno esté listo. Se descarta como criterio de aceptación.
2. Esperar solo el chunk del punto de aparición: protege el spawn, pero deja que otros chunks visibles aparezcan después. Es insuficiente para el problema reportado.
3. Consultar `VoxelTerrain.is_area_meshed()` sobre el volumen inicial completo: usa el estado real del mesher y es la opción adoptada para este mapa finito.

El mapa inicial tiene límites de 48×32×48 vóxeles y 18 bloques de 16³. El `VoxelViewer` usa distancia 40, igual al límite máximo configurado en el terreno, para incluir los centros de los bloques de este parche. El terreno inicia con `visible = false`; se muestra después de que `is_area_meshed()` confirma el procesamiento de todo `VoxelTerrain.bounds`. Después se ejecuta el raycast independiente del punto de aparición: el indicador de malla no sustituye la verificación de colisión física.

Esta espera completa es adecuada para el prototipo acotado. No debe trasladarse sin cambios a un mundo infinito o con streaming: en ese escenario se necesitará esperar solo la región de carga inicial alrededor del jugador y gestionar progresivamente los chunks que entren en el campo de visión.

### Salto táctil y escritorio

El jugador conserva su movimiento horizontal y gravedad. Se añade un impulso vertical único cuando `CharacterBody3D.is_on_floor()` confirma contacto con el suelo. El mismo indicador de solicitud lo alimentan la barra espaciadora (escritorio) y un botón vectorial dibujado en la esquina inferior derecha (Android). No hay salto doble ni tolerancia adicional de salto.

El botón tiene un área táctil algo mayor que el círculo visible para facilitar el uso. Esa área se separa del dedo asignado a la cámara; la cámara sigue respondiendo al arrastre en el resto de la mitad derecha. Se eliminan los rótulos de ayuda y no se incorporan imágenes ni dependencias.

### Verificación automatizada añadida

- Headless: confirma que el punto central del botón queda dentro de su hitbox y una posición externa queda fuera.
- Headless y Android: simula una pulsación de espacio y una solicitud de salto táctil y exige el marcador `VOXEL_MOBILE_CONTROLS: PASS`.
- Headless y Android: exige `VOXEL_INITIAL_TERRAIN_MESHES: PASS`, `VOXEL_PLAYER_SPAWN_COLLISION: PASS` y `VOXEL_EXPLORATION_PROTOTYPE: PASS`.
- Android: el smoke test espera esos marcadores en Logcat antes de considerar válida la APK.

### Fuentes oficiales consultadas el 2026-12-25

- Voxel Tools `VoxelTerrain`: `is_area_meshed()` informa que un área terminó el procesamiento de meshing y es el criterio apropiado si el juego necesita geometría o colisionadores: https://voxel-tools.readthedocs.io/en/latest/api/VoxelTerrain/
- Voxel Tools `VoxelViewer`: `view_distance` determina hasta dónde se generan vóxeles, y `requires_visuals` solicita la creación de mallas: https://voxel-tools.readthedocs.io/en/latest/api/VoxelViewer/
- Godot `CharacterBody3D`: `is_on_floor()` permite limitar el salto al contacto con una superficie: https://docs.godotengine.org/en/4.8/classes/class_characterbody3d.html
- Godot, tutorial de salto en 3D: https://docs.godotengine.org/en/4.8/getting_started/first_3d_game/06.jump_and_squash.html


## 12. Validación física final de carga y controles

El director confirmó el 2026-12-25 que la APK DEBUG del artefacto `17890698238` (workflow `51893144729`) funciona correctamente en su teléfono Android. Quedaron aceptados físicamente el procesamiento del terreno antes de mostrarlo, el botón de salto y la retirada de los textos de ayuda. Esta confirmación complementa las pruebas headless y el emulador Android API 36 x86_64 de 16 KB; no aporta mediciones de FPS, memoria, temperatura o batería.


## 13. Cierre de validación física del prototipo

El director confirmó el 2026-12-25 que probó en su teléfono la APK del artefacto `17890698238` y que todo funciona correctamente. Esto incluye la carga del terreno sin mostrar los bloques a medio procesar, el salto táctil y la retirada de los textos de ayuda. El prototipo de exploración queda validado en CI (workflow `51893144729`) y en el dispositivo físico del director. No se han realizado mediciones de FPS, RAM, temperatura o batería.


## 14. Investigación: interacción directa con bloques

**Requisitos confirmados por el director**
- No usar botones separados para romper y colocar.
- Romper mediante pulsación mantenida sobre un bloque.
- El objetivo de rotura debe volver a calcularse mientras la pulsación está activa. Si la vista cambia y otro bloque queda bajo el punto de interacción, ese bloque nuevo pasa a ser el objetivo.
- Colocar el bloque seleccionado en la celda adyacente a la cara tocada.
- Diferenciar un toque breve para colocar de una pulsación mantenida para romper; no incorporar un selector ni inventario hasta que se apruebe ese sistema.

**Alternativas técnicas comparadas**
1. `VoxelTool.raycast()` + `VoxelRaycastResult`: recomendado. El rayo voxel usa DDA y devuelve la coordenada del voxel impactado (`position`) y la del voxel inmediatamente anterior al impacto (`previous_position`), que en terreno cúbico es justamente la celda de colocación junto a la cara apuntada. Es más preciso para selección de vóxeles que un rayo de físicas genérico.
2. Raycast de físicas contra las colisiones del chunk: sirve para localizar una superficie, pero exige convertir el punto/normales de colisión a coordenadas voxel y es más dependiente del estado de las colisiones generadas. No aporta ventaja frente al raycast dedicado de Voxel Tools en este terreno.
3. Fijar el voxel de inicio al comenzar la pulsación: descartado porque no cumple el requisito del director de cambiar el objetivo cuando la vista se mueve.

**Flujo propuesto para la implementación**
- Obtener el rayo desde el punto de contacto en pantalla con `Camera3D.project_ray_origin()` y `project_ray_normal()`.
- Durante una pulsación mantenida, recalcular en cada actualización el rayo y consultar `VoxelTool.raycast()`; al cambiar el voxel objetivo, reiniciar el progreso del bloque anterior y empezar a trabajar sobre el nuevo.
- Para colocar, usar el `previous_position` del resultado del raycast. Comprobar que la celda destino esté dentro de los límites del terreno, cargada/editable, vacía y no interseque al jugador antes de escribirla.
- Escribir un solo voxel mediante `VoxelTool.set_voxel()`. La documentación de rendimiento de Voxel Tools indica que una edición aislada de un bloque es un uso adecuado de esta API y programa la actualización de malla/collision del área modificada.
- Conservar el gesto de arrastre existente para mirar, usando la misma identificación táctil mientras la acción está activa. Godot expone el ID de cada dedo en `InputEventScreenTouch`/`InputEventScreenDrag` y `screen_relative` para el movimiento de cámara sin escalado por resolución.
- Mantener un rayo actualizado en `_physics_process` para que la selección cambie conforme a la cámara actual; no consultar el espacio de físicas desde el manejador `_input`.

**Parámetros provisionales de implementación**
- Bloque inicial: césped, ID 1, confirmado por el director.
- Alcance máximo: 6 unidades desde el origen del rayo de cámara, configurable en una constante; valor temporal para probar la limitación común de romper/colocar. No se considera cifra definitiva de diseño.
- Umbral de rotura: 0,7 segundos sobre el mismo voxel; al cambiar el objetivo, el progreso vuelve a cero. Valor temporal de la prueba.
- El toque corto coloca; mantener la pulsación rompe. Un desplazamiento del dedo superior a 18 píxeles cancela la interpretación de toque corto para que un gesto de cámara no coloque accidentalmente.

**Pendiente de ajuste del director**
- Confirmar con la prueba en teléfono si el alcance de 6 unidades y el umbral de 0,7 segundos son adecuados.
- Duración diferenciada por material e indicador visual de progreso no se incorporan a esta prueba.

**Fuentes oficiales consultadas el 2026-12-25**
- Voxel Tools `VoxelTool`: https://voxel-tools.readthedocs.io/en/latest/api/VoxelTool/
- Voxel Tools `VoxelRaycastResult`: https://voxel-tools.readthedocs.io/en/latest/api/VoxelRaycastResult/
- Voxel Tools `VoxelToolTerrain`: https://voxel-tools.readthedocs.io/en/latest/api/VoxelToolTerrain/
- Voxel Tools performance/editing voxels efficiently: https://voxel-tools.readthedocs.io/en/latest/performance/
- Godot 4.8 `Camera3D.project_ray_origin()` / `project_ray_normal()`: https://docs.godotengine.org/en/4.8/classes/class_camera3d.html
- Godot 4.8 `InputEventScreenTouch`: https://docs.godotengine.org/en/4.8/classes/class_inputeventscreentouch.html
- Godot `InputEventScreenDrag.screen_relative`: https://docs.godotengine.org/en/stable/classes/class_inputeventscreendrag.html


## 15. Selección táctil en coordenadas de pantalla y bloque inicial

**Decisiones confirmadas por el director**
- Bloque inicial para colocar: césped, ID de Voxel Tools `1`.
- El objetivo no se obtiene de una mira fija en el centro. Se obtiene desde la coordenada exacta del contacto táctil (`InputEventScreenTouch.position`) en cualquier zona disponible de la pantalla.
- Tanto romper como colocar deben tener un alcance máximo desde el jugador. El valor numérico no se ha decidido y debe quedar como parámetro configurable, no como una cifra arbitraria.
- Se mantiene el gesto aprobado: toque breve para colocar el bloque seleccionado en `previous_position`; pulsación mantenida para romper el bloque indicado por el rayo; al mover la vista mientras se mantiene, el objetivo se recalcula.
- No crear botones separados para romper/colocar.

**Implicación para la arquitectura de entrada existente**
El prototipo actual reserva una región inferior izquierda para el joystick y una región inferior derecha para el botón de salto. El resto de la pantalla utiliza el arrastre derecho para orientar la cámara. La implementación deberá derivar el rayo de interacción de la posición real del dedo que inició la interacción, y actualizarlo mientras la cámara cambia. No se debe convertir el joystick ni el salto en gestos de edición por accidente. La prioridad exacta cuando un toque cae encima de esos controles necesita confirmación del director antes de cerrar el mapeo táctil.

**Límite de alcance**
No se introduce inventario ni selector de materiales; el césped es una selección fija solo para esta prueba inicial. El alcance máximo se mantiene pendiente hasta que el director elija la distancia. La prueba deberá verificar que ningún rayo permite romper o colocar fuera del rango configurado.


## 16. Aclaración de interacción desde cualquier punto táctil

El director especificó que romper o colocar no debe usar botones dedicados ni una mira fija. El contacto inicial en una zona de pantalla que no esté ocupada por los controles existentes define el punto de selección. El joystick y botón de salto conservan sus áreas táctiles.

El primer dedo es el cursor de mundo. Mientras se mantiene pulsado, el script calcula cada frame un rayo desde \`Camera3D.project_ray_origin(punto)\` y \`project_ray_normal(punto)\`. Un segundo dedo puede controlar la cámara y, por tanto, cambiar el voxel que cruza el rayo del primer dedo. En un gesto de arrastre iniciado en la mitad derecha, ese mismo dedo también puede mover la vista y el punto de contacto.

Para reducir operaciones accidentales:
- Un toque de menos de 0,7 segundos, sin desplazar el dedo más de 18 píxeles, se interpreta como colocación.
- Una pulsación mantenida de 0,7 segundos sobre el mismo voxel lo rompe.
- Cada cambio de \`VoxelRaycastResult.position\` reinicia el tiempo de rotura para el objetivo nuevo.
- Ambas operaciones usan un alcance aprobado de 8 unidades desde el jugador; se resta la separación cuerpo-cámara del máximo permitido por el raycast.
- Antes de escribir se valida el límite del mundo, estado editable/cargado, ocupación de destino e intersección con el jugador.

El director eligió césped (ID 1) como material inicial. No se añadieron selector ni inventario.


## 17. Validación automatizada de la interacción directa y APK

La ejecución [GitHub Actions 51899076529](https://github.com/ElFast-dev/Juego/actions/runs/51899076529), commit \`227cf32\`, completó ambos jobs con \`success\`: Gradle/emulador Android y validación estática desde runner ARM64.

**Pruebas headless**
- \`VOXEL_MOBILE_CONTROLS: PASS\`: regiones del joystick, salto y zona táctil libre.
- \`VOXEL_BLOCK_INTERACTION: PASS\`: raycast al bloque conocido, \`position\` y \`previous_position\`, alcance, rotura de una muestra y colocación de césped ID 1.
- \`VOXEL_EDITED_TERRAIN_MESHES: PASS\`: el terreno terminó de regenerar las mallas después de las ediciones de prueba.
- \`VOXEL_PLAYER_SPAWN_COLLISION: PASS\` y \`VOXEL_EXPLORATION_PROTOTYPE: PASS\`.

El test de edición restaura la muestra de piedra que rompe y elimina el césped temporal que coloca; no deja cambios persistentes en el mundo de prueba.

**Prueba Android**
El emulador API 36 x86_64 confirmó \`PAGE_SIZE=16384\`, instaló y abrió la APK, y el smoke test terminó con \`VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS\`.

**APK DEBUG**
- Artefacto: \`juego-android-exploration-debug\`, ID \`17892973062\`.
- Archivo: \`juego-android-exploration-debug.apk\`.
- Tamaño: 171.153.775 bytes.
- SHA-256: \`d280e1f86091171941df6e873090e64d8fd234f6606abf074bf3bf384becba4e\`.
- ABI ARM64-v8a y x86_64; target SDK 36; seis bibliotecas nativas sin compresión y ELF compatibles con 16 KB.
- ZIP y APK pasaron la prueba de integridad; \`sha256sum -c\` devolvió \`OK\`.
- Retención del artefacto hasta el 25 de enero de 2027.

**Validación física pendiente:** el director debe probar en su teléfono la precisión del punto de contacto, el cambio de objetivo al mover la vista, la colocación, la rotura, el alcance y el umbral de 0,7 segundos.


## 18. Investigación y corrección de cinco incidencias de interacción (2026-12-26)

### 18.1 Colocación accidental al caminar o saltar
La colocación anterior se activaba al liberar cualquier pulsación antes del umbral de rotura (0,7 s). Además, el joystick solo reservaba el círculo dibujado, dejando parte de la zona funcional inferior izquierda disponible para iniciar interacción con bloques.

Corrección:
- Reservar la región inferior izquierda completa de movimiento.
- Marcar una interacción si durante ella se usa joystick o salto.
- Permitir colocar únicamente si el jugador está en el suelo, quieto y sin teclado, joystick o salto.
- Rechazar la colocación si el dedo se desplaza como gesto de cámara.
- Mantener el resto de la pantalla libre de controles como superficie de interacción.

### 18.2 Cancelación rápida de rotura que colocaba un bloque
Se separan tres intervalos:
- \`0–0,18 s\`: toque deliberado para colocar, solo si se cumplen las condiciones de quietud y no hay arrastre.
- \`0,18–0,7 s\`: cancelar; no se coloca ni se rompe.
- \`0,7 s o más\`: rotura del voxel que haya permanecido como objetivo el tiempo necesario.

Un \`InputEventScreenTouch.canceled\` cancela la interacción por completo y nunca coloca. Godot documenta el índice independiente por dedo, la posición, el estado cancelado y el evento de long press para eventos multitáctiles en Android/iOS: https://docs.godotengine.org/en/4.8/classes/class_inputeventscreentouch.html

### 18.3 Huecos visuales al romper un bloque
El issue #57 de Voxel Tools explica que el remallado de bloques vecinos es asíncrono; en una intersección pueden actualizarse hasta ocho bloques y sus mallas no tienen por qué llegar en el mismo frame. Por ello puede verse el interior de un bloque vecino durante la actualización. El mantenedor sugiere una instancia temporal de la malla cúbica del bloque durante un frame como mitigación para retirar un único bloque: https://github.com/Zylann/godot_voxel/issues/57

Se adopta esa mitigación en esta prueba:
- Antes de escribir aire, crear una copia visual cúbica de un voxel con el color del bloque retirado.
- Mantenerla durante dos frames renderizados y retirarla después.
- Bloquear la eliminación del voxel que intersecta la cápsula del jugador o el volumen inmediatamente bajo sus pies, para evitar perder apoyo durante la actualización de colisiones.

Es una mitigación visual para edición aislada de bloques; no es una solución universal para operaciones que editen muchos bloques a la vez. Requiere confirmación visual en el teléfono físico.

### 18.4 Aumentar el alcance a 8 bloques
El alcance común aprobado para romper y colocar pasa a 8 unidades desde el jugador. El rayo nace en la cámara, por lo que el código extiende la consulta por la separación entre cámara y cuerpo y luego valida la distancia euclídea real desde la posición del jugador hasta la superficie alcanzada.

### 18.5 Recuperación de la cámara al soltar el segundo dedo
Godot asigna un índice independiente a cada dedo en \`InputEventScreenTouch\`. Cuando el segundo dedo toma temporalmente el control de cámara y se libera, el dedo que sigue manteniendo la interacción vuelve a ser asignado como control de vista. La interacción con el voxel permanece activa.

### Pruebas añadidas
- Toque de 0,12 s permite colocar; 0,35 s cancela.
- Usar movimiento/joystick o estar en el aire impide colocar.
- La región táctil del joystick reserva la zona inferior izquierda; las zonas libres permanecen disponibles.
- Al liberar el segundo dedo se restaura el ID del dedo que aún mantiene la interacción.
- Alcance exacto de 8 unidades.
- Se crea la cobertura visual temporal al romper y no se permite romper el bloque que sostiene al jugador.
- CI exige \`VOXEL_INPUT_GESTURE_REGRESSIONS: PASS\`, \`VOXEL_BREAK_VISUAL_COVER: PASS\` y \`VOXEL_PLAYER_SUPPORT_PROTECTION: PASS\`.

### Fuentes consultadas
- Godot 4.8 \`InputEventScreenTouch\`: https://docs.godotengine.org/en/4.8/classes/class_inputeventscreentouch.html
- Godot 4.8 \`RenderingServer.frame_post_draw\`: https://docs.godotengine.org/en/4.8/classes/class_renderingserver.html
- Voxel Tools \`VoxelTool\`: https://voxel-tools.readthedocs.io/en/latest/api/VoxelTool/
- Voxel Tools, issue #57 del mantenedor sobre huecos transitorios de remallado asíncrono y uso de una malla temporal: https://github.com/Zylann/godot_voxel/issues/57


## 19. Resultado de validación de las correcciones (2026-12-26)

La ejecución [GitHub Actions 51904717583](https://github.com/ElFast-dev/Juego/actions/runs/51904717583), commit \`471ef5ed\`, completó ambos jobs con \`success\`: validación estática en runner ARM64 y exportación/instalación en emulador Android API 36 x86_64 de 16 KB.

**Resultados headless y Android**
- \`VOXEL_INPUT_GESTURE_REGRESSIONS: PASS\`: toque corto, intervalo intermedio cancelado, movimiento/salto bloquean colocación y el dedo de interacción recupera la cámara al soltar el segundo.
- \`VOXEL_BREAK_VISUAL_COVER: PASS\`: la rotura convierte el voxel a aire y crea la cobertura visual temporal durante dos frames renderizados.
- \`VOXEL_PLAYER_SUPPORT_PROTECTION: PASS\`: con el jugador posicionado sobre el voxel de apoyo, la protección detecta la intersección y evita romper el césped (ID 1).
- \`VOXEL_BLOCK_INTERACTION: PASS\` y \`VOXEL_EDITED_TERRAIN_MESHES: PASS\`.
- Emulador: \`PAGE_SIZE=16384\`, instalación/arranque y \`VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS\`.

**Diagnóstico reproducible de Android**
La muestra de piedra (ID 3) estaba editable y fuera del área protegida; la función de rotura devolvió \`true\`, el ID inmediato y posterior fue 0 (aire) y el recuento de coberturas temporales pasó de 0 a 1. Para la muestra de apoyo, \`overlaps_player=true\`, la rotura devolvió \`false\` y el bloque conservó ID 1.

**APK DEBUG**
- Artefacto: \`juego-android-exploration-debug\`, ID \`17895685569\`.
- Archivo: \`juego-android-exploration-debug.apk\`, **171.160.183 bytes**.
- SHA-256: \`80376b879fd768e9a64be5f9116eaac6bed154e97982d2634460bfb3877c6be1\`.
- ABI ARM64-v8a y x86_64; target SDK 36; seis bibliotecas nativas sin compresión y ELF compatibles con 16 KB.
- ZIP y APK pasaron la prueba de integridad; \`sha256sum -c\` devolvió \`OK\`.
- Retención hasta el 25 de enero de 2027.

**Validación física pendiente:** la cobertura de dos frames mitiga el remallado de una edición individual, pero el director debe confirmar visualmente en su dispositivo que el hueco desaparece, además de probar los gestos, alcance y recuperación de cámara.
