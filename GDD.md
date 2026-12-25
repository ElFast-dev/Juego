# GDD — Documento de diseño del videojuego

> **Estado del proyecto:** definición inicial / preproducción.  
> **Nombre del juego:** sin definir.  
> **Versión del documento:** 0.2  
> **Última actualización:** 2026-12-25  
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
- **[PROPUESTA]** Excavar, retirar, colocar y reemplazar vóxeles.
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

### 12.2. Decisiones técnicas pendientes

- **[IDEA]** Seleccionar motor de juego y versión.
- **[IDEA]** Seleccionar lenguaje y herramientas de desarrollo.
- **[IDEA]** Definir versión mínima de Android, gama de dispositivos y objetivos de rendimiento.
- **[IDEA]** Definir renderizador móvil, compatibilidad de GPU y requisitos de memoria de 16 KB.
- **[IDEA]** Diseñar arquitectura de vóxeles, guardado, generación procedural y simulación.
- **[IDEA]** Definir estrategia de rendimiento, pruebas y automatización.

Antes de elegir tecnologías se deben investigar opciones gratuitas, licencias, capacidades, limitaciones y adecuación al proyecto. No hay motor, lenguaje, plataforma ni arquitectura técnica aprobados.

## 13. Alcance y planificación

**Estado actual:** definición inicial / preproducción.

No existe todavía un MVP aprobado, una lista cerrada de funcionalidades, un calendario, una plataforma objetivo ni una versión de lanzamiento definida.

**[PROPUESTA]** Definir un primer prototipo pequeño que valide la interacción entre el mundo voxel modificable, el sistema de agua y una actividad básica de gestión de colonias. El contenido y los criterios de aceptación deben acordarse antes de implementarlo.

No se debe iniciar una implementación de juego basándose únicamente en esta propuesta.

## 14. Preguntas abiertas para el director

Estas cuestiones no deben resolverse por suposición:

1. ¿Se aprueba Godot 4.8 como motor candidato y Voxel Tools GDExtension como primera tecnología a validar? La recomendación y sus riesgos están en la investigación técnica Android.
2. ¿Qué acciones directas puede realizar el jugador además de dirigir la colonia?
3. ¿Qué grado de autonomía deben tener los habitantes?
4. ¿Qué reglas concretas debe tener el agua y qué fenómenos se simularán?
5. ¿Qué libertad y límites tendrá la modificación del terreno?
6. ¿Cómo se construirán, reconocerán y administrarán los edificios?
7. ¿Qué objetivos, desafíos y progresión tendrá una partida?
8. ¿Qué alcance debe tener el primer prototipo?

## 15. Registro de decisiones y cambios

| Fecha | Estado | Decisión o cambio | Origen |
|---|---|---|---|
| 2026-12-25 | [APROBADO] | Juego voxel de gestión de colonias en primera persona. | Decisión del director en la conversación del proyecto. |
| 2026-12-25 | [APROBADO] | El jugador desempeña el papel de líder de la colonia. | Decisión del director. |
| 2026-12-25 | [APROBADO] | Android es la plataforma objetivo. | Decisión del director. |
| 2026-12-25 | [APROBADO] | El mundo es procedural. | Decisión del director. |
| 2026-12-25 | [APROBADO] | Simulación ambiental simplificada. | Decisión del director. |
| 2026-12-25 | [APROBADO] | Combinación de modificación directa del terreno e ingeniería ambiental. | Opción C elegida por el director. |
| 2026-12-25 | [APROBADO] | Gestión del agua inspirada como referencia en Timberborn. | Preferencia expresada por el director. |
| 2026-12-25 | [APROBADO] | Desarrollo con herramientas y recursos gratuitos; sin imágenes generadas por IA. | Instrucciones del director. |
| 2026-12-25 | [APROBADO] | El director conserva la autoridad final sobre diseño y alcance. | Instrucciones del director. |
| 2026-12-25 | [TERMINADO] | Creación de los documentos iniciales `AGENTS.md` y `GDD.md`. | Configuración documental del repositorio. |

---

## Regla de mantenimiento

Toda nueva decisión aprobada debe reflejarse aquí con su fecha y origen. Toda propuesta debe permanecer identificada como propuesta hasta que el director la apruebe. Cuando una funcionalidad se implemente, debe pasar por `[EN DESARROLLO]` y luego a `[TERMINADO]` solo después de verificarse. El GDD debe describir el estado real del proyecto, no el estado deseado.


## 16. Investigación técnica de motores para Android

**[TERMINADO]** Se realizó una investigación comparativa de Godot, Unity y Unreal Engine teniendo en cuenta el objetivo Android, la naturaleza voxel del mundo, las restricciones de coste, el renderizado móvil, las licencias y la compatibilidad con los requisitos actuales de Google Play.

Documento: [docs/INVESTIGACION_MOTOR_ANDROID.md](docs/INVESTIGACION_MOTOR_ANDROID.md).

**[PROPUESTA]** Godot 4.8 estable es el candidato principal para validar, con Voxel Tools GDExtension como primera tecnología voxel a evaluar. El motor no está aprobado todavía. La extensión tiene menos pruebas que la edición módulo y debe verificarse en Android ARM64 y con páginas de memoria de 16 KB antes de adoptar la tecnología.

La investigación y la recomendación no autorizan implementar el juego. La aprobación del motor y del alcance del prototipo corresponde al director.
