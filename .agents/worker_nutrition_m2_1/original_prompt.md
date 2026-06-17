Implementa el Milestone 2: Dynamic UI Render para el Agente Nutricional Autónomo.

1. Modifica `lib/screens/scan_result_approved_screen.dart`:
   - Lee `result.dynamicSections`.
   - Renderiza la sección de "SUGERENCIAS RECOMENDADAS" (carrusel/tarjetas de alternativas) únicamente si `result.dynamicSections.contains('alternativas_saludables')`.
   - Si `result.dynamicSections.contains('advertencias_ingredientes')`, muestra un contenedor/tarjeta con las advertencias correspondientes (aunque sea aprobado, si contiene ingredientes o nutrientes a tener en cuenta, o si el LLM inyectó esa sección).
   - Si `result.dynamicSections.contains('explicacion_biometricos')`, muestra una nueva sección estructurada (un `DuoCard` estilizado usando `SummerTheme` similar a las otras tarjetas) con el desglose de datos biométricos del usuario. Obtén el perfil del usuario usando `Provider.of<UserProfileProvider>(context, listen: false)`. Debe mostrar:
     * El BMR calculado del usuario (ej: `${profile.bmr.toStringAsFixed(0)} kcal/día`).
     * Su meta principal (ej: `profile.currentGoal` traducido a texto descriptivo).
     * Su peso y edad actuales como contexto.
     * Un breve mensaje explicativo que relacione sus requerimientos con el producto aprobado (ej: "Tu metabolismo basal es de X kcal, y este producto encaja con tus metas de definición").

2. Modifica `lib/screens/scan_result_warning_screen.dart`:
   - Lee `widget.result.dynamicSections`.
   - Renderiza la sección "ELEMENTOS A TENER EN CUENTA" (advertencias de ingredientes y nutrientes) únicamente si `widget.result.dynamicSections.contains('advertencias_ingredientes')`.
   - Renderiza la sección "ALTERNATIVAS RECOMENDADAS" (tarjetas de alternativas de supermercado) únicamente si `widget.result.dynamicSections.contains('alternativas_saludables')`.
   - Si `widget.result.dynamicSections.contains('explicacion_biometricos')`, muestra una nueva sección de datos biométricos estructurada (un `DuoCard` estilizado usando `SummerTheme`) similar a la descrita para la pantalla de aprobado. Obtén `UserProfileProvider` con `Provider.of<UserProfileProvider>(context, listen: false)`. Muestra el BMR, edad, peso, la meta actual, y explica brevemente por qué el alimento no se alinea con sus requerimientos.

3. Asegura que los componentes visuales de estas secciones mantengan el estilo veraniego ("Summer Theme"), utilizando bordes redondeados pronunciados, sombras planas estilo 3D (`boxShadow`), colores brillantes como `SummerTheme.primaryGreen`, `SummerTheme.warningOrange`, `SummerTheme.errorRed` y fuentes en negrita tipo Duolingo.
4. Ejecuta `flutter test test/app_test.dart` para verificar que el código compila y todas las pruebas previas pasan sin errores (código de salida 0).

MANDATORY INTEGRITY WARNING: DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A Forensic Auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

Por favor, escribe un reporte detallado en español en c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m2_1\handoff.md y envíame un mensaje por la herramienta de mensajería cuando termines indicando que la tarea está lista. Tu directorio de trabajo es c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m2_1.

## 2026-06-10T19:07:40Z
Tu directorio de trabajo es c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m2_1. Lee el archivo de instrucciones c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m2_1\original_prompt.md e implementa el Milestone 2. Cuando termines, escribe tu reporte en handoff.md en tu directorio de trabajo y envíame un mensaje por la mensajería.
