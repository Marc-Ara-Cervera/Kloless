# Original User Request

## 2026-06-09T08:45:20Z

Rediseñar la pantalla de perfil (`profile_screen.dart` y `user_profile_provider.dart`) en la app Flutter "Caloget" para incluir datos biométricos (edad, peso, altura, género) organizados en secciones visualmente separadas. Ampliar los objetivos disponibles, calcular automáticamente la Tasa Metabólica Basal (BMR/TMB) mediante la fórmula de Mifflin-St Jeor, e integrar estos datos en el contexto de la IA para una hiper-personalización.

Working directory: c:/Users/arace/proyectos/Caloget
Integrity mode: development (se permite el uso de librerías/paquetes externos de Flutter para mejorar la UI)

## Requirements

### R1. Datos Biométricos y Cálculo de TMB
Modificar `user_profile_provider.dart` para almacenar en `SharedPreferences` la edad, el peso (kg), la altura (cm) y el género del usuario. El provider debe calcular y exponer automáticamente la Tasa Metabólica Basal (TMB/BMR) utilizando la ecuación de Mifflin-St Jeor cada vez que cambien estos datos.

### R2. Rediseño Modular de la UI
Refactorizar `profile_screen.dart` para separar la información en tarjetas o secciones visuales claras (ej: "Mis Datos Biométricos", "Mi Meta Principal", "Mis Preferencias de Compra"). Se fomenta buscar e integrar paquetes de pub.dev (sliders atractivos, selectores giratorios) para que la introducción de datos como el peso o la altura sea moderna y muy pulida visualmente.

### R3. Ampliación de Objetivos
Expandir el enumerador `GoalType` y la interfaz para abarcar más matices (ej: Volumen, Definición, Rendimiento Deportivo, Salud General, además de los actuales).

### R4. Contexto Enriquecido para la IA
Localizar la construcción del "user prompt" (posiblemente en `llm_ai_service.dart` u otro servicio responsable de comunicarse con DeepSeek) e inyectar de forma clara los nuevos datos: peso, altura, edad, género y el BMR calculado, de forma que el LLM pueda hacer recomendaciones caloríficas específicas.

## Acceptance Criteria

### Verificación Funcional (Agent-as-judge)
- [ ] La app debe compilar correctamente (`flutter build` o analizado sin errores) tras instalar posibles nuevos paquetes.
- [ ] Al modificar los datos biométricos en la UI, el estado cambia, el BMR se actualiza matemáticamente de forma correcta y los datos persisten al reiniciar (SharedPreferences).
- [ ] El payload de texto que se envía a la IA incluye explícitamente los campos biológicos y el BMR.
- [ ] La pantalla de perfil está subdividida en múltiples contenedores o tarjetas, evitando que sea una única lista plana de campos de texto.

## 2026-06-10T19:00:00Z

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
