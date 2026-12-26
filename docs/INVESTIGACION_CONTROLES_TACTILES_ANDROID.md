# Investigación comparativa: controles táctiles para juegos voxel y sandbox en Android

> **Consulta:** 26 de diciembre de 2026.  
> **Propósito:** mejorar los controles táctiles del prototipo Android sin cambiar sus reglas aprobadas: selección por el punto exacto del dedo, toque para colocar, pulsación mantenida para romper, joystick y salto existentes, sin botones separados para romper/colocar.

## 1. Resumen ejecutivo

La documentación de varios juegos muestra tres patrones de control relevantes:

1. **Interacción contextual directa:** el jugador toca el mundo para interactuar; mantener la pulsación permite excavar o romper. Minecraft Bedrock y Luanti documentan variantes de este patrón.
2. **Movimiento y cámara en zonas diferentes:** el joystick queda en la parte inferior izquierda, mientras un área libre de la pantalla controla la vista. Roblox documenta esta separación de forma explícita; Minecraft Bedrock también utiliza el arrastre fuera del joystick.
3. **Modo de interacción con mira y acciones separadas:** Minecraft Bedrock ofrece un modo alternativo de mira/crosshair con botones. Da mayor separación entre apuntado y acción, pero no coincide con la decisión del director de no añadir botones dedicados para romper/colocar.

La principal lección no es añadir más botones. Es distinguir el toque breve, el arrastre rápido para mirar y la pulsación mantenida para minar. Tras probar la primera implementación, el director pidió que el mismo dedo de una pulsación mantenida pueda **mover el cursor y girar la cámara simultáneamente**; esta revisión sustituye la exclusividad anterior del dedo minero. El segundo dedo también sigue disponible para controlar la cámara.

La implementación mantiene la coordenada absoluta de contacto como cursor y aplica el delta `screen_relative` al movimiento de cámara durante la minería. Así el raycast usa tanto la nueva posición de pantalla como la orientación resultante y puede pasar a un bloque adyacente sin levantar el dedo.

## 2. Comparación de juegos y sistemas

### 2.1 Minecraft Bedrock para Android

Minecraft Bedrock documenta varios modos táctiles y ha tenido que corregir varias veces la coordinación entre pulsaciones, gestos de cámara, botones táctiles y rotura retardada. En sus notas oficiales de la versión 1.19.50 señala una mejora expresa en la forma en que las pulsaciones de botones y el movimiento de cámara trabajan conjuntamente; también expone la opción de rotura retardada en creativo. Esto confirma que la interferencia entre mirar y pulsar para interactuar es un problema real de diseño, no una peculiaridad de nuestro prototipo.

- **Joystick y toque para interactuar:** joystick para desplazarse; el resto de la pantalla permite mirar; tocar y mantener sobre bloques realiza la interacción.
- **D-pad y toque para interactuar:** cambia el control de movimiento, pero mantiene la vista por arrastre y la interacción contextual.
- **Joystick y mira/crosshair:** se apunta con una mira y se usan controles separados para interactuar.
- Los controles de pantalla se pueden personalizar en ubicación, tamaño y opacidad. También hay opciones de sensibilidad y de rotura retardada en determinados contextos.

**Qué aporta:** demuestra que el enfoque de toque directo y pulsación mantenida es una solución consolidada para mundos de bloques, pero también que algunos jugadores se benefician de separar apuntado y acción. Los ajustes de tamaño y posición son importantes para adaptarse a distintos tamaños de pantalla.

**Qué no debemos copiar:** el modo de mira con botones de romper/colocar contradice la decisión aprobada para este juego. Tampoco se deben añadir controles solo por reproducir el HUD de Minecraft.

Fuentes:
- Mojang, actualización oficial de Bedrock 1.19.50, donde se anunció la nueva familia de controles táctiles: https://www.minecraft.net/en-us/article/1-19-50-update-available-bedrock
- Minecraft Wiki, descripción de los modos de control y personalización: https://minecraft.wiki/w/Controls
- Minecraft Wiki, opciones táctiles y delayed block breaking: https://minecraft.wiki/w/Settings

### 2.2 Luanti (antes Minetest), juego voxel de código abierto

La documentación oficial de Android de Luanti describe:

- Deslizar el dedo por la pantalla para mirar.
- Toque para colocar un nodo, golpear un objeto o usar el elemento seleccionado.
- Pulsación larga para excavar un nodo o usar el elemento seleccionado.
- Joystick en la zona inferior izquierda y controles de salto/agacharse en la parte inferior derecha.
- La documentación advierte que algunos dispositivos Android antiguos solo admiten dos puntos táctiles simultáneos, por lo que ciertas combinaciones de tres contactos pueden ser imposibles.

Los ajustes del proyecto documentan un umbral de movimiento de **20 píxeles** y un retardo predeterminado de pulsación larga de **400 ms**, ambos configurables. Mojang, por su parte, elevó a **800 ms** la demora para romper el primer bloque en un modo táctil de creativo de Minecraft Bedrock 1.19.40, precisamente para reducir roturas accidentales.

**Qué aporta:** es una referencia especialmente cercana porque también es un juego voxel. Confirma que distinguir toque de pulsación larga funciona en Android y aporta valores comparativos para el umbral de movimiento y la duración de la pulsación larga. Su advertencia sobre dos puntos táctiles es importante para no diseñar una acción básica que dependa de tres dedos.

**Qué debemos tratar con cuidado:** el esquema de Luanti ha evolucionado entre versiones; su documentación advierte que parte de la tabla de controles puede estar desactualizada. Sus parámetros son referencias comparativas, no números que deban copiarse sin probarlos en este teléfono.

Fuentes oficiales:
- Luanti, controles Android: https://github.com/luanti-org/luanti/blob/master/doc/android.md
- Luanti, controles para jugadores móviles: https://docs.luanti.org/for-players/controls/
- Luanti, tipos de ajustes táctiles, umbral de movimiento y retardo long-tap: https://github.com/luanti-org/luanti/blob/master/builtin/settingtypes.txt
- Mojang, notas oficiales Minecraft Bedrock 1.19.40 (rotura inicial retardada a 800 ms): https://feedback.minecraft.net/hc/en-us/articles/10108618123405-Minecraft-1-19-40-Bedrock
- Mojang, notas oficiales Minecraft Bedrock 1.19.50 (mejora de coordinación entre pulsaciones y cámara): https://feedback.minecraft.net/hc/en-us/articles/10833168748557-Minecraft-1-19-50-Bedrock
- Luanti, configuración de interacción táctil: https://github.com/luanti-org/luanti/blob/master/minetest.conf.example

### 2.3 Roblox en dispositivos móviles

La guía oficial de Roblox para jugar en móvil recomienda:

- Arrastrar en la zona inferior izquierda para moverse.
- Pulsar el botón de salto de la parte inferior derecha.
- Arrastrar la zona central para rotar la cámara.

**Qué aporta:** es una descripción clara de la separación espacial entre movimiento, salto y cámara. La zona de cámara se entiende como una superficie de arrastre independiente, en vez de hacer que el joystick o un gesto de acción se conviertan accidentalmente en cámara.

**Qué no aporta:** Roblox contiene experiencias con reglas diferentes; su guía no prescribe una mecánica universal de romper y colocar bloques.

Fuente oficial:
- Roblox Creator Hub, controles móviles: https://create.roblox.com/docs/education/educator-onboarding/2-playing-on-roblox

### 2.4 Mini World: CREATA

La wiki de Mini World documenta de forma explícita:
- Joystick izquierdo para avanzar, retroceder y desplazarse lateralmente.
- Deslizar la pantalla para orientar la cámara.
- Mantener pulsado un bloque para romperlo y recogerlo.
- Tocar el suelo para colocar el bloque seleccionado.
- La opción de sensibilidad de cámara y salto automático; también documenta un ajuste para bloquear la dirección de la vista.

**Qué aporta:** es una referencia directa de sandbox voxel móvil con el mismo repertorio de movimientos. Confirma que romper con pulsación larga y colocar con un toque puede coexistir con joystick y cámara por deslizamiento. El ajuste de sensibilidad también respalda ofrecer afinación de cámara como posible ajuste posterior.

**Limitación:** la wiki de juego no especifica de forma rigurosa cómo arbitra las colisiones entre un dedo que rompe y otro que mueve la cámara, ni qué combinaciones multitáctiles admite cada modelo de teléfono.

Fuentes:
- Mini World Wiki, reglas básicas de control: https://wiki.miniworldgame.com/doku.php?id=survival_mode%3Agameplay%3Abasic_control_rules
- Mini World Wiki, ajustes de control y sensibilidad: https://wiki.miniworldgame.com/game%3Asettings

### 2.5 Terraria para móviles

La tabla de controles de Terraria describe el uso contextual de la pantalla: tocar una vez para interactuar con elementos del mundo y mantener para usar herramientas o armas. Su interfaz es bidimensional y no se puede trasladar directamente a la cámara en primera persona de este prototipo.

**Qué aporta:** respalda la distinción entre una interacción breve y una acción sostenida, sin necesitar que todas las acciones se asignen a botones independientes.

**Limitación de la fuente:** la propia página oficial de la comunidad advierte que parte de la sección móvil necesita actualización. Por ello se utiliza como referencia secundaria de patrón, no como especificación exacta del HUD actual.

Fuente:
- Terraria Wiki, controles: https://terraria.wiki.gg/wiki/Key_bindings

### 2.6 Block Craft 3D

Una reseña independiente describe un joystick digital a la izquierda, cámara a la derecha y salto mediante toque. La misma reseña critica que la vista y el movimiento se sienten imprecisos o demasiado flotantes en determinadas situaciones de construcción.

**Qué aporta:** recuerda que disponer de un joystick y una zona de cámara no basta; la sensibilidad, el umbral de arrastre y la respuesta de la cámara afectan directamente la precisión al construir en altura.

**Limitación:** es una reseña de terceros, no documentación técnica del desarrollador ni prueba controlada en todos los dispositivos.

Fuente:
- Reseña de Block Craft 3D: https://www.download-free-games.com/mobile/block-craft-3d

### 2.7 Qué enseñan los comentarios de jugadores

Las discusiones de jugadores de Minecraft móvil reflejan una tensión recurrente: los controles de toque directo permiten apuntar y colocar en cualquier punto, pero el mismo espacio puede usarse para girar la cámara y provocar acciones involuntarias. Los controles divididos facilitan ciertas construcciones de precisión, aunque a algunos jugadores les resultan menos naturales.

Estas opiniones no son pruebas de laboratorio y varían por persona y dispositivo. Sirven para identificar los conflictos que deben probarse: apuntar, mirar, moverse, saltar y colocar al mismo tiempo.

Referencia comunitaria:
- Debate sobre los modos táctiles de Minecraft: https://www.reddit.com/r/Minecraft/comments/1ak0vc5/what_is_the_best_controls_in_minecraft_pocket/

## 3. Patrones y compromisos técnicos

| Patrón | Ventaja | Riesgo o coste |
|---|---|---|
| Toque para colocar y mantener para romper | Directo y natural en mundos voxel; no requiere botones de edición | Un toque accidental puede colocar; una pulsación larga puede confundirse con arrastre de cámara |
| Joystick fijo + cámara por arrastre en área libre | Roles fáciles de aprender; movimiento y vista no compiten por el mismo dedo | Un arrastre iniciado sobre un bloque debe distinguirse de la pulsación de romper |
| Dedo de edición + segundo dedo de cámara | Permite seguir rompiendo mientras se cambia la vista; el objetivo puede actualizarse sin mover el dedo que mantiene la acción | Usa multitáctil; puede requerir un tercer contacto si también se mantiene el joystick |
| Mira fija + botones separados | Apuntado y acción quedan desacoplados | Añade botones y cambia el diseño aprobado; no se adopta |

### 3.1 Duraciones y umbral de movimiento

Luanti documenta 20 px como umbral de movimiento y 400 ms como retardo predeterminado de long-tap. Minecraft Bedrock ofrece una opción de rotura retardada en contextos compatibles. Los valores no son universales: varían con la densidad de píxeles, la resolución, la frecuencia de muestreo del panel y la comodidad del jugador.

En este proyecto se conserva por ahora:
- **18 px** como umbral de movimiento. Antes de 0,18 s un arrastre rápido puede pasar a cámara y cancelar el toque; después de ese tiempo, el mismo dedo mueve el cursor de minería y la cámara simultáneamente.
- **0,18 s** como duración máxima provisional para colocar.
- **0,18–0,7 s** como intervalo de cancelación.
- **0,7 s** (700 ms) de permanencia sobre el mismo voxel para romper: queda entre los 400 ms de Luanti y los 800 ms utilizados por Minecraft Bedrock en su modo creativo para reducir roturas accidentales.

La duración de 0,7 s todavía debe comprobarse físicamente. Una comparación futura de 0,4–0,5 s sería una propuesta de afinación, no una decisión ya adoptada.

### 3.2 Límite de puntos táctiles

Luanti advierte que algunos teléfonos antiguos solo admiten dos contactos simultáneos. Por lo tanto, las acciones básicas deben poder combinarse con dos dedos: por ejemplo, joystick + toque de colocación, o dedo de rotura + dedo de cámara. La combinación de movimiento + rotura + cámara puede necesitar tres puntos táctiles; el juego no debe depender de ella para poder jugar.

### 3.3 Manejo de eventos en Godot

Godot proporciona un índice independiente para cada contacto táctil y distingue eventos de pulsación, liberación y cancelación. Los eventos de arrastre conservan el índice del dedo y proporcionan `screen_relative`, útil para mover la cámara sin que el delta dependa del escalado de la interfaz.

Esto permite asignar de forma explícita:
- un índice a la interacción con el bloque;
- otro índice a la cámara;
- otro índice al joystick o salto;
- cancelación de la interacción si Android cancela el contacto.

Fuentes:
- Godot 4.8, `InputEventScreenTouch`: https://docs.godotengine.org/en/4.8/classes/class_inputeventscreentouch.html
- Godot, `InputEventScreenDrag`: https://docs.godotengine.org/es/4.x/classes/class_inputeventscreendrag.html

## 4. Aplicación al prototipo del proyecto

### 4.1 Correcciones que se aplican

1. **Minería y vista simultáneas.** Tras 0,18 s, el mismo dedo actualiza el punto del rayo y gira la cámara con su delta `screen_relative`; el raycast usa la nueva posición de pantalla y la orientación resultante.
2. **Arrastre rápido frente a minería.** Si el contacto se desplaza más de 18 px antes de 0,18 s, sin otro dedo de cámara, se clasifica como vista y cancela el toque inicial. Después de ese umbral, el desplazamiento cambia el bloque objetivo y también la orientación de cámara.
3. **Multitáctil para editar y mirar.** Mientras un dedo mantiene la interacción, otro contacto libre controla la cámara. El rayo de edición se vuelve a calcular con la cámara nueva, de modo que el bloque seleccionado sigue cambiando conforme a la vista.
4. **Sin transferencia de cámara al soltar.** Al levantar el dedo de cámara, no se entrega automáticamente la cámara al dedo que mantiene la rotura. Se evita que el mismo contacto vuelva a provocar el problema original.
5. **Construcción en movimiento y zonas táctiles.** El contacto de colocación no se invalida por el joystick, el botón de salto o el estado en el aire. Así se puede caminar con un dedo y colocar con otro. La zona del joystick reserva su círculo con un margen 1,55×, no un rectángulo que bloquee una cuarta parte de la pantalla.
6. **Rotura bajo los pies.** No se protege el bloque de apoyo: el jugador puede romperlo y cae cuando desaparece. La protección se limita a la cápsula corporal para impedir que se rompan bloques que atraviesen el cuerpo. La colocación debajo del jugador durante un salto también sigue disponible si no atraviesa la cápsula.
7. **Sin cubo verde temporal.** Se elimina la malla cúbica uniforme que se colocaba brevemente sobre el bloque roto.

### 4.2 Limitación visual conocida

Voxel Tools actualiza las mallas de chunks vecinos de forma asíncrona. Una edición en una unión de chunks puede dejar visible temporalmente un hueco hasta que terminan las mallas afectadas. El mantenedor documenta el compromiso: aumentar `voxel/threads/main/time_budget_ms` puede reducir el retraso de actualización, pero puede ralentizar el frame mientras se suben mallas a la GPU.

La cubierta temporal cubría el hueco, pero era visualmente incorrecta (un cubo uniforme de color verde). Se retira porque el director la rechazó. No se incrementa el presupuesto de malla sin medir el rendimiento en un dispositivo físico.

Fuentes técnicas:
- Voxel Tools, incidencia #57 sobre huecos transitorios al remallar chunks: https://github.com/Zylann/godot_voxel/issues/57
- Voxel Tools, guía de rendimiento y presupuesto del hilo principal: https://voxel-tools.readthedocs.io/en/latest/performance/
- Voxel Tools, API de edición `VoxelTool.set_voxel()`: https://voxel-tools.readthedocs.io/en/latest/api/VoxelTool/

## 5. Propuestas futuras no implementadas

Los siguientes puntos requieren una decisión posterior del director y no forman parte de la revisión actual:

- **[PROPUESTA]** Comparar en teléfono 0,4–0,5 s de pulsación larga frente a los 0,7 s actuales; medir falsas roturas y tiempo percibido.
- **[PROPUESTA]** Permitir ajustar sensibilidad de cámara y tamaño/opacidad del joystick y salto; evaluar primero si el HUD actual deja suficiente espacio libre para construir.
- **[PROPUESTA]** Añadir una respuesta háptica opcional y discreta al completar la rotura, si el dispositivo lo permite; requiere preferencia del director y control de accesibilidad.
- **[PROPUESTA]** Estudiar un modo de controles alternativo para jugadores que prefieran la cámara y las interacciones más separadas. No implicaría añadir botones de romper/colocar sin aprobación explícita.

## 6. Conclusión

La revisión prioriza claridad de gestos sobre cantidad de controles: el joystick mueve, el botón existente salta y el dedo que mantiene la minería puede desplazar el cursor y girar la cámara simultáneamente. También se conserva el segundo dedo como alternativa para mirar mientras el primero edita. El bloque bajo los pies puede romperse; solo se protege la cápsula del cuerpo. No se introducen botones exclusivos de minería o construcción.

La comprobación automática de Godot y del emulador confirma la lógica y el empaquetado, pero no puede simular con fidelidad la sensación de los dedos en el teléfono. La sensibilidad final y la comodidad de las combinaciones multitáctiles siguen sujetas a validación física.

## 7. Revisión tras prueba: minería y cámara con el mismo dedo

**Solicitud del director — 2026-12-26**
- Se detectó que el arrastre del dedo minero permitía cambiar de bloque, pero dejaba la cámara fija.
- Comportamiento aprobado: después del umbral de pulsación mantenida, cada evento de arrastre del dedo de edición actualiza el punto de selección y aplica su delta `screen_relative` a la cámara.
- El raycast se recalcula usando la posición de pantalla del dedo y la nueva orientación. El temporizador se reinicia al cambiar el voxel de destino.
- Si hay un segundo dedo asignado a cámara, solo ese segundo contacto aplica el giro, mientras el dedo de minería continúa desplazando el cursor.

**Fundamento técnico**
- Godot documenta `InputEventScreenDrag.screen_relative` como un delta en píxeles de pantalla no afectado por el escalado de contenido, recomendado para apuntado táctil: https://docs.godotengine.org/es/4.x/classes/class_inputeventscreendrag.html
- Se conserva el umbral provisional de 18 px y 0,18 s para distinguir el arrastre rápido del gesto que ya se convirtió en minería. La sensibilidad actual sigue siendo provisional y debe evaluarse en el teléfono.
