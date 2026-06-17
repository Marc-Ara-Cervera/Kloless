# Original User Request

## Initial Request — 2026-06-08T20:52:39+02:00

Rediseño global de la interfaz de la aplicación Kloless para implementar un estilo animado, veraniego y moderno, inspirado en ilustraciones vectoriales (estilo Adobe Illustrator) con curvas suaves, colores vibrantes y personajes interactivos a lo largo de toda la aplicación.

Working directory: c:\Users\arace\proyectos\Caloget
Integrity mode: development

## Requirements

### R1. Rediseño Vectorial Integral
Se debe rediseñar la interfaz de toda la aplicación manteniendo la funcionalidad existente (como el escáner de ingredientes) pero cambiando radicalmente el aspecto visual. El diseño debe basarse en el uso de gráficos de vectores (estilo Adobe Illustrator), empleando curvas suaves, formas orgánicas, líneas fluidas y una paleta de colores vibrantes y veraniega en todas las pantallas.

### R2. Animaciones Avanzadas y Personajes
La experiencia de usuario debe ser sumamente dinámica. Para ello, se deben integrar animaciones complejas y personajes interactivos utilizando paquetes externos potentes y optimizados para Flutter, como `lottie` o `rive`. Estas animaciones deben reaccionar a las interacciones del usuario en las pantallas principales.

## Acceptance Criteria

### Verificación Técnica y Visual
- [ ] El archivo `pubspec.yaml` debe incluir y configurar correctamente al menos una librería externa para animaciones avanzadas (ej. `lottie` o `rive`).
- [ ] Se deben haber incluido nuevos recursos vectoriales/animaciones (`.json` de Lottie o `.riv` de Rive) en una carpeta de recursos (assets) y esta debe estar registrada correctamente en `pubspec.yaml`.
- [ ] Todo el código de las pantallas principales debe reflejar modificaciones consistentes que apliquen fondos vibrantes, bordes redondeados y/o curvas personalizadas (mediante `ClipPath`, `CustomPaint` u otros widgets de Flutter).
- [ ] El proyecto modificado debe compilar exitosamente sin arrojar errores de dependencias, widgets perdidos o conflictos debido al rediseño de las vistas.

## Follow-up — 2026-06-10T19:00:00Z

Implementar un Agente Nutricional Autónomo completo en Caloget (proyecto Flutter) que amplíe la integración con la API de Open Food Facts, realice razonamiento multi-paso mediante cadenas de pensamiento y construya de forma dinámica la interfaz de resultados en la aplicación basándose en el análisis particular de cada alimento escaneado y el perfil del usuario.

Working directory: c:/Users/arace/proyectos/Caloget
Integrity mode: development

## Requirements

### R1. Agente Nutricional con Razonamiento y Herramientas Autónomas
El sistema de análisis debe basarse en un agente nutricional interactivo (utilizando la API de DeepSeek configurada en llm_ai_service.dart) que ejecute de manera autónoma y multi-paso llamadas a herramientas para ampliar o mejorar la búsqueda de información nutricional y alternativas saludables en Open Food Facts. Debe razonar en profundidad cruzando la información obtenida con las metas (los 7 tipos de GoalType), las alergias y la información biométrica del usuario antes de consolidar su evaluación. La API key debe mantenerse tal como está configurada actualmente.

### R2. Construcción Dinámica de Pantalla de Resultados en Flutter
La pestaña o pantalla de resultados de escaneo en Flutter debe ser modular y autoconstruirse de forma dinámica basándose en la respuesta estructurada del agente. Dependiendo del análisis del alimento (ej. si contiene grasas saturadas altas, ingredientes pro-inflamatorios, alérgenos detectados o macros ideales para ganar músculo), el agente definirá en su respuesta la estructura y las secciones específicas a renderizar (como tarjetas de advertencia de ingredientes particulares, desgloses interactivos de macros o carruseles de alternativas del supermercado favorito).

### R3. Conjunto de Pruebas de Integración y Validación Automatizada
El equipo de agentes debe desarrollar un conjunto robusto de pruebas automatizadas en app_test.dart que verifiquen el correcto funcionamiento de extremo a extremo del agente nutricional. Los tests deben simular escenarios realistas de escaneo para distintos tipos de alimentos y perfiles de usuario, asegurándose de que la interfaz en Flutter renderice de forma dinámica las secciones dictadas por el agente y que todos los tests pasen exitosamente con código de salida 0.

## Acceptance Criteria

### Comportamiento del Agente y Herramientas
- El agente realiza llamadas sucesivas a las herramientas de Open Food Facts para buscar información nutricional adicional y alternativas saludables cuando el producto es nocivo o no apto.
- La respuesta del agente incluye un objeto estructurado donde se especifican las secciones dinámicas a mostrar en la interfaz según el diagnóstico (ej. 'advertencias_ingredientes', 'explicacion_biometricos', 'alternativas_saludables').

### Renderizado Dinámico de la Interfaz (UI/UX)
- La pantalla de resultados de escaneo renderiza dinámicamente solo las secciones indicadas por el agente, eliminando la rigidez de las plantillas estáticas y utilizando componentes de diseño premium.
- Las advertencias de ingredientes no recomendados y el carrusel de alternativas saludables se visualizan correctamente si el agente los prescribe en su respuesta.

### Pruebas de Integración
- Ejecutar el comando `flutter test integration_test/app_test.dart` y comprobar que todos los escenarios de prueba pasen con éxito (código de salida 0).
- Los tests de integración verifiquen la correctitud del renderizado dinámico de la UI en base a la respuesta simulada o real del agente para al menos 3 perfiles y productos distintos.
