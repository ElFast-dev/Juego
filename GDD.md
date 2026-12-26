# GDD — Documento de diseño del videojuego

> **Estado del proyecto:** preproducción; prototipo de exploración Android operativo; corrección de minería a corta distancia y escala física de 1,85 m verificadas en CI y emulador Android; validación física pendiente; desarrollo del juego de gestión aún no iniciado.  
> **Nombre del juego:** sin definir.  
> **Versión del documento:** 4.1  
> **Última actualización:** 2026-12-26  
> **Director del proyecto:** usuario.  
> **Responsable de investigación, desarrollo y verificación:** agente.

Este documento es la fuente de verdad del diseño. No implica que todas las ideas descritas estén aprobadas ni autoriza por sí solo la implementación de sistemas.

## 0. Cómo leer los estados

Todos los elementos de diseño y desarrollo deben identificarse con uno de estos estados:

- **[IDEA]**: posibilidad inicial que todavía no se ha evaluado o presentado formalmente.
- **[PROPUESTA]**: opción concreta presentada al director para su consideración; no está autorizada.
- **[APROBADO]**: decisión confirmada explícitamente por el director.
- **[EN DESARROLLO]**: alcance aprobado cuya implementación está en curso.
- **[TERMINADO]**: alcance implementado y verificado. Deben registrarse las pruebas o comprobaciones realizadas.
- **[DESCARTADO]**: opción que el director decidió no adoptar.

Solo el director puede aprobar una propuesta. Una referencia, ejemplo, explicación o recomendación no se convierte automáticamente en decisión. Si un apartado contiene elementos con estados distintos, cada elemento debe llevar su propia etiqueta.

## 1. Visión del juego

### 1.1. Concepto

**[APROBADO]** Videojuego de gestión de colonias en un mundo tridimensional construido con vóxeles y jugado en primera persona. El jugador dirige una colonia y puede modificar el territorio donde se desarrolla.

La intención general puede resumirse como «Minecraft orientado a la gestión de colonias»: combinar la experiencia de habitar y modificar un mundo voxel con la dirección y el desarrollo de una comunidad.

**[APROBADO]** La transformación del mundo debe contemplar ambas vías:
1. Modificación directa del terreno por parte del jugador.
2. Transformación mediante construcciones e infraestructuras de ingeniería.

**[APROBADO]** El mundo se genera proceduralmente.

**[APROBADO]** La simulación ambiental debe ser simplificada; no se busca reproducir con exactitud científica todos los fenómenos naturales.

**[APROBADO]** El jugador ocupa el papel de líder de la colonia y experimenta el mundo desde una perspectiva en primera persona.

### 1.2. Género y perspectiva

- **[APROBADO]** Género principal: gestión de colonias.
- **[APROBADO]** Presentación: mundo 3D de vóxeles.
- **[APROBADO]** Cámara: primera persona.
- **[APROBADO]** Papel del jugador: líder de la colonia.
- **[APROBADO]** Plataforma objetivo: Android.
- **[PROPUESTA]** Géneros o capas secundarias posibles: construcción, supervivencia, simulación ambiental y exploración. Su peso y alcance deben decidirse.

### 1.3. Referencias de intención

- **[APROBADO]** Minecraft es una referencia general para comunicar el mundo voxel y la libertad de habitar y modificar el entorno. No implica copiar contenido, recursos ni sistemas concretos.
- **[APROBADO]** Timberborn es una referencia de interés para el diseño de mecánicas de agua y la relación entre ingeniería y entorno. Las reglas exactas del sistema hidráulico aún no están aprobadas.

## 2. Pilares de diseño

Los siguientes principios reflejan decisiones confirmadas o propuestas por confirmar. No deben usarse para justificar funciones nuevas sin autorización.

1. **[APROBADO] Transformación del territorio:** el jugador puede cambiar el terreno directamente y mediante infraestructura.
2. **[APROBADO] Gestión de colonias:** el juego se centra en dirigir una comunidad, no únicamente en la supervivencia individual.
3. **[APROBADO] Mundo procedural:** el territorio se genera mediante procedimientos.
4. **[APROBADO] Simulación ambiental accesible:** los sistemas naturales deben tener reglas comprensibles sin buscar realismo científico total.
5. **[PROPUESTA] Integración de sistemas:** los cambios del territorio deberían tener consecuencias en la colonia, y las necesidades de la colonia deberían motivar nuevas transformaciones. El director debe confirmar este pilar.

## 3. Experiencia y ciclo de juego

**[PROPUESTA]** Bucle general para evaluar:

Explorar el territorio → identificar oportunidades y problemas → modificar el entorno o construir infraestructura → desarrollar la colonia → administrar sus recursos y habitantes → ampliar la capacidad de transformación.

Este bucle es una hipótesis de diseño y no una especificación cerrada. Debe validarse antes de convertirse en alcance de producción.

### 3.1. Papel del jugador

- **[APROBADO]** El jugador es el líder de la colonia.
- **[APROBADO]** El jugador recorre el mundo en primera persona.
- **[IDEA]** El jugador podría realizar personalmente algunas tareas físicas además de dar órdenes. El alcance de las acciones directas está por definir.
- **[IDEA]** La colonia podría continuar trabajando mientras el jugador explora. El grado de autonomía de los habitantes no está definido.

### 3.2. Gestión de habitantes

- **[APROBADO]** La gestión de una colonia y sus habitantes forma parte del concepto principal.
- **[PROPUESTA]** Habitantes con necesidades, profesiones, habilidades, horarios y tareas autónomas.
- **[PROPUESTA]** Herramientas para asignar trabajos, prioridades y zonas de actividad.
- **[IDEA]** Interacciones individuales, relaciones sociales, salud detallada y rutinas complejas.

No se ha aprobado todavía el nivel de simulación individual ni la arquitectura de comportamiento de los habitantes.

## 4. Mundo y generación procedural

### 4.1. Decisión general

- **[APROBADO]** El mundo debe generarse proceduralmente.
- **[APROBADO]** El mundo está compuesto por vóxeles y puede modificarse.
- **[PROPUESTA]** Generar regiones con combinaciones de relieve, materiales, recursos y condiciones ambientales que creen oportunidades y limitaciones para la colonia.

### 4.2. Parámetros pendientes

- **[IDEA]** Tamaño y límites del mundo.
- **[IDEA]** Biomas y variedad ambiental.
- **[IDEA]** Semillas reproducibles para generar el mismo mundo.
- **[IDEA]** Regiones o chunks para cargar y simular solo partes del mundo.
- **[IDEA]** Distribución de recursos, cuevas, depósitos minerales y cuerpos de agua.

No se ha aprobado ningún algoritmo, dimensión, cantidad de biomas ni estructura técnica de generación.

## 5. Modificación del mundo e ingeniería

### 5.1. Modificación directa del terreno

- **[APROBADO]** El jugador debe poder modificar directamente el terreno.
- **[APROBADO]** Cada vóxel/bloque del mundo mide **1 × 1 × 1 metro**.
- **[APROBADO]** El personaje controlado por el jugador mide **1,85 metros de altura**.
- **[APROBADO]** Romper bloques manteniendo una pulsación sobre el bloque señalado por el dedo.
- **[APROBADO]** Colocar césped (ID de bloque 1) como material inicial de prueba, tocando la cara deseada; el nuevo bloque se crea en la celda contigua correspondiente a esa cara.
- **[APROBADO]** La selección de bloques para romper y colocar se realiza desde el punto exacto de la pantalla donde toca el jugador, no desde una mira fija en el centro. La interacción puede iniciarse en cualquier zona de pantalla que no esté ocupada por un control táctil existente.
- **[APROBADO]** La rotura y la colocación tienen una distancia máxima de 8 bloques desde el jugador.
- **[APROBADO]** El objetivo de rotura se actualiza continuamente mientras la pulsación sigue activa. Si cambia la vista o se desplaza el dedo de edición, el bloque que queda bajo ese punto pasa a ser el objetivo; no se conserva el bloque inicial.
- **[APROBADO]** Una vez superado el umbral de toque breve, el dedo que mantiene la interacción puede arrastrarse sobre la pantalla para seleccionar otro bloque y continuar picando sin levantarlo. Cada bloque nuevo inicia su propio tiempo de rotura.
- **[APROBADO]** Se permite romper el vóxel directamente bajo los pies del jugador. Solo se rechazan bloques que invaden la cápsula física del cuerpo; al desaparecer el suelo de apoyo, el jugador debe caer por gravedad.
- **[APROBADO]** No habrá botones táctiles separados para romper y colocar bloques. Se aprovecha el punto de contacto de la pantalla como cursor de interacción.
- **[EN DESARROLLO]** El alcance aprobado es de 8 unidades desde el jugador. El umbral técnico provisional de rotura es de 0,7 segundos; la colocación solo se activa con un toque deliberado de hasta 0,18 segundos. Soltar entre 0,18 y 0,7 segundos cancela ambas operaciones. El umbral de toque es técnico y deberá revisarse en el teléfono.
- **[IDEA]** Selección del material que se colocará, interfaz de inventario y reglas de disponibilidad de bloques; todavía no definidas.
- **[PROPUESTA]** Crear desniveles, canales, zanjas, túneles, terrazas y explanaciones.
- **[IDEA]** Sistemas de estabilidad, derrumbes o límites geológicos.

Las herramientas, costes, límites, materiales y reglas de cada operación están pendientes de decisión.

### 5.2. Infraestructura e ingeniería

- **[APROBADO]** El jugador también debe poder transformar el entorno mediante construcciones e infraestructura.
- **[PROPUESTA]** Presas, canales, compuertas, bombas, sistemas de drenaje y otras estructuras hidráulicas.
- **[IDEA]** Puentes, acueductos, túneles de transporte y redes de distribución.

La lista anterior no constituye una lista de funcionalidades aprobadas.

### 5.3. Sistema de agua

- **[APROBADO]** La gestión del agua es una referencia importante para el diseño, tomando como inspiración el tipo de mecánicas de Timberborn.
- **[PROPUESTA]** Un modelo simplificado donde la altura del terreno, los obstáculos y las infraestructuras condicionen el flujo y la acumulación del agua.
- **[PROPUESTA]** Utilizar el agua para riego, almacenamiento y otros usos de la colonia.
- **[IDEA]** Inundaciones, sequías, filtraciones, evaporación, agua subterránea y redes hidráulicas avanzadas.

Antes de implementar el sistema se debe investigar y comparar modelos viables de simulación voxel de fluidos, sus costes de rendimiento y sus limitaciones. No se ha seleccionado una solución técnica.

## 6. Simulación ambiental

- **[APROBADO]** La simulación ambiental será simplificada.
- **[PROPUESTA]** Definir un conjunto pequeño de variables ambientales que produzcan consecuencias claras para el mundo y la colonia.
- **[IDEA]** Humedad, fertilidad, temperatura, estaciones, vegetación, clima, erosión y ecosistemas.

La lista de variables, su frecuencia de actualización y sus interacciones todavía no están aprobadas. No se debe simular un fenómeno solo por añadir complejidad.

## 7. Colonia, economía y producción

- **[APROBADO]** La gestión de colonias es el núcleo del género y del concepto.
- **[PROPUESTA]** Recursos, edificios funcionales, trabajos, almacenamiento, producción y necesidades de los habitantes.
- **[IDEA]** Cadenas de producción, especializaciones, comercio, transporte, investigación tecnológica y expansión regional.

No están definidos la lista de recursos, las profesiones, las necesidades, la economía, los edificios, las condiciones de crecimiento ni las reglas de producción.

## 8. Construcción voxel

- **[APROBADO]** El mundo y la construcción se basan en vóxeles.
- **[PROPUESTA]** Combinar construcción manual por el jugador con planos que puedan ser ejecutados por trabajadores.
- **[PROPUESTA]** Permitir estructuras diseñadas por el jugador y reconocer espacios o estaciones funcionales cuando corresponda.
- **[IDEA]** Reglas automáticas para detectar habitaciones, edificios y estaciones de trabajo.

No está aprobada una solución concreta para construir, reconocer edificios ni asignar materiales.

## 9. Progresión y desafíos

- **[IDEA]** Progresión tecnológica que desbloquee nuevas herramientas, edificios y métodos de ingeniería.
- **[IDEA]** Desafíos ambientales, económicos y logísticos que pongan a prueba la planificación.
- **[IDEA]** Desarrollo desde un asentamiento pequeño hasta una colonia de mayor escala.

No se han definido objetivos de partida, condiciones de victoria o derrota, ritmo, duración, niveles tecnológicos ni estructura de progresión.

## 10. Presentación, interfaz y controles

- **[APROBADO]** La perspectiva de juego es primera persona.
- **[IDEA]** Interfaz de administración integrada en el mundo, con paneles para población, recursos, trabajos y edificios.
- **[IDEA]** Mapa de territorio, herramientas de zonificación y modo de planificación.
- **[IDEA]** HUD de supervivencia y herramientas de construcción.

Los controles, dispositivos de entrada, menús, HUD, accesibilidad y distribución de información están pendientes.

## 11. Dirección artística y audio

- **[APROBADO]** El mundo utiliza vóxeles.
- **[IDEA]** Estilo visual, escala de los vóxeles, paleta, iluminación, animaciones, efectos, interfaz, música y diseño sonoro.

No se ha aprobado una dirección artística o sonora detallada. No se generarán imágenes con inteligencia artificial.

## 12. Tecnología y restricciones de producción

### 12.1. Restricciones aprobadas

- **[APROBADO]** Todo el desarrollo y sus archivos deben mantenerse dentro de este repositorio.
- **[APROBADO]** Se deben utilizar herramientas y recursos gratuitos.
- **[APROBADO]** No se deben generar imágenes mediante inteligencia artificial.
- **[APROBADO]** El director decide las características del juego y autoriza el alcance.
- **[APROBADO]** La calidad y la estabilidad tienen prioridad sobre la cantidad de funciones.
- **[APROBADO]** Plataforma objetivo: Android. La versión mínima de Android, la gama de dispositivos y los requisitos de rendimiento todavía no están definidos.

### 12.2. Decisiones técnicas aprobadas y pendientes

- **[APROBADO]** Godot 4.8 estable como motor de producción del proyecto.
- **[APROBADO]** Voxel Tools GDExtension v1.7x como tecnología voxel adoptada para el desarrollo.
- **[APROBADO]** Exportación Android mediante Gradle con bibliotecas nativas sin comprimir (`gradle_build/compress_native_libraries=false`) como configuración base validada para 16 KB.
- **[IDEA]** Seleccionar lenguaje y herramientas de desarrollo.
- **[IDEA]** Definir versión mínima de Android, gama de dispositivos y objetivos de rendimiento.
- **[IDEA]** Definir renderizador móvil, compatibilidad de GPU y requisitos de memoria de 16 KB.
- **[IDEA]** Diseñar arquitectura de vóxeles, guardado, generación procedural y simulación.
- **[IDEA]** Definir estrategia de rendimiento, pruebas y automatización.

Las decisiones aprobadas de motor y tecnología voxel quedan fijadas arriba. Todavía deben investigarse y definirse el lenguaje de scripting, el renderizador móvil definitivo, la arquitectura del mundo y los objetivos de rendimiento. Cualquier cambio posterior de motor o tecnología voxel deberá presentarse al director antes de aplicarse.

## 13. Alcance y planificación

**Estado actual:** definición inicial / preproducción.

No existe todavía un MVP aprobado, una lista cerrada de funcionalidades, un calendario, una plataforma objetivo ni una versión de lanzamiento definida.

**[PROPUESTA]** Definir un primer prototipo pequeño que valide la interacción entre el mundo voxel modificable, el sistema de agua y una actividad básica de gestión de colonias. El contenido y los criterios de aceptación deben acordarse antes de implementarlo.

No se debe iniciar una implementación de juego basándose únicamente en esta propuesta.

## 14. Preguntas abiertas para el director

Estas cuestiones no deben resolverse por suposición:

1. ¿Qué acciones directas puede realizar el jugador además de dirigir la colonia?
2. ¿Qué grado de autonomía deben tener los habitantes?
3. ¿Qué reglas concretas debe tener el agua y qué fenómenos se simularán?
4. ¿Qué libertad y límites tendrá la modificación del terreno?
5. ¿Cómo se construirán, reconocerán y administrarán los edificios?
6. ¿Qué objetivos, desafíos y progresión tendrá una partida?
7. ¿Qué alcance debe tener el primer prototipo?

## 15. Registro de decisiones y cambios

| Fecha | Estado | Decisión o cambio | Origen |
|---|---|---|---|
| 2026-12-25 | [APROBADO] | Juego voxel de gestión de colonias en primera persona. | Decisión del director en la conversación del proyecto. |
| 2026-12-26 | [APROBADO] | Escala del mundo: cada vóxel mide 1 × 1 × 1 m; altura del personaje: 1,85 m. | Aclaración explícita del director. |
| 2026-12-25 | [APROBADO] | El jugador desempeña el papel de líder de la colonia. | Decisión del director. |
| 2026-12-25 | [APROBADO] | Android es la plataforma objetivo. | Decisión del director. |
| 2026-12-25 | [APROBADO] | El mundo es procedural. | Decisión del director. |
| 2026-12-25 | [APROBADO] | Simulación ambiental simplificada. | Decisión del director. |
| 2026-12-25 | [APROBADO] | Combinación de modificación directa del terreno e ingeniería ambiental. | Opción C elegida por el director. |
| 2026-12-25 | [APROBADO] | Gestión del agua inspirada como referencia en Timberborn. | Preferencia expresada por el director. |
| 2026-12-25 | [APROBADO] | Desarrollo con herramientas y recursos gratuitos; sin imágenes generadas por IA. | Instrucciones del director. |
| 2026-12-25 | [APROBADO] | El director conserva la autoridad final sobre diseño y alcance. | Instrucciones del director. |
| 2026-12-25 | [TERMINADO] | Creación de los documentos iniciales `AGENTS.md` y `GDD.md`. | Configuración documental del repositorio. |
| 2026-12-25 | [TERMINADO] | La prueba técnica Godot 4.8 + Voxel Tools GDExtension v1.7x pasó en emulador Android API 36 con páginas de 16 KB mediante exportación Gradle sin compresión de bibliotecas nativas. | GitHub Actions 51867158308. |
| 2026-12-25 | [TERMINADO] | La prueba se repitió con NDK 29.0.14206865 y CMake 3.22.1 instalados explícitamente; exportación Gradle, instalación y ejecución en emulador 16 KB volvieron a pasar. | GitHub Actions 51867408578. |
| 2026-12-25 | [TERMINADO] | La validación repetida completó CI Android x86_64 de 16 KB y la validación estática en runner ARM64; se publicó la APK vigente (artifact 17881182669, SHA-256 126a5ed9e8f2220e4135a30b6fb5b4cb435dcc14201f56c15b7cbc31a928f7b9). | GitHub Actions 51869723289. |
| 2026-12-25 | [TERMINADO] | Se corrigió y verificó la ruta del checksum dentro del artefacto; `sha256sum -c` devuelve `OK` después de extraer el ZIP. | Commit 71f3fe5 / artifact 17881194864 de GitHub Actions 51870598047. |
| 2026-12-25 | [TERMINADO] | Se publicó y verificó una nueva APK universal (171.130.374 bytes, SHA-256 `b0195f1ff2ad66b7050e2113a45df99382cebc47d413e41db8188ce8cc4d9b64`); sus comprobaciones estáticas y empaquetado Gradle pasaron. | GitHub Actions 51870598047, artifact 17881194864. |
| 2026-12-25 | [TERMINADO] | Prueba de arranque ARM64 físico completada según reporte del director: instaló y abrió sin fallos reportados; observó la escena mínima con superficie blanca y fondo gris. | Reporte del director en el chat; escena `prototypes/voxel_android/tests/voxel_smoke.gd`. |
| 2026-12-25 | [APROBADO] | Godot 4.8 estable queda adoptado como motor de producción y Voxel Tools GDExtension v1.7x como tecnología voxel del proyecto; exportación Android Gradle sin compresión nativa como base técnica validada. | Aprobación explícita del director en el chat, tras validación en CI y teléfono ARM64 físico. |
| 2026-12-25 | [EN DESARROLLO] | Estructura inicial de producción en `game/`, instalador verificable de Voxel Tools, preset Android Gradle y automatización de compilación/validación. | Alcance autorizado explícitamente por el director; commit `3a6dfd3`. |
| 2026-12-25 | [EN DESARROLLO] | Script POSIX separado para la prueba de instalación y arranque en el emulador; la acción se limita a invocar el archivo para evitar dividir instrucciones multilínea. | Corrección de CI tras inspección de logs; commit `6f5249e`. |
| 2026-12-25 | [TERMINADO] | Estructura técnica inicial de producción en `game/` compilada y verificada: carga de Voxel Tools, APK Gradle, compatibilidad ELF/ZIP 16 KB, target SDK 36 e instalación/arranque en emulador Android x86_64 de páginas de 16 KB. | GitHub Actions 51875475008; artifact 17882783474; SHA-256 `072f618765e7eb065cecb01446aae51d3774efc68dd1da1155e55817b207abd9`. |
| 2026-12-25 | [PROPUESTA] | Adoptar Godot 4.8 estable + Voxel Tools GDExtension v1.7x como base tecnológica de producción; rendimiento a escala aún pendiente de perfilado. | Recomendación técnica tras pruebas CI y teléfono ARM64 físico. |
| 2026-12-25 | [TERMINADO] | La APK DEBUG de producción se instaló y abrió correctamente en el teléfono Android físico del director; la escena gris corresponde a la estructura vacía y no a un fallo de arranque. | Confirmación del director en el chat, artifact 17882783474. |
| 2026-12-25 | [APROBADO] | Primer prototipo Android de exploración: mundo voxel procedural visible, primera persona, joystick virtual izquierdo y mirada por arrastre derecho; sin sistemas de colonia ni gestión. | Aprobación explícita del director en el chat. |
| 2026-12-25 | [TERMINADO] | Prototipo de exploración compilado y validado en CI: 18 bloques voxel, capas verificadas, APK Gradle, ELF/ZIP de 16 KB y arranque en emulador Android API 36. La prueba física de esta build queda pendiente. | GitHub Actions 51880762651; artifact 17885573814; SHA-256 de APK `49e19df1f7650eb2af5495e1eedd227f725906582dd8a90ea3657347b4fa0d33`. |
| 2026-12-25 | [EN DESARROLLO] | Incidencia reportada: aparición bajo el terreno. Se desactiva la gravedad hasta detectar con raycast la colisión real en la superficie y se añade un criterio obligatorio a CI/emulador. | Reporte del director tras probar la APK de exploración. |
| 2026-12-25 | [TERMINADO] | Corrección de aparición validada en CI y confirmada físicamente: el director informó que la APK abre, aparece sobre los bloques y permite caminar. | GitHub Actions 51887459720; artifact 17888089655; APK SHA-256 `76ed1fa18e8d61320659b47e5db2d5da8bc77e6b7d6cbf36d6f8e5b821de87f0`; confirmación del director. |
| 2026-12-25 | [APROBADO] | Ocultar el terreno hasta procesar las mallas de todo el volumen inicial, añadir salto táctil y por barra espaciadora, y retirar los rótulos de ayuda del HUD. | Aprobación expresa del director en el chat. |
| 2026-12-25 | [TERMINADO] | El director probó la APK con carga sincronizada, salto y HUD limpio en su teléfono Android y confirmó que todo funciona correctamente. Queda cerrado el prototipo de exploración aprobado. | Confirmación directa del director sobre el artefacto 17890698238 del workflow 51893144729. |
| 2026-12-25 | [APROBADO] | Interacción directa con bloques sin botones separados: mantener la pulsación rompe el bloque que esté bajo el dedo/mira y el objetivo se actualiza al mover la vista; tocar una cara coloca el bloque seleccionado en la celda contigua de esa cara. | Especificación directa del director en el chat. |
| 2026-12-25 | [APROBADO] | Césped como bloque inicial de colocación. La selección del bloque se realiza en la coordenada exacta del toque en cualquier zona disponible de la pantalla; romper y colocar quedan limitados por una distancia máxima desde el jugador. | Especificación directa del director en el chat. La distancia numérica queda pendiente. |
| 2026-12-25 | [EN DESARROLLO] | Interacción táctil voxel implementada y validada automáticamente: toque breve coloca césped en la cara tocada; mantener pulsado rompe el voxel bajo el rayo recalculado continuamente. Alcance 6 unidades desde el jugador y umbral 0,7 s provisionales. Prueba táctil física pendiente. | Commit `227cf32`; GitHub Actions 51899076529; artifact 17892973062; APK SHA-256 `d280e1f86091171941df6e873090e64d8fd234f6606abf074bf3bf384becba4e`. |
| 2026-12-25 | [TERMINADO] | Mallas iniciales completas antes de mostrar el terreno; botón de salto táctil y barra espaciadora; textos de ayuda eliminados. CI headless y emulador Android 16 KB pasan. | GitHub Actions 51893144729; artifact 17890698238; APK SHA-256 `7b0f3f45206e71e2730f1624f6c8fac3f44133d171925c958850ed2cdbce4d3c`; commit `ca8540e`. |
| 2026-12-25 | [TERMINADO] | El director confirmó que la APK con carga sincronizada, salto táctil y HUD sin rótulos funciona correctamente en su teléfono Android físico. | Confirmación del director tras probar el artefacto 17890698238 (workflow 51893144729). |
| 2026-12-26 | [APROBADO] | Aumentar a 8 bloques la distancia máxima común para romper y colocar. | Solicitud expresa del director tras probar la interacción voxel. |
| 2026-12-26 | [EN DESARROLLO] | Corrección de cinco incidencias: colocación accidental al moverse/saltar; colocar al cancelar una rotura rápida; huecos visuales al remallar; cámara que no recuperaba el dedo de interacción; alcance aumentado a 8 bloques. | Reporte del director y correcciones técnicas de esta tarea. |
| 2026-12-26 | [TERMINADO] | Correcciones validadas automáticamente en headless y emulador Android 16 KB: prevención de colocación accidental, cancelación intermedia, alcance de 8 bloques, recuperación de cámara, cobertura temporal y protección del apoyo. | GitHub Actions 51904717583; artifact `17895685569`; APK SHA-256 `80376b879fd768e9a64be5f9116eaac6bed154e97982d2634460bfb3877c6be1`. Prueba física pendiente. |
| 2026-12-26 | [APROBADO] | Durante una pulsación mantenida, el mismo dedo puede desplazar el objetivo de minería y girar la cámara simultáneamente; un segundo dedo también puede controlar la cámara. | Solicitud explícita del director tras probar la secuencia de minería por arrastre. |


## 25. Prototipo de exploración en primera persona para Android

**[APROBADO] Alcance autorizado por el director el 2026-12-25**
- Escena de mundo voxel visible dentro de `game/`.
- Relieve procedural por bloques con capas iniciales de césped, tierra y piedra.
- Jugador con cámara en primera persona, movimiento básico y colisiones con el terreno.
- Android: joystick virtual en el lado izquierdo, botón de salto en la parte inferior derecha y arrastre en el resto del lado derecho para mirar; sin rótulos de ayuda permanentes.
- Iluminación y materiales sencillos para distinguir el terreno.
- Nueva APK Android para prueba en el teléfono físico del director.

**[TERMINADO] Implementación técnica del prototipo de exploración**
- `VoxelTerrain`, `VoxelMesherBlocky` y `VoxelBlockyLibrary` con aire, césped, tierra y piedra.
- Constructor `RefCounted` con FastNoiseLite y semilla fija; crea `VoxelBuffer` de 16³ con IDs de césped, tierra y piedra, y los entrega a `VoxelTerrain.try_set_block_data()` dentro del área del visor. El mapa inicial es un parche finito de 48×48×32 vóxeles.
- `VoxelViewer` unido a la cámara y generación de colisiones en chunks cercanos.
- El jugador permanece inmóvil y sin gravedad durante la carga inicial. El terreno se mantiene oculto hasta que `VoxelTerrain.is_area_meshed()` confirma el volumen completo; después, un raycast físico detecta el suelo bajo la aparición, ajusta la cápsula y habilita el movimiento.
- `CharacterBody3D`, cápsula de colisión y `Camera3D`.
- HUD táctil vectorial sin texturas ni dependencias adicionales: joystick, botón circular de salto y control de cámara por arrastre. Se eliminaron los rótulos «MOVER» y «DESLIZA PARA MIRAR».
- Salto con botón táctil en Android y barra espaciadora en escritorio; limitado al contacto con el suelo.
- Renderizador Mobile configurado solo para evaluar este prototipo Android; no constituye una selección definitiva.

**Criterios de validación**
- Carga de Voxel Tools y creación de los recursos del terreno y jugador.
- Procesado completo de las mallas de `VoxelTerrain.bounds` antes de hacer visible el terreno.
- Prueba de zona táctil del botón de salto y solicitud de salto por teclado y pantalla táctil.
- Raycast vertical desde el punto de aparición que confirma una colisión de terreno real antes de activar la física del jugador.
- Lecturas de muestra que confirman los IDs de césped, tierra y piedra.
- Arranque headless satisfactorio en CI con `VOXEL_INITIAL_TERRAIN_MESHES: PASS`, `VOXEL_MOBILE_CONTROLS: PASS` y `VOXEL_PLAYER_SPAWN_COLLISION: PASS`.
- Emulador Android API 36 x86_64 con páginas de 16 KB: `VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS`.
- Validación física confirmada por el director: apariencia de carga, salto y controles funcionan correctamente.
- Exportación Gradle y verificaciones ELF/ZIP y páginas de 16 KB.

**Fuera de alcance:** colonos, edificios, economía, recursos, agua, construcción, excavación, guardado, inventario, progresión y objetivos. El tamaño final del mundo, renderizador definitivo, versión mínima de Android y objetivos de rendimiento siguen pendientes. Los parámetros de relieve y controles son iniciales y provisionales.

Investigación: [docs/INVESTIGACION_PROTOTIPO_EXPLORACION_ANDROID.md](docs/INVESTIGACION_PROTOTIPO_EXPLORACION_ANDROID.md).

**[TERMINADO] Validación automatizada y APK DEBUG**
- GitHub Actions: [ejecución 51887459720](https://github.com/ElFast-dev/Juego/actions/runs/51887459720), ambos jobs completados con `success`.
- La corrección del spawn pasó en headless y Android: `VOXEL_PLAYER_SPAWN_COLLISION: PASS`; la aplicación solo activa gravedad y movimiento después de detectar el suelo mediante raycast.
- La escena headless generó 18 bloques y confirmó los IDs de césped, tierra y piedra mediante lectura de VoxelTool: `VOXEL_EXPLORATION_PROTOTYPE: PASS`.
- La APK pasó comprobaciones ELF de 16 KB en ARM64 y x86_64, alineación del paquete, target SDK 36 y seis bibliotecas nativas sin compresión.
- El emulador Android API 36 x86_64 informó tamaño de página 16384, instaló y abrió el APK: `VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS`.
- Artefacto GitHub Actions: `juego-android-exploration-debug`, ID `17888089655`, retenido hasta el **25 de enero de 2027**.
- APK: `juego-android-exploration-debug.apk`, tamaño **171.142.891 bytes**, SHA-256 `76ed1fa18e8d61320659b47e5db2d5da8bc77e6b7d6cbf36d6f8e5b821de87f0`.
- La verificación local posterior a descargar el artefacto devolvió `sha256sum -c: OK` y `unzip -t: No errors detected`.

**[TERMINADO] Corrección del punto de aparición**
El director reportó que la primera build de exploración mostraba el terreno por encima de la cámara, como si el jugador hubiera aparecido debajo del mapa. La secuencia de arranque podía activar la gravedad antes de que Voxel Tools terminara de registrar las colisiones del suelo. Se corrigió desactivando la física del jugador durante la carga inicial y habilitándola solo después de que un raycast vertical detecte la colisión real del terreno y recoloque la cápsula 0,06 unidades sobre la superficie.

La corrección pasó en headless y en emulador Android API 36 x86_64 de 16 KB: ambos registraron `VOXEL_PLAYER_SPAWN_COLLISION: PASS`. La CI exige ese marcador antes de aceptar la APK. El director confirmó después que en su teléfono aparece sobre los bloques y puede caminar.

**[TERMINADO] Validación física del prototipo de exploración**
El director confirmó el 2026-12-25 que instaló la APK DEBUG corregida en su teléfono Android: aparece encima de los bloques, puede caminar y la nueva carga visual, el botón de salto y el HUD sin rótulos funcionan correctamente. Esta validación cierra el alcance autorizado del prototipo de exploración. No implica que se hayan medido FPS, memoria, temperatura o consumo.

**[APROBADO] Mejoras de carga y controles (2026-12-25)**
- Mantener oculto el terreno mientras se procesan las mallas de todo el volumen inicial.
- Activar el jugador solo después de completar el procesado de mallas y confirmar el suelo mediante raycast físico.
- Añadir un botón circular de salto en la zona inferior derecha del HUD Android.
- Permitir también salto con la barra espaciadora en escritorio.
- Retirar los textos «MOVER» y «DESLIZA PARA MIRAR», conservando joystick y gesto de cámara.

**[TERMINADO] Implementación y validación automatizada y física de estas mejoras**
- `VoxelViewer.view_distance` se amplía a 40, dentro del límite de `VoxelTerrain.max_view_distance`, para cubrir el mapa inicial finito de 18 bloques.
- `VoxelTerrain.is_area_meshed()` se comprueba sobre `VoxelTerrain.bounds`; el terreno se mantiene invisible hasta que todo ese volumen se haya procesado.
- El raycast de aparición sigue siendo una comprobación independiente, porque el estado de malla no garantiza por sí solo que la colisión física ya esté disponible.
- El HUD dibuja el botón de salto sin imágenes externas; la entrada táctil se separa de la zona de cámara y utiliza el mismo impulso vertical que la barra espaciadora.
- La CI exige marcadores separados para mallas iniciales, salto táctil/teclado, colisión de aparición y arranque del prototipo.
- GitHub Actions [51893144729](https://github.com/ElFast-dev/Juego/actions/runs/51893144729) completó los dos jobs con `success`: headless, validación estática ARM64 y emulador Android API 36 x86_64 con páginas de 16 KB. Los marcadores `VOXEL_INITIAL_TERRAIN_MESHES: PASS`, `VOXEL_MOBILE_CONTROLS: PASS`, `VOXEL_PLAYER_SPAWN_COLLISION: PASS` y `VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS` aparecen en los registros.
- APK DEBUG: `juego-android-exploration-debug.apk`, 171.146.055 bytes, ARM64-v8a y x86_64, target SDK 36, seis bibliotecas nativas sin compresión. Artefacto `juego-android-exploration-debug`, ID `17890698238`, retenido hasta el 25 de enero de 2027. SHA-256: `7b0f3f45206e71e2730f1624f6c8fac3f44133d171925c958850ed2cdbce4d3c`. El ZIP del artefacto pasó `unzip -t`; el checksum incluido se verificó con `sha256sum -c` y devolvió `OK`.
- El director confirmó que esta misma build fue probada en su teléfono y que todo funciona correctamente, incluyendo la carga visual del terreno, el salto y los controles sin rótulos. La confirmación física cierra la validación del alcance aprobado.

**[IDEA] Evaluación de rendimiento pendiente**
- Medir FPS, memoria, temperatura y consumo cuando se defina un dispositivo objetivo representativo.


---

## Regla de mantenimiento

Toda nueva decisión aprobada debe reflejarse aquí con su fecha y origen. Toda propuesta debe permanecer identificada como propuesta hasta que el director la apruebe. Cuando una funcionalidad se implemente, debe pasar por `[EN DESARROLLO]` y luego a `[TERMINADO]` solo después de verificarse. El GDD debe describir el estado real del proyecto, no el estado deseado.


## 16. Investigación técnica de motores para Android

**[TERMINADO]** Se realizó una investigación comparativa de Godot, Unity y Unreal Engine teniendo en cuenta el objetivo Android, la naturaleza voxel del mundo, las restricciones de coste, el renderizado móvil, las licencias y la compatibilidad con los requisitos actuales de Google Play.

Documento: [docs/INVESTIGACION_MOTOR_ANDROID.md](docs/INVESTIGACION_MOTOR_ANDROID.md).

**[APROBADO]** Godot 4.8 estable queda adoptado como motor de producción, tras superar la prueba técnica y recibir la aprobación expresa del director el 2026-12-25.

**[APROBADO]** Voxel Tools GDExtension v1.7x queda adoptada como tecnología voxel inicial del proyecto.

**[APROBADO]** Se autorizó únicamente una prueba técnica aislada para comprobar la carga de la extensión, las clases de terreno voxel, la generación y edición de un vóxel y la presencia/compatibilidad de los binarios Android ARM64 con páginas de memoria de 16 KB. Esta autorización no aprueba el inicio del juego ni nuevas mecánicas.

La documentación de Voxel Tools advierte que GDExtension es una incorporación reciente y menos probada que la edición módulo. La prueba debe registrar cualquier fallo y no ocultarlo ni cambiar silenciosamente de tecnología.


## 17. Prueba técnica Godot + Voxel Tools para Android

<badge>Estado: [TERMINADO] — alcance de la prueba técnica</badge>

**[APROBADO] Alcance autorizado**
- Proyecto aislado en `prototypes/voxel_android/`.
- Godot 4.8 estable y Voxel Tools GDExtension v1.7x, fijados por versión y SHA-256.
- Comprobación de carga de extensión y registro de clases.
- Generación de terreno voxel de bloques y lectura/modificación de un vóxel.
- Inspección de bibliotecas Android ARM64 y x86_64 y de sus segmentos ELF para compatibilidad con páginas de 16 KB.
- Exportación de APK con SDK objetivo 36.
- Instalación y ejecución en un emulador Android API 36 con páginas de memoria de 16 KB.
- Instalación y arranque básico en un teléfono Android ARM64 físico.
- Comparación de exportación precompilada y Gradle para validar el empaquetado de bibliotecas nativas.

**[TERMINADO]** El alcance anterior se completó mediante el workflow de GitHub Actions 51867158308. El APK Gradle se instaló y ejecutó en el emulador; Godot inicializó Vulkan y la CI detectó el marcador de éxito del test voxel en Logcat.

**[TERMINADO]** La ejecución repetida 51867408578 también completó todas las fases usando NDK 29.0.14206865 y CMake 3.22.1 instalados explícitamente. La exportación Gradle, las verificaciones y la ejecución en el emulador de 16 KB volvieron a pasar. Enlaces: [prueba inicial](https://github.com/ElFast-dev/Juego/actions/runs/51867158308) y [repetición con toolchain fijada](https://github.com/ElFast-dev/Juego/actions/runs/51867408578).

**Límites que siguen vigentes**
- La decisión de adoptar Godot 4.8 + Voxel Tools GDExtension v1.7x como tecnología de producción fue aprobada por el director después de completar la validación.
- La aprobación tecnológica no inicia por sí sola la implementación del juego ni autoriza nuevas mecánicas.
- La prueba básica de instalación y arranque en un teléfono ARM64 físico se completó según el reporte del director. No sustituye las mediciones de rendimiento, temperatura, memoria o consumo de batería.
- El emulador CI ejecuta Android x86_64. Además, el director instaló y abrió la APK en un teléfono ARM64 físico; el modelo y la versión de Android no quedaron registrados.

Documentación: [prototypes/voxel_android/README.md](prototypes/voxel_android/README.md).
Informe: [docs/RESULTADO_VALIDACION_GODOT_ANDROID.md](docs/RESULTADO_VALIDACION_GODOT_ANDROID.md).

## 18. Resultado de la validación Android

**[TERMINADO]** La ejecución más reciente que demuestra el resultado es [GitHub Actions 51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047); completó ambos jobs con `success`.

### Comprobaciones superadas

- Godot 4.8 estable carga Voxel Tools GDExtension v1.7x en Linux x86_64.
- Las clases de terreno y herramientas voxel se registran y pueden instanciarse.
- El terreno de prueba se genera; se lee un bloque sólido, se modifica a aire y se verifica el cambio.
- Las bibliotecas nativas de Voxel Tools para Android ARM64 y x86_64 existen y pasan la comprobación ELF de 16 KB.
- El APK incluye las bibliotecas nativas de Godot y Voxel Tools para ambas arquitecturas y todas pasan la comprobación ELF.
- El APK Gradle tiene target SDK 36 y pasa `zipalign -c -P 16 -v 4`.
- La repetición con NDK 29.0.14206865 y CMake 3.22.1 explícitos vuelve a exportar, instalar y ejecutar la prueba correctamente.
- El emulador confirma `getconf PAGE_SIZE = 16384`.
- `adb install` instala correctamente el APK Gradle.
- Godot inicializa Vulkan dentro de Android y crea instancias de dispositivo.
- La CI encuentra el marcador `VOXEL_ANDROID_SMOKE_TEST: PASS` en Logcat y emite `VOXEL_ANDROID_EMULATOR_TEST: PASS`.

### Resultado técnico importante: empaquetado Gradle

El primer APK exportado con las plantillas precompiladas declaraba `android:extractNativeLibs="true"` y empaquetaba `libgodot_android.so` y `libc++_shared.so` comprimidas. En el emulador de 16 KB esa variante terminaba con SIGBUS durante la inicialización de Godot.

Se añadió un segundo preset, `Android Gradle Debug`, con:
- `gradle_build/use_gradle_build=true`.
- `gradle_build/compress_native_libraries=false`.
- `gradle_build/target_sdk="36"`.

La exportación Gradle produjo un manifiesto con `android:extractNativeLibs="false"` y empaquetó todas las bibliotecas nativas sin compresión (`ZIP_STORED`). Tras ese cambio, la aplicación arrancó correctamente en el mismo tipo de emulador y el test voxel pasó.

Esta comparación confirma que la variante de empaquetado Gradle es válida para la prueba. No permite aislar por separado el efecto causal de cada atributo del manifiesto y cada opción ZIP, pero sí demuestra que la combinación Gradle sin compresión resuelve el bloqueo observado.

### Estado de la tecnología

- **[TERMINADO]** Godot 4.8 + Voxel Tools GDExtension v1.7x funcionan en la prueba Android x86_64 de 16 KB cuando se exporta mediante Gradle con bibliotecas nativas sin comprimir.
- **[APROBADO]** Mantener esa configuración como base de exportación Android del proyecto: Gradle con bibliotecas nativas sin comprimir.
- **[TERMINADO]** El director instaló y abrió la APK en un teléfono Android ARM64 físico sin cierres ni fallos reportados. Observó una superficie blanca en la parte inferior y un fondo gris en la parte superior; esa apariencia es coherente con la escena mínima descrita en la sección 23.
- **[IDEA]** Medir rendimiento sostenido, uso de memoria, temperatura y consumo de batería cuando se defina un dispositivo objetivo representativo.

La validación no ha desarrollado controles, interfaz de producción, terreno del juego, colonos ni sistemas de gestión.

## 19. Incidencias históricas resueltas durante la prueba

Las siguientes incidencias ocurrieron durante la preparación de CI y quedaron resueltas antes de la ejecución satisfactoria:

1. **Shell del emulador:** la acción ejecuta el bloque en POSIX `sh`; se eliminó la opción Bash incompatible y se unificó el script en una sola instrucción.
2. **Consulta del tamaño de página:** se añadió respaldo con `KernelPageSize` en `/proc/self/smaps`; la ejecución satisfactoria confirmó directamente `getconf PAGE_SIZE = 16384`.
3. **Exportación Android:** se habilitó ETC2/ASTC y se corrigió la ruta absoluta del APK.
4. **Inspección del APK:** se sustituyó `aapt dump badging` por `apkanalyzer`.
5. **Bibliotecas nativas:** se amplió el verificador para inspeccionar todas las bibliotecas nativas de 64 bits dentro del APK, incluidas las de Godot.
6. **Empaquetado:** se añadió el preset Gradle con las bibliotecas nativas sin comprimir para evitar el cierre observado en la variante precompilada.

Estas incidencias no son fallos abiertos de la configuración Gradle validada.

## 20. Limitaciones y tareas técnicas pendientes

**[TERMINADO] Validación básica de runtime en teléfono ARM64**
- El director confirmó que la APK se instaló y abrió en su teléfono físico ARM64.
- No se reportaron cierres ni fallos de ejecución.
- Se observó una zona blanca en la parte inferior y fondo gris en la parte superior, compatible con la escena de prueba sin texturas ni entorno visual personalizado.
- No se informó el modelo del teléfono, la versión de Android ni el tamaño de página de memoria del dispositivo.

**[IDEA] Evaluación de rendimiento en hardware físico**
- Medir FPS, memoria, temperatura y consumo de batería durante sesiones prolongadas.
- Repetir pruebas en más de una gama de dispositivos cuando se defina el objetivo mínimo.
- Definir versión mínima de Android y gama objetivo del juego.

La prueba física confirma el arranque ARM64 en el dispositivo del director; no demuestra todavía rendimiento sostenido ni compatibilidad con 16 KB en ese teléfono concreto. El emulador CI x86_64 sí confirmó `getconf PAGE_SIZE = 16384`.

**[APROBADO] Decisión de tecnología de producción**
Godot 4.8 estable queda adoptado como motor de producción y Voxel Tools GDExtension v1.7x como tecnología voxel inicial, por aprobación explícita del director el 2026-12-25. La evidencia incluye carga de la extensión, generación y edición voxel, exportación Android Gradle, bibliotecas ELF de 16 KB, emulador Android de 16 KB y arranque ARM64 físico. La decisión no fija todavía el renderizador definitivo, el lenguaje de scripting ni los objetivos de rendimiento; estos deberán investigarse y definirse por separado.

## 21. Registro de fuentes técnicas

- Investigación comparativa de motores: [docs/INVESTIGACION_MOTOR_ANDROID.md](docs/INVESTIGACION_MOTOR_ANDROID.md).
- Godot 4.8 — Gradle builds: https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html
- Godot 4.8 — exportación Android y requisitos del entorno: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html
- Opciones del exportador Android: https://docs.godotengine.org/en/4.8/classes/class_editorexportplatformandroid.html
- Android — empaquetado de bibliotecas nativas: https://developer.android.com/build/releases/past-releases/agp-3-6-0-release-notes
- Android — páginas de memoria de 16 KB: https://developer.android.com/guide/practices/page-sizes
- Godot 4.8 — color de limpieza predeterminado del viewport: https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html
- Voxel Tools v1.7x — modelos cúbicos, atlas y materiales: https://github.com/Zylann/godot_voxel/blob/v1.7x/doc/source/blocky_terrain.md


## 22. Validación ARM64 en CI y entrega de APK para teléfono

**[TERMINADO]** El repositorio es público y GitHub ofrece runners Linux ARM64 estándar para repositorios públicos sin coste dentro de las condiciones de uso. El job `arm64-static-validation` utiliza `ubuntu-24.04-arm`.

La validación estática en un runner ARM64 nativo confirmó:
- El host CI es nativamente `aarch64`.
- Voxel Tools GDExtension v1.7x se descarga con SHA-256 verificado.
- Las bibliotecas Android ARM64 debug/release pasan la verificación ELF de 16 KB; sus segmentos `PT_LOAD` presentan `p_align=0x4000`.

**Límite de esta prueba ARM64:** el job CI verifica arquitectura y alineación ELF; no ejecuta el APK dentro de Android. La ejecución ARM64 física se completó aparte mediante el teléfono del director, según su reporte.
**[TERMINADO]** El workflow publica un artefacto con el APK Gradle DEBUG, el archivo SHA-256 y las instrucciones de instalación, después de las comprobaciones ELF/ZIP estáticas y antes de iniciar el emulador. La acción `actions/upload-artifact` está fijada a v4.6.2 mediante SHA.

**[TERMINADO]** La ejecución [51869723289](https://github.com/ElFast-dev/Juego/actions/runs/51869723289) completó los dos jobs con resultado `success` y confirmó la ejecución Android x86_64 de 16 KB.

**[TERMINADO]** Se corrigió la generación del archivo `.sha256` en el commit [71f3fe5](https://github.com/ElFast-dev/Juego/commit/71f3fe566eba16be957db879fd3abd3d6726f56c), para guardar solo el nombre del APK. En el artefacto siguiente, extraído desde GitHub Actions, `sha256sum -c voxel-android-gradle-debug.apk.sha256` devuelve `OK`.

**[TERMINADO]** La ejecución [51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047) completó ambos jobs con resultado `success`, incluida la instalación y ejecución del APK en el emulador Android API 36 con páginas de memoria de 16 KB. El Logcat contiene `VOXEL_ANDROID_EMULATOR_TEST: PASS`. El job ARM64 confirmó el host `aarch64` y la alineación de las bibliotecas de Voxel Tools.

**[TERMINADO]** El smoke test deja la escena abierta en Android después de validar la generación, lectura y modificación de un vóxel, mostrando el terreno. En Linux headless, la prueba termina automáticamente.

Documento de instalación manual: [docs/VALIDACION_EN_TELEFONO.md](docs/VALIDACION_EN_TELEFONO.md).

Fuentes:
- GitHub — runners ARM64 públicos: https://github.blog/changelog/2025-08-07-arm64-hosted-runners-for-public-repositories-are-now-generally-available/
- GitHub — runners estándar gratuitos para repositorios públicos: https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- Android — Cuttlefish ARM64 con páginas de 16 KB: https://source.android.com/docs/core/architecture/16kb-page-size/getting-started-cf-arm64-pgagnostic


## 23. APK entregada para validación en teléfono físico

**[TERMINADO] APK descargada y verificada**
- Workflow: [51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047).
- Artefacto GitHub: `voxel-android-test-apk`, ID `17881194864`.
- Retención hasta: 25 de enero de 2027.
- Archivo: `voxel-android-gradle-debug.apk`.
- Tamaño: 171.130.374 bytes.
- SHA-256: `b0195f1ff2ad66b7050e2113a45df99382cebc47d413e41db8188ce8cc4d9b64`.
- Incluye `arm64-v8a` y `x86_64`.
- Las seis bibliotecas nativas están sin compresión y pasan la comprobación ELF de 16 KB.
- Exportación Gradle; Android target SDK 36.
- Es una compilación DEBUG, no una publicación final.

El ZIP descargado contiene el APK, su archivo `.sha256` y las instrucciones de instalación. La verificación `sha256sum -c voxel-android-gradle-debug.apk.sha256` se ejecutó después de extraerlo y devolvió `OK`.

**[TERMINADO] Validación física ARM64**
El director informó que instaló y abrió la APK en su teléfono Android físico. La aplicación permaneció abierta sin fallos reportados. La pantalla mostró una superficie blanca en la parte inferior y un fondo gris en la parte superior. No se registraron el modelo del teléfono ni la versión de Android.

La observación visual es coherente con el contenido actual del smoke test: `VoxelGeneratorFlat` genera un terreno plano con altura 0 y tipo sólido; la escena crea un `VoxelBlockyModelCube` sin asignarle un atlas de texturas ni un material visual personalizado. El proyecto no define un `WorldEnvironment`; Godot 4.8 usa por defecto `Color(0.3, 0.3, 0.3, 1)` como color de limpieza del fondo. Por tanto, el fondo gris es esperado y la superficie clara es compatible con la geometría de prueba sin texturizar. No hay evidencia actual de un fallo de renderizado.

**[TERMINADO]** La ejecución [51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047) completó ambos jobs con `success`, incluido el smoke test del emulador x86_64 con páginas de 16 KB.

La APK de las publicaciones anteriores (workflow 51869131034 / artifact 17881177388 y workflow 51869723289 / artifact 17881182669) queda como entrega histórica y no debe confundirse con la compilación vigente indicada arriba.

**[APROBADO] Tecnología de producción:** Godot 4.8 estable + Voxel Tools GDExtension v1.7x. El director aprobó expresamente esta combinación el 2026-12-25 después de revisar los resultados de CI, la compatibilidad ELF de 16 KB, el emulador Android API 36 y el arranque ARM64 físico. La adopción tecnológica no demuestra todavía el rendimiento de un mundo grande ni de una simulación compleja: se deberán medir CPU/GPU, memoria, temperatura y batería cuando exista un prototipo autorizado y se definan dispositivos objetivo.


## 24. Estructura inicial del proyecto de producción

**[TERMINADO]** Se completó la base técnica inicial de producción en `game/`, separada de `prototypes/voxel_android/`. Este trabajo no implementa mecánicas ni contenido jugable.

Alcance completado:
- Proyecto Godot 4.8 Standard con escena principal vacía.
- Instalador reproducible de Voxel Tools GDExtension v1.7x, fijado por URL y SHA-256.
- Comprobación de que la extensión se carga y registra `VoxelTerrain`.
- Preset Android Gradle Debug con bibliotecas nativas sin comprimir, ETC2/ASTC activo y SDK objetivo 36.
- Automatización de exportación, comprobación de bibliotecas ELF de 16 KB, alineación del APK e instalación/arranque en emulador Android de 16 KB.
- Script POSIX independiente `game/tools/android_emulator_smoke.sh`.
- Avisos de licencia de Godot y Voxel Tools.

**[TERMINADO] Validación automatizada**
La ejecución [GitHub Actions 51875475008](https://github.com/ElFast-dev/Juego/actions/runs/51875475008) completó ambos jobs con `success`. Se comprobó:
- Arranque headless de la escena principal y marcador `VOXEL_PRODUCTION_BOOTSTRAP: PASS`.
- Bibliotecas Android ARM64 y x86_64 de Voxel Tools con alineación ELF de 16 KB, también desde un runner ARM64.
- Exportación APK mediante Gradle.
- Todas las bibliotecas nativas del APK compatibles con 16 KB, sin compresión ZIP; alineación APK correcta y target SDK 36.
- Instalación y arranque en emulador Android x86_64 con tamaño de página de 16 KB; el log registró `VOXEL_PRODUCTION_ANDROID_EMULATOR_TEST: PASS`.

**[TERMINADO] APK DEBUG de referencia**
- Artefacto: `juego-android-production-debug`, ID `17882783474`.
- Archivo: `juego-android-gradle-debug.apk`.
- Tamaño: **171.127.624 bytes**.
- SHA-256: `072f618765e7eb065cecb01446aae51d3774efc68dd1da1155e55817b207abd9`.
- Incluye ARM64-v8a y x86_64.
- Retención del artefacto GitHub Actions hasta el **25 de enero de 2027**.
- Es una compilación DEBUG de la estructura vacía; no es una versión jugable ni una publicación final.

**Límites que siguen vigentes**
No se incorpora jugador, cámara, terreno, controles, interfaz, edificios, colonos, economía, agua ni otra mecánica. El renderizador, la versión mínima de Android, las arquitecturas definitivas de distribución y los objetivos de rendimiento siguen pendientes. El identificador Android `org.elfast.juego.dev` es provisional.

**[TERMINADO] Validación física de la APK de producción**  
El director confirmó el 2026-12-25 que instaló y abrió correctamente en su teléfono Android físico la APK de producción del artefacto `juego-android-production-debug` (ID `17882783474`). No reportó cierres ni errores de arranque. La pantalla se ve gris porque esta compilación contiene intencionalmente una escena principal vacía: todavía no hay cámara, terreno, iluminación de mundo ni contenido visual. El resultado valida la instalación y el arranque en ese dispositivo; no valida aún rendimiento sostenido, consumo ni temperatura.

Documentación: [game/README.md](game/README.md).

## 26. Interacción táctil directa y construcción en movimiento

**[APROBADO] Reglas de juego**
- El jugador selecciona el bloque desde la coordenada exacta del contacto de pantalla; no se utiliza una mira fija.
- El contacto puede empezar en cualquier área libre de controles táctiles. El joystick y el botón de salto conservan prioridad en sus zonas.
- La zona reservada del joystick es circular, con radio táctil de 1,55 veces el radio dibujado; no bloquea toda la esquina inferior izquierda.
- La zona reservada del joystick se limita a una hitbox circular de 1,55 veces el radio visible, en lugar de bloquear toda la esquina inferior izquierda. El espacio restante vuelve a estar disponible para seleccionar bloques mientras otro dedo mueve al personaje.
- Un toque breve sobre una cara coloca césped (ID 1) en la celda contigua devuelta por `VoxelRaycastResult.previous_position`.
- Mantener la pulsación rompe el bloque devuelto por `VoxelRaycastResult.position`.
- La selección se actualiza cuando cambia el punto de contacto o la cámara. La distancia máxima de romper/colocar es de 8 bloques desde el jugador.
- No se añaden botones separados para romper y colocar.
- **La construcción debe poder realizarse mientras el jugador camina, salta, retrocede o se desplaza lateralmente**, siempre que el contacto de construcción sea independiente del joystick y del botón de salto.

**[EN DESARROLLO] Separación de gestos Android**
- Tras el umbral de pulsación mantenida, el mismo dedo mueve el cursor y gira la cámara simultáneamente; esta regla sustituye la separación exclusiva de versiones anteriores.
- Un dedo adicional, fuera de las zonas del joystick y salto, controla la cámara. Mientras gira la cámara, el rayo del dedo de edición se vuelve a calcular; por tanto, el bloque bajo el punto de contacto cambia con la vista.
- Al liberar el dedo de cámara, no se transfiere automáticamente el control de vista al dedo que continúa minando. Un nuevo arrastre puede volver a tomar la cámara.
- Un arrastre rápido de un solo dedo (más de 18 píxeles antes de superar 0,18 s) puede convertirse en gesto de cámara y cancelar la interacción.
- Una vez superados 0,18 s, el mismo dedo actualiza el punto de selección y aplica su delta `screen_relative` a la cámara; el rayo usa la nueva posición y orientación para pasar a bloques contiguos sin levantarlo.
- Un contacto que se mantiene estable puede romper tras 0,7 segundos sobre el mismo voxel. Cambiar de objetivo reinicia su temporizador.
- Un toque de hasta 0,18 segundos puede colocar; una pulsación entre 0,18 y 0,7 segundos se cancela. El límite de 0,18 s es provisional y requiere validación física.
- El toque de edición no se invalida porque el joystick o salto estén activos. Así se puede mover con un dedo y construir con otro, incluso durante el salto.
- No se puede romper ni colocar un voxel que atraviese la cápsula real del cuerpo. El voxel que sostiene los pies no recibe protección especial y puede romperse; el personaje cae al desaparecer el suelo. La colocación debajo del personaje durante un salto también sigue permitida cuando no invade la cápsula.
- Se rechaza editar fuera de los límites del terreno, en zonas no cargadas/editables, colocar sobre un voxel ocupado o atravesar el cuerpo del jugador.

**[EN DESARROLLO] Presentación de la rotura**
- Se eliminó el cubo temporal uniforme de color verde que se añadía durante dos frames al romper. No era parte del mundo ni un indicador: era una cubierta visual temporal.
- Voxel Tools actualiza las mallas de los chunks de forma asíncrona. Al retirar esa cubierta puede reaparecer brevemente el hueco visual mientras llegan las mallas vecinas. Se documenta como una limitación pendiente, en vez de mostrar una pieza verde que no coincide con la apariencia del terreno.
- Aumentar el presupuesto de trabajo de mallas en el hilo principal es una posible mitigación futura, pero puede causar pausas de frame; no se cambia sin medir primero el rendimiento en teléfono.

**[EN DESARROLLO] Verificación automatizada**
- Clasificación de toque, espera/cancelación, umbral de 18 píxeles y cambio entre arrastre rápido de cámara y arrastre de minería tras 0,18 s.
- Arrastre del mismo dedo desde el primer bloque hasta uno lateral, manteniendo la interacción activa y rompiendo el segundo bloque con su propio temporizador.
- Rotura permitida del vóxel de apoyo bajo los pies, manteniendo protección de la cápsula corporal.
- Independencia entre cursor voxel y cámara multitáctil; no reasignación automática al levantar el dedo de cámara.
- Construcción con joystick y salto activos y colocación de un bloque debajo de un jugador en el aire.
- Alcance de 8 bloques, raycast, selección de cara, colocación en la celda adyacente y rotura.
- Protección exclusiva de la cápsula corporal; el bloque de apoyo bajo los pies se puede romper.
- Remallado de terreno y comprobación Android API 36 de 16 KB.
- La aprobación automática no sustituye la validación de los gestos en el teléfono del director.

**[TERMINADO] Verificación automatizada de la revisión táctil — 2026-12-26**
- GitHub Actions [run #30](https://github.com/ElFast-dev/Juego/actions/runs/51909599223), commit de código `4dc829c861fa60cd42973e99613ffed69e07ffbf`: ambos trabajos terminaron con `success`.
- Validación headless: separación dedo de edición/cámara, clasificación de arrastre, zonas de joystick, cancelación de toque intermedio, colocación durante movimiento/salto, alcance 8, rotura sin cubo verde, protección de apoyo y construcción bajo el jugador en el aire.
- Emulador Android API 36 x86_64 con páginas de 16 KB: instalación y arranque confirmados.
- Validación estática ARM64: bibliotecas nativas ARM64-v8a y x86_64, ELF 16 KB y APK Gradle con bibliotecas nativas sin comprimir.
- Artefacto APK DEBUG: `juego-android-exploration-debug`, ID `17896704342`, retención hasta el **25 de enero de 2027**.
- Archivo `juego-android-exploration-debug.apk`, tamaño **171.159.415 bytes**, SHA-256 `2aee29e1243d3831983d64cdd95495f17948af0000ce42bf284f042060b5fb97`.

La validación automatizada no sustituye la prueba táctil en el teléfono del director, que sigue pendiente. La retirada del cubo temporal verde puede dejar visible un hueco fugaz mientras Voxel Tools regenera las mallas; el comportamiento visual y el rendimiento se deben evaluar en el dispositivo físico.

El informe comparativo y las fuentes de diseño se registran en [docs/INVESTIGACION_CONTROLES_TACTILES_ANDROID.md](docs/INVESTIGACION_CONTROLES_TACTILES_ANDROID.md).




## 27. Minería a corta distancia y escala física del jugador

**[APROBADO] Escala del mundo**
- Cada vóxel mide exactamente **1 × 1 × 1 metro**.
- El personaje controlado por el jugador mide **1,85 metros de altura**.
- La cápsula de Godot utiliza 1,85 m de altura total y conserva el radio técnico de 0,34 m ya usado por el prototipo. El radio no representa una decisión adicional sobre la anchura visual del personaje.
- La cámara permanece a 1,62 m sobre la base del personaje; esta altura visual no cambia la medida total de la cápsula.

**[TERMINADO] Corrección del picado cercano**
- Se elimina la antigua protección basada en una caja AABB de 1,04 m de ancho y 1,98 m de alto, que rechazaba bloques cercanos aunque no invadieran el cuerpo real.
- La protección corporal se calcula con la distancia entre el eje de la cápsula vertical y la caja del vóxel. Solo se impide romper o colocar cuando el bloque penetra la cápsula real.
- El bloque de apoyo bajo los pies ya no tiene protección especial y se puede romper; al desaparecer, el jugador cae por gravedad.
- El rayo de Voxel Tools continúa trabajando en coordenadas mundiales y entrega la distancia hasta la superficie impactada; la dificultad de corta distancia procedía de la protección local demasiado amplia, no de un alcance mínimo impuesto por el raycast.
- La pulsación mantenida puede continuar de un bloque a otro, y el dedo de edición puede desplazarse a un bloque lateral sin levantarlo.

**[TERMINADO] Pruebas de regresión — 2026-12-26**
- La cápsula física de la escena y la altura del controlador coinciden en **1,85 m**, con radio de 0,34 m.
- El bloque de prueba situado a **0,5 m** del eje del personaje queda fuera de la cápsula real y se puede seleccionar/romper sin alejarse.
- En una misma interacción mantenida, el primer bloque pasa a aire, el dedo se desplaza al bloque contiguo, el rayo selecciona el segundo y también se rompe sin levantar el dedo.
- El bloque que sostiene los pies se rompe correctamente en la prueba; el código restaura la celda después para no modificar el mundo inicial.
- GitHub Actions [run #38](https://github.com/ElFast-dev/Juego/actions/runs/51915501820), commit b577a1ea14368e5e5691e51ef85b60f71c1be5db: ambos trabajos terminaron con **success**. Pasaron los marcadores VOXEL_PLAYER_SCALE_1_85M, VOXEL_CLOSE_RANGE_BREAK, VOXEL_CONTINUOUS_BREAK_SEQUENCE, VOXEL_DRAG_TO_ADJACENT_BREAK y VOXEL_PLAYER_SUPPORT_BREAK.
- El emulador Android API 36 x86_64 con páginas de 16 KB instaló y arrancó la APK; el registro incluye VOXEL_EXPLORATION_ANDROID_EMULATOR_TEST: PASS. La validación ARM64, exportación Gradle, alineación de APK y bibliotecas nativas sin compresión también pasaron.
- Artefacto APK DEBUG: juego-android-exploration-debug, ID 17899895205, archivo juego-android-exploration-debug.apk, tamaño **171.163.907 bytes**, SHA-256 a40e433f2c8237bb920465b0cebefcd4a89746ee0a50bac7f6e212da7a82a4d8. Retención hasta el **25 de enero de 2027**. ZIP sin errores y checksum interno verificado con sha256sum -c.

**Pendiente:** el director debe confirmar la comodidad del gesto y la caída al romper el suelo en su teléfono Android físico. La CI y el emulador no sustituyen la validación táctil física.

Investigación técnica: [docs/INVESTIGACION_ROTURA_CORTA_DISTANCIA.md](docs/INVESTIGACION_ROTURA_CORTA_DISTANCIA.md).
## 28. Arrastre de minería y rotura del bloque bajo los pies

**[APROBADO] Comportamiento táctil solicitado el 2026-12-26**
- El jugador puede mantener el dedo mientras rompe un bloque y desplazar ese mismo dedo para seleccionar y romper otro bloque que esté al lado, sin levantarlo.
- Durante la pulsación mantenida, el mismo arrastre debe mover el cursor de bloque y girar la cámara simultáneamente, sin cancelar la minería.
- El movimiento de cámara continúa disponible con un segundo dedo. Un arrastre rápido que todavía no ha superado el umbral de toque breve puede seguir clasificándose como cámara.
- El bloque situado directamente debajo de los pies del jugador también se puede romper. Al quitar el apoyo, la gravedad debe hacer que el jugador caiga; no se mantiene una protección artificial del suelo.
- La cápsula de 1,85 m y radio técnico 0,34 m continúa impidiendo romper o colocar bloques que atraviesen el cuerpo.

**[EN DESARROLLO] Implementación y pruebas — 2026-12-26**
- Después de 0,18 s de interacción, el mismo dedo actualiza el punto de selección y aplica su delta `screen_relative` a la cámara. El cursor sigue la posición absoluta del dedo y la vista cambia con el desplazamiento.
- Si un segundo dedo está asignado a cámara, ese dedo controla la vista y el dedo de minería conserva solo el desplazamiento del cursor.
- El temporizador de 0,7 s se reinicia cuando el objetivo cambia de bloque. No se exige levantar el dedo entre bloques.
- Se sustituyó la prueba de protección del bloque de apoyo por una prueba que rompe temporalmente ese bloque, verifica que pasa a aire y lo restaura para no modificar el terreno inicial.
- Prueba nueva de integración: rompe el primer bloque, arrastra el mismo contacto más de 18 px hasta el lateral, verifica que el rayo selecciona el bloque contiguo y rompe el segundo manteniendo la interacción activa.
- Marcadores nuevos exigidos por CI/emulador: VOXEL_DRAG_TO_ADJACENT_BREAK: PASS y VOXEL_PLAYER_SUPPORT_BREAK: PASS.
- GitHub Actions run #38 y el emulador Android API 36 de 16 KB pasaron con los marcadores nuevos. La APK se publicó como artefacto 17899895205.
- La comprobación automática no sustituye la validación táctil en un teléfono Android físico.

El código se encuentra en game/scripts/first_person_player.gd; las pruebas están en game/scripts/production_bootstrap.gd.

## 29. Robustez del primer arranque Android

**[EN DESARROLLO] Incidencia reportada el 2026-12-26**
- El director informa que, después de instalar la APK, la primera apertura cierra la aplicación; al volver a abrirla, el mundo sí termina de cargar.
- El código anterior esperaba solo tres fotogramas antes de insertar los 18 bloques en `VoxelTerrain`. Ese tiempo fijo no garantizaba que `VoxelViewer` hubiera registrado la región inicial; además, el primer rechazo cerraba la aplicación mediante `get_tree().quit(1)`.
- Se sustituye la espera fija por reintentos temporizados que vuelven a enviar los bloques aún no aceptados mientras el visor prepara la región.
- Se amplían las ventanas de espera para mallas y colisión de aparición. Si la inicialización falla en un teléfono, la aplicación conserva la ventana abierta y muestra el motivo; en CI headless el fallo sigue devolviendo código distinto de cero.

**Criterios de validación**
- CI headless debe registrar `VOXEL_EXTENSION_READY: PASS` y `VOXEL_TERRAIN_BLOCK_ASSIGNMENT: PASS`.
- La prueba Android desinstala e instala una APK limpia, borra sus datos, realiza la primera apertura y comprueba tanto el mensaje de mundo listo como que el proceso permanece activo.
- La prueba automatizada no sustituye la comprobación del primer inicio en el teléfono físico del director.
