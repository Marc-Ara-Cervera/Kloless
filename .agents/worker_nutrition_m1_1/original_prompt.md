Implementa el Milestone 1 para el Agente Nutricional Autónomo:

1. Modifica la clase `ScanResult` en `lib/services/ai_scanner_service.dart` para incluir la propiedad `final List<String> dynamicSections` (inicializada por defecto en una lista vacía `const []` o pasada al constructor). (Esto ya está parcialmente hecho, pero verifícalo).
2. En `AIScannerService.evaluateData` de `lib/services/ai_scanner_service.dart`, asegúrate de inicializar y rellenar `dynamicSections` según el veredicto en todos los retornos de la función:
   - Si no es aprobado o hay advertencias de nutrientes/ingredientes (`ingredientWarnings.isNotEmpty` o `badNutrients.isNotEmpty` o `badIngredients.isNotEmpty`), añade `'advertencias_ingredientes'`.
   - Si hay alternativas disponibles o sugeridas (o si el producto no es aprobado y se buscan alternativas), añade `'alternativas_saludables'`.
   - Incluye siempre `'explicacion_biometricos'` para justificar el BMR y las metas del usuario.
   - Pásalo al constructor del `ScanResult` retornado.
3. Modifica `LLMAiService.evaluateWithAI` en `lib/services/llm_ai_service.dart`:
   - Agrega el parámetro `dynamic_sections` (un array de strings) como obligatorio en la definición de la herramienta `registrar_evaluacion_nutricional`.
   - En el system prompt de DeepSeek, indica claramente a la IA que decida qué secciones dinámicas renderizar en la UI basándose en el análisis particular del alimento y perfil:
     * `'advertencias_ingredientes'` si se detectan ingredientes refinados, azúcares añadidos, grasas saturadas altas o alérgenos.
     * `'explicacion_biometricos'` para mostrar desgloses o relacionar el análisis con el BMR, la edad, el peso o las metas.
     * `'alternativas_saludables'` para recomendar alternativas si el producto no es aprobado o tiene advertencias.
   - En el procesamiento de la llamada a `registrar_evaluacion_nutricional` (línea 273), extrae `dynamic_sections` de los argumentos de la función (como una lista de strings) y pásalo al constructor del `ScanResult` creado.
   - Si se ejecuta el flujo de fallback local (cuando la API Key está vacía o el servicio de red falla), asegúrate de que el `ScanResult` devuelto mantenga y propague los `dynamicSections` del resultado local `localEval.dynamicSections`.
4. Ejecuta el comando `flutter test test/app_test.dart` para asegurarte de que el código compila y las pruebas existentes siguen pasando exitosamente (código de salida 0).

MANDATORY INTEGRITY WARNING: DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A Forensic Auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

Por favor, escribe un reporte detallado en español en c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m1_1\handoff.md y envíame un mensaje por la herramienta de mensajería cuando termines indicando que la tarea está lista. Tu directorio de trabajo es c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m1_1.

## 2026-06-10T19:05:17Z
Tu directorio de trabajo es c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m1_1. Lee el archivo de instrucciones c:\Users\arace\proyectos\Caloget\.agents\worker_nutrition_m1_1\original_prompt.md e implementa el Milestone 1. Cuando termines, escribe tu reporte en handoff.md en tu directorio de trabajo y envíame un mensaje de confirmación por la mensajería.
