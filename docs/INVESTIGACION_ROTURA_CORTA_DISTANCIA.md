# Investigación técnica: rotura de vóxeles a corta distancia

> **Fecha:** 26 de diciembre de 2026.  
> **Contexto:** Android, Godot 4.8 y Voxel Tools GDExtension v1.7x.  
> **Reglas aprobadas:** vóxel de 1 × 1 × 1 m, personaje de 1,85 m, rotura por pulsación mantenida, alcance máximo de 8 bloques y sin botones exclusivos para romper/colocar.

## 1. Síntomas reportados

El director indicó dos comportamientos:
- El jugador no puede romper bloques cuando está cerca y debe alejarse para conseguirlo.
- A veces logra romper un primer bloque, pero luego no consigue romper los siguientes.

La escala del mundo y del personaje quedó aclarada en este mismo reporte: cada celda mide un metro cúbico y el personaje mide 1,85 m de alto.

## 2. Causa del bloqueo a corta distancia

El código anterior rechazaba un bloque si su AABB se intersectaba con otra AABB de protección del jugador. Esta zona medía:
- **1,04 m de ancho y 1,04 m de profundidad** (semiextensión horizontal de 0,52 m).
- **1,98 m de alto**, desde 0,18 m por debajo de los pies hasta 1,8 m por encima.
- La cápsula de colisión real, en cambio, tenía 0,68 m de diámetro (radio 0,34 m) y 1,8 m de alto.

Una celda que empieza a 0,5 m del eje del personaje queda fuera de la cápsula de radio 0,34 m, pero sí intersecta la caja artificial de 0,52 m. Como cada vóxel mide 1 m, este margen impedía romper precisamente el bloque que está pegado al costado del jugador.

La caja también mezclaba dos propósitos distintos: no atravesar el cuerpo y evitar romper el suelo de apoyo. La primera regla se conserva con la cápsula real; la segunda se retiró por decisión del director el 2026-12-26: el bloque bajo los pies se puede romper y el jugador cae por gravedad.

## 3. Alternativas evaluadas

### A. Mantener la AABB y reducir su semiextensión

Sería sencillo reducir 0,52 m hasta algo cercano a 0,34 m. Sin embargo, una caja sigue protegiendo también las esquinas. Una celda que solo roza una esquina de la caja se rechazaría aunque la cápsula circular no la toque.

**No elegida:** continúa produciendo falsos positivos en intersecciones diagonales.

### B. Consultar el motor de físicas en cada intento de rotura

Se podría realizar una consulta de formas sobre el espacio físico con la cápsula y el cubo del bloque. Es fiel al estado de físicas, pero añade consultas y dependencias del paso de física/colisión del chunk para una validación que se puede calcular analíticamente.

**No elegida:** es más compleja y no hace falta para una cápsula vertical y vóxeles cúbicos alineados.

### C. Distancia exacta entre el eje de la cápsula y la caja del vóxel

La cápsula vertical equivale a un segmento central de longitud `altura - 2 × radio`, ampliado por el radio. Se calcula la distancia mínima de ese segmento a la caja del vóxel. El bloque se considera intrusivo solo cuando esa distancia es menor que el radio. La tangencia exacta no se considera penetración.

**Elegida:** es una operación matemática corta, no necesita consultas de físicas, respeta el radio real y evita bloquear las esquinas vacías de la caja envolvente.

La protección del apoyo dejó de existir. La validación de rotura solo comprueba que el vóxel no atraviese la cápsula corporal; de este modo el bloque bajo los pies es editable y el jugador cae si se elimina.

## 4. Raycast de Voxel Tools

La documentación oficial especifica que `VoxelTool.raycast()`:
- recibe origen y dirección en coordenadas mundiales;
- devuelve el primer vóxel alcanzado mediante DDA;
- no necesita depender de los colliders físicos;
- entrega `VoxelRaycastResult.distance`, medida desde el origen del rayo hasta la superficie del cubo impactado, y `position`, el voxel seleccionado.

No se documenta una distancia mínima de selección. El código anterior ampliaba el rayo por la separación entre cámara y personaje y después comprobaba la distancia desde el jugador; la nueva corrección no reduce el alcance aprobado de 8 m ni cambia el sistema de selección por coordenada táctil.

Fuentes:
- Voxel Tools, API `VoxelTool.raycast()`: https://voxel-tools.readthedocs.io/en/latest/api/VoxelTool/
- Voxel Tools, `VoxelRaycastResult.distance` y `position`: https://voxel-tools.readthedocs.io/en/latest/api/VoxelRaycastResult/
- Voxel Tools, terreno blocky y selección de vóxeles: https://voxel-tools.readthedocs.io/en/latest/doc/source/blocky_terrain.html
- Godot, `CapsuleShape3D.height` (altura total incluyendo las semiesferas) y radio: https://docs.godotengine.org/en/stable/classes/class_capsuleshape3d.html

## 5. Dimensiones adoptadas

- Vóxel: **1 × 1 × 1 m**.
- Personaje: **1,85 m** de altura total.
- Cápsula: **1,85 m** de altura total y **0,34 m** de radio. El radio conserva el valor técnico ya utilizado; no supone una definición artística de la anchura del modelo.
- Cámara: **1,62 m** sobre la base del personaje; se conserva la altura de vista previa existente.

Godot documenta que `CapsuleShape3D.height` es la altura completa, incluidas ambas semiesferas. Por eso el centro de la cápsula se coloca a 0,925 m sobre la base del personaje.

## 6. Pruebas de regresión añadidas

La prueba headless:
1. Comprueba que la cápsula de la escena y la constante de altura miden 1,85 m.
2. Sitúa dos bloques contiguos a 0,5 m del eje del personaje, fuera del radio físico de 0,34 m.
3. Comprueba que el raycast selecciona el primer bloque desde la cámara.
4. Simula una pulsación mantenida hasta romper el primero.
5. Simula el arrastre del mismo contacto hacia la cara del bloque adyacente y verifica que el punto de interacción sigue al dedo.
6. Comprueba que el raycast selecciona el segundo bloque y que se rompe tras su propio intervalo, sin levantar el dedo.
7. Restaura los dos bloques y la transformación del jugador para no alterar el mundo inicial.
8. Coloca al jugador sobre un vóxel de prueba, rompe ese bloque de apoyo y verifica que pasa a aire; lo restaura inmediatamente y confirma que construir bajo el jugador en el aire sigue funcionando.

Marcadores:
- `VOXEL_PLAYER_SCALE_1_85M: PASS`
- `VOXEL_CLOSE_RANGE_BREAK: PASS`
- `VOXEL_CONTINUOUS_BREAK_SEQUENCE: PASS`

La CI Android debe exigir los mismos marcadores antes de publicar el APK. La validación automática no sustituye la prueba física: el director debe confirmar que puede picar los bloques pegados al personaje y continuar rompiendo bloques en su teléfono.


## 7. Addendum: pasar de un bloque a otro y romper el apoyo — 2026-12-26

La nueva observación del director identificó dos bloqueos independientes: el arrastre que debía cambiar el objetivo terminaba convertido en giro de cámara, y la protección del vóxel de apoyo impedía romper el bloque bajo los pies.

**Cambio adoptado:** el clasificador conserva el arrastre rápido de cámara antes de completar el toque breve (0,18 s). Una vez superado ese umbral, el dedo de edición cambia de fase: mantiene la propiedad del cursor y su posición actualiza el raycast. Un segundo dedo sigue controlando la cámara. Cada objetivo nuevo reinicia solo el temporizador del bloque, no la interacción completa.

Se elimina la protección especial del suelo de apoyo. La prueba mantiene la protección exacta de la cápsula: no puede romperse una celda que invada el cuerpo, pero sí la celda inferior cuyo límite superior queda debajo de la base.

**Pruebas añadidas:** VOXEL_DRAG_TO_ADJACENT_BREAK: PASS (mismo contacto, arrastre >18 px, raycast al vecino, rotura consecutiva) y VOXEL_PLAYER_SUPPORT_BREAK: PASS (bloque bajo los pies pasa a aire y se restaura tras la prueba).

API de entrada documentada por Godot:
- InputEventScreenDrag.index identifica el contacto y position proporciona su ubicación actual: https://docs.godotengine.org/en/4.8/classes/class_inputeventscreendrag.html
- InputEventScreenTouch.index identifica el contacto cuya pulsación/liberación se procesa: https://docs.godotengine.org/en/4.8/classes/class_inputeventscreentouch.html

La CI y el emulador deben pasar los dos marcadores nuevos. La confirmación final de la comodidad táctil sigue pendiente en el teléfono Android físico.

## 8. Resultado de CI y APK actual — 2026-12-26

La ejecución [GitHub Actions #38](https://github.com/ElFast-dev/Juego/actions/runs/51915501820) completó ambos trabajos con éxito. Los registros de Godot incluyen los marcadores VOXEL_DRAG_TO_ADJACENT_BREAK: PASS y VOXEL_PLAYER_SUPPORT_BREAK: PASS. El emulador Android API 36 x86_64 con páginas de 16 KB registró VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS.

APK DEBUG publicada: artefacto juego-android-exploration-debug, ID 17899895205, tamaño 171.163.907 bytes, SHA-256 a40e433f2c8237bb920465b0cebefcd4a89746ee0a50bac7f6e212da7a82a4d8. Retención hasta el 25 de enero de 2027. El ZIP pasó unzip -t y el archivo de checksum interno pasó sha256sum -c.

La CI valida la lógica y el arranque Android, pero la comodidad del arrastre y la caída al retirar el suelo aún requieren confirmación en un teléfono físico.