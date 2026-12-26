# Investigación técnica: motor para videojuego voxel en Android

> **Fecha de consulta:** 2026-12-25  
> **Estado:** [APROBADO] — investigación terminada y selección tecnológica aprobada por el director el 2026-12-25.  
> **Alcance:** comparar Godot, Unity y Unreal Engine para el concepto actual.  
> **Decisión del director:** Android es la plataforma objetivo.  
> **Importante:** este informe recomienda una opción, pero no autoriza iniciar la implementación ni incorporar dependencias.

## 1. Resumen ejecutivo

**[APROBADO] Godot 4.8 estable como motor de producción**, tras superar la prueba técnica Android y recibir aprobación expresa del director.

Razones:
- El motor es gratuito y de código abierto bajo MIT, sin regalías por los juegos creados con él.
- Dispone de un renderizador Mobile diseñado para escenas sencillas en dispositivos móviles y de un renderizador Compatibility para hardware móvil de menor nivel.
- Su exportación oficial a Android está documentada y Godot 4.8 puede configurar automáticamente SDK y Java.
- Existe Voxel Tools, un proyecto comunitario con licencia MIT que ya proporciona terreno voxel editable, generación por chunks, túneles, modificaciones en tiempo real y streaming de datos.
- Voxel Tools documenta bibliotecas GDExtension para Android ARM64.

**Riesgo principal:** la edición GDExtension de Voxel Tools es más reciente y tiene menos pruebas que su edición como módulo. Además, sus bibliotecas nativas precompiladas deben verificarse para compatibilidad con páginas de memoria de 16 KB. Esta compatibilidad no se debe dar por supuesta.

La recomendación no es «Godot ya está elegido», sino «Godot merece ser la primera opción que se valide». Si Voxel Tools no supera la prueba Android, habrá que comparar una implementación propia de chunks con Unity antes de tomar una decisión final.

## 2. Requisitos del proyecto que condicionan la elección

Derivados del GDD vigente:

- Juego 3D de vóxeles, en primera persona.
- Android como plataforma objetivo.
- Terreno modificable directamente.
- Ingeniería ambiental y simulación simplificada.
- Mundo procedural.
- Gestión de colonias.
- Herramientas y recursos gratuitos.
- Preferencia por pocas funcionalidades terminadas y fiables.

Criterios técnicos adicionales para Android:
- Rendimiento sostenido y consumo moderado de batería.
- Uso eficiente de CPU, GPU y memoria.
- Generación y actualización de mallas voxel sin bloquear la interacción.
- Carga y descarga de regiones del mundo.
- Controles táctiles y escalado de interfaz.
- Compilación ARM64 y compatibilidad con tamaños de página de memoria de 16 KB.
- Compatibilidad con los requisitos actuales de publicación, si se decide usar Google Play.

No se ha definido todavía el rango de dispositivos Android al que se quiere llegar. Por tanto, no es correcto fijar aún un SoC mínimo, memoria mínima, tasa de fotogramas o nivel gráfico objetivo.

## 3. Comparativa de motores

| Criterio | Godot 4.8 | Unity 6 LTS | Unreal Engine 5.9 |
|---|---|---|---|
| Coste inicial | Gratis | Personal gratis con límite financiero | Gratis para desarrollo de juegos |
| Licencia | MIT | Propietaria; Personal sujeta a condiciones | EULA de Epic |
| Regalías | No | No | 5 % sobre ingresos brutos del producto por encima del primer millón de USD de ingresos de por vida, según EULA estándar |
| Android | Exportación oficial | Compatibilidad oficial | Compatibilidad oficial |
| Renderizado móvil | Mobile y Compatibility | URP y APIs Vulkan / OpenGL ES | Rutas Mobile, OpenGL ES 3.2 y Vulkan |
| Soporte de API 36 | SDK Android 36 documentado para Godot 4.8 | Documentación de Unity 7 Beta admite API 35/36; verificar la versión LTS elegida | SDK 36 recomendado en UE 5.9; el valor predeterminado de envío indicado en sus notas es 34, por lo que habría que configurar y probar el objetivo requerido |
| Tecnología voxel incluida | No integrada en el motor; existe Voxel Tools | No integrada; requeriría sistema propio o paquete externo | No integrada; requeriría sistema propio o plugin |
| Riesgo destacado | GDExtension Voxel Tools menos probada | Umbral de elegibilidad de Unity Personal y sistema voxel por desarrollar | Más carga de herramientas/producción y regalías si se supera el umbral |

### 3.1. Godot 4.8

**Ventajas verificadas**
- Godot se distribuye bajo licencia MIT. Puede utilizarse comercialmente sin pagar regalías; al redistribuir el motor debe incluirse el aviso de copyright y licencia. Fuente: https://godotengine.org/license/
- Godot ofrece tres renderizadores. Mobile está orientado a dispositivos móviles y escenas sencillas; Compatibility está orientado a hardware de menor nivel. Fuente: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
- Godot 4.8 es una versión estable publicada el 10 de diciembre de 2026. No se recomienda adoptar una versión de desarrollo para el proyecto. Fuente: https://godotengine.org/download/archive/
- La documentación de Godot 4.8 describe exportación a Android y configuración del SDK/Java; desde 4.8 existe configuración automática del entorno Android. Fuente: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html
- La documentación de requisitos distingue Android 7 o superior para Compatibility y Android 9 o superior para Mobile/Forward+, pero son compatibilidades del motor y no garantizan que un mundo voxel exigente funcione bien en esos dispositivos. Fuente: https://docs.godotengine.org/en/4.8/about/system_requirements.html

**Voxel Tools**
- Proyecto: https://github.com/Zylann/godot_voxel
- Licencia declarada: MIT. Fuente: https://github.com/Zylann/godot_voxel/blob/master/LICENSE.md
- Incluye terreno 3D editable durante el juego, túneles, voladizos, destrucción/creación, mallas divididas por chunks, integración física, streaming de datos y generadores personalizados.
- La documentación de instalación indica que la edición GDExtension es más reciente y menos probada que la edición módulo. También advierte que puede contener fallos que no aparecen en la edición módulo.
- La configuración documentada de GDExtension incluye Android ARM64 y Android x86_64.
- La edición módulo exige una compilación personalizada de Godot y plantillas de exportación compatibles. La edición GDExtension permite usar una versión oficial del motor, pero tiene el riesgo de madurez indicado.

Fuentes:
- https://github.com/Zylann/godot_voxel
- https://voxel-tools.readthedocs.io/en/latest/getting_the_module/
- https://github.com/Zylann/godot_voxel/blob/master/LICENSE.md

**Conclusión adoptada:** fue la opción seleccionada para producción porque ofrece la ruta más directa hacia terreno voxel editable sin coste de licencia ni regalías, y la integración concreta superó la prueba de carga, generación/edición, CI Android con páginas de 16 KB y arranque físico ARM64. El riesgo restante es el rendimiento y mantenimiento a escala, no la compatibilidad básica demostrada.

### 3.2. Unity 6 LTS

**Ventajas verificadas**
- Unity soporta Android 8.0 o posterior.
- En Android admite Vulkan y OpenGL ES 3.1/3.2; URP está soportado y HDRP no lo está.
- La documentación de Unity 7 Beta indica que se pueden orientar proyectos a API 35 y 36; antes de seleccionar Unity habría que confirmar las mismas capacidades en la rama LTS exacta que se adoptaría.
- Unity Personal no tiene coste mientras se cumplan sus condiciones: el umbral financiero es de 200.000 USD durante los últimos 12 meses. Si se supera, se exige un nivel de licencia superior. La documentación de Unity indica que no cobra regalías sobre ingresos de juegos.

Fuentes:
- https://docs.unity.com/en-us/engine/7000.0/manual/platform-specific/android/introducing/requirements-and-compatibility
- https://unity.com/pages/license-compliance
- https://unity.com/blog/unity-is-canceling-the-runtime-fee

**Desventajas para este proyecto**
- El motor no proporciona por sí mismo el sistema de terreno voxel editable requerido.
- Habría que implementar el sistema de chunks/meshing/almacenamiento o adoptar un paquete externo gratuito cuya licencia, mantenimiento y compatibilidad Android deban auditarse.
- Unity Personal es gratuito solo mientras se mantenga la elegibilidad financiera. El límite es una condición relevante para un producto que pudiera crecer.

**Conclusión parcial:** alternativa técnica seria, especialmente si una implementación propia de vóxeles resulta preferible. No aporta una solución voxel gratuita y mantenible tan directa como el candidato Voxel Tools de Godot.

### 3.3. Unreal Engine 5.9

**Ventajas verificadas**
- Unreal dispone de rutas de renderizado específicas para móvil y soporte para Android.
- Las notas de Unreal Engine 5.9 recomiendan Android SDK 36, pero indican que el SDK objetivo predeterminado para distribución es 34; para publicar en Google Play habrá que establecer el objetivo que exige la política vigente.
- Unreal 5.6 y posteriores admiten dispositivos con páginas de memoria de 16 KB según la guía Android para Unreal.
- La licencia estándar de Unreal permite desarrollar juegos sin pagar por adelantado, pero aplica una regalía del 5 % a los ingresos brutos de por vida del producto que superen el primer millón de USD, con exclusiones específicas.

Fuentes:
- https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes
- https://developer.android.com/games/engines/unreal/unreal-on-android
- https://www.unrealengine.com/news/whats-changing-in-the-unreal-engine-eula-with-5-9

**Desventajas para este proyecto**
- El motor no incorpora el sistema de terreno voxel editable que necesita el concepto.
- Su conjunto de herramientas y enfoque gráfico son más amplios de lo necesario para un juego voxel estilizado dirigido a móviles; habría que limitar deliberadamente funciones y complejidad.
- El modelo de regalías no encaja tan bien como la licencia MIT de Godot con la preferencia de que todo pueda mantenerse gratuito a medida que el juego crezca.

**Conclusión parcial:** técnicamente viable, pero no es la primera opción para este alcance y las restricciones económicas definidas.

## 4. Requisitos Android que afectan a los tres motores

### 4.1. Nivel de API de Google Play

A fecha de esta investigación, desde el 31 de agosto de 2026 las aplicaciones nuevas y las actualizaciones enviadas a Google Play deben orientar a Android 16, API 36 o superior.

Esto es el nivel objetivo de la aplicación (targetSdkVersion); no determina por sí solo la versión mínima de Android que se puede soportar. El nivel mínimo de instalación (minSdkVersion) se decide por separado según compatibilidad y público objetivo.

Fuente oficial: https://support.google.com/googleplay/android-developer/answer/11926878

### 4.2. Páginas de memoria de 16 KB

Android 15 incorporó dispositivos que pueden utilizar páginas de memoria de 16 KB. Las aplicaciones que contienen código nativo C/C++ o bibliotecas compartidas deben verificar que todas esas bibliotecas estén alineadas correctamente.

La documentación de Android indica que, desde el 1 de febrero de 2027, las actualizaciones de aplicaciones que no admitan páginas de 16 KB no podrán publicarse en Google Play. Es un requisito cercano a la fecha de esta investigación y debe comprobarse desde el primer prototipo, no dejarse para el lanzamiento.

Fuentes:
- https://developer.android.com/guide/practices/page-sizes
- https://developer.android.com/guide/practices/page-sizes#compile_app_16kb

Consecuencia para Godot y Voxel Tools:
- Godot utiliza código nativo.
- Voxel Tools GDExtension distribuye bibliotecas nativas.
- No basta con que exista un binario Android ARM64: hay que revisar su alineación ELF de 16 KB y probarlo en un entorno de página de 16 KB.
- Si los binarios precompilados no cumplen, habrá que investigar su recompilación con un NDK compatible y volver a verificar la compatibilidad.

## 5. Restricciones de rendimiento específicas del juego

Estas son implicaciones técnicas del concepto, no mecánicas adicionales.

### 5.1. Terreno voxel

La estrategia de renderizar cada bloque como objeto individual no es adecuada para un mundo grande. El enfoque habitual es agrupar vóxeles por chunks y generar mallas que omitan las caras internas que no se ven.

Es necesario limitar:
- Número de chunks activos.
- Frecuencia y coste de reconstrucción de mallas.
- Memoria de los datos voxel.
- Número de materiales y llamadas de dibujo.
- Distancia de visibilidad y detalle.
- Trabajo de CPU en el hilo principal.

Voxel Tools ya documenta una arquitectura basada en mallas por chunks y streaming, lo cual reduce la cantidad de trabajo inicial si su integración funciona.

### 5.2. Agua y cambios del terreno

La simulación hidráulica debe ser independiente del renderizado. Actualizar agua no debería obligar a reconstruir toda la geometría del mundo en cada paso. Las regiones afectadas deben poder actualizarse de forma acotada.

Esto es especialmente importante en móviles por la limitación de CPU/GPU, memoria y batería. La documentación de Godot también advierte que el rendimiento GPU móvil depende del hardware y que los sombreadores complejos, el overdraw y la concentración de geometría pueden penalizar mucho.

Fuente: https://docs.godotengine.org/en/stable/tutorials/performance/gpu_optimization.html

## 6. Decisión tecnológica y configuración todavía pendiente

**[APROBADO]** El director aprobó Godot 4.8 estable como motor de producción y Voxel Tools GDExtension v1.7x como tecnología voxel inicial el 2026-12-25, después de revisar las pruebas técnicas en Android y teléfono ARM64.

Base tecnológica adoptada:
- Godot 4.8 Standard.
- Voxel Tools GDExtension v1.7x.
- Exportación Android mediante Gradle con bibliotecas nativas sin comprimir, configuración que superó las verificaciones ELF/ZIP de 16 KB y el smoke test Android.

Decisiones que siguen pendientes y no quedan implícitas en la aprobación del motor:
- Renderizador Mobile como primer candidato de evaluación; Compatibility solo si la cobertura de hardware objetivo lo exige y el presupuesto gráfico lo permite. Ninguno queda seleccionado todavía.
- Lenguaje de scripting y uso de código nativo.
- Versión mínima de Android, dispositivos objetivo y metas de FPS/memoria/temperatura/batería.
- Arquitectura y alcance del mundo voxel y de la simulación de colonia.

La decisión se basa en coste/licencia, disponibilidad de la tecnología voxel y compatibilidad ya probada. No implica que Godot vaya a rendir mejor que Unity o Unreal en todos los dispositivos ni demuestra rendimiento de producción a escala.

## 7. Resultado de la prueba técnica y límites pendientes

**[TERMINADO]** La prueba técnica se completó en un proyecto aislado, sin introducir mecánicas de producción. El workflow [51870598047](https://github.com/ElFast-dev/Juego/actions/runs/51870598047) pasó ambos jobs: test voxel headless, exportaciones Android, verificaciones ELF/ZIP de 16 KB, publicación del APK y ejecución en emulador Android API 36 de 16 KB. El director confirmó además que instaló y abrió el APK en un teléfono ARM64 físico sin fallos reportados.

La prueba midió compatibilidad funcional básica, no rendimiento a escala. No se han fijado valores de FPS, memoria, temperatura, batería ni resolución porque todavía no se han definido los dispositivos objetivo. Esos valores deberán acordarse antes de evaluar el rendimiento de un prototipo representativo.

La adopción aprobada no debe cambiarse silenciosamente. Si aparecen incompatibilidades, problemas de mantenimiento o resultados de rendimiento insuficientes, se documentarán y se presentará una propuesta al director antes de sustituir el motor o la extensión.

## 8. Decisiones todavía pendientes del director

- **[APROBADO]** Godot 4.8 estable como motor de producción.
- **[APROBADO]** Voxel Tools GDExtension v1.7x como tecnología voxel adoptada.
- **[IDEA]** Renderizador Mobile o Compatibility como configuración definitiva.
- **[IDEA]** Versión mínima de Android y gama de dispositivos.
- **[IDEA]** Objetivo de FPS, memoria y calidad gráfica.
- **[IDEA]** Lenguaje de scripting y uso de código nativo.
- **[IDEA]** Publicación en Google Play u otros canales.

## 9. Fuentes principales consultadas

### Godot
- Licencia: https://godotengine.org/license/
- Archivo y versiones estables: https://godotengine.org/download/archive/
- Exportación Android 4.8: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html
- Requisitos de sistema 4.8: https://docs.godotengine.org/en/4.8/about/system_requirements.html
- Renderizadores: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
- Optimización GPU: https://docs.godotengine.org/en/stable/tutorials/performance/gpu_optimization.html
- Voxel Tools: https://github.com/Zylann/godot_voxel
- Voxel Tools: instalación y exportación: https://voxel-tools.readthedocs.io/en/latest/getting_the_module/
- Voxel Tools MIT: https://github.com/Zylann/godot_voxel/blob/master/LICENSE.md

### Unity
- Compatibilidad Android: https://docs.unity.com/en-us/engine/7000.0/manual/platform-specific/android/introducing/requirements-and-compatibility
- Elegibilidad de licencias: https://unity.com/pages/license-compliance
- Cancelación de Runtime Fee: https://unity.com/blog/unity-is-canceling-the-runtime-fee

### Unreal Engine
- Notas de Unreal 5.9: https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes
- Requisitos Android: https://dev.epicgames.com/documentation/unreal-engine/android-development-requirements-for-unreal-engine?application_version=5.9
- EULA 5.9: https://www.unrealengine.com/news/whats-changing-in-the-unreal-engine-eula-with-5-9
- Android y páginas 16 KB: https://developer.android.com/games/engines/unreal/unreal-on-android

### Android
- Requisitos de API objetivo de Google Play: https://support.google.com/googleplay/android-developer/answer/11926878
- Compatibilidad con páginas de 16 KB: https://developer.android.com/guide/practices/page-sizes

---

## 10. Historial

| Fecha | Estado | Entrada |
|---|---|---|
| 2026-12-25 | [TERMINADO] | Investigación comparativa documental de Godot, Unity y Unreal para el objetivo Android. |
| 2026-12-25 | [APROBADO] | Godot 4.8 estable como motor de producción y Voxel Tools GDExtension v1.7x como tecnología voxel adoptada, tras pruebas Android y aprobación expresa del director. |
