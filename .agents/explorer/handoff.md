# Estrategia de Pruebas E2E: Caloget Profile Redesign

## 1. Observación
- Según `TEST_INFRA.md` y `original_prompt.md`, se deben implementar tests de integración tipo caja opaca (Opaque-box) en `integration_test/app_test.dart` guiados por los requisitos.
- Los requisitos principales (Features) son: Introducción de datos biométricos (edad, peso, altura, género), Cálculo y persistencia de la TMB (Mifflin-St Jeor), Ampliación de objetivos y la Inyección de contexto en la IA.
- Actualmente, `profile_screen.dart` y `user_profile_provider.dart` no contienen estos campos biométricos, por lo que el Trabajador (Implementador) primero deberá añadirlos para que las pruebas pasen, o bien, el tester diseñará las pruebas asumiendo que los Key/Widgets apropiados existirán.
- En `llm_ai_service.dart` se utiliza `http.post` hacia la API de DeepSeek para enviar el *prompt* de la IA.

## 2. Cadena Lógica
Para cumplir con los Tiers definidos en `TEST_INFRA.md` utilizando `integration_test`:

**A. Tier 1 y 2 (Category-Partition & Boundary Value Analysis):**
- **Inputs Biométricos:** El test debe buscar campos de texto/sliders para edad, peso, altura. Debe probar valores límite (ej. edad 18, edad 100, peso 40kg, peso 200kg) e interactuar con ellos mediante `tester.enterText` o drag actions.
- **TMB:** Tras introducir los datos, verificar en la UI que se renderiza el valor de TMB correcto calculando localmente (ej: hombre de 25 años, 180cm, 80kg -> BMR esperado).

**B. Persistencia (SharedPreferences):**
- Cerrar y reabrir la app no es trivial en `integration_test` sin estado, por lo que se debe usar `SharedPreferences.getInstance()` dentro del test tras la interacción de UI para verificar que las claves (`user_age`, `user_weight`, etc.) se han guardado con los valores introducidos.

**C. Ampliación de Objetivos (Tier 3 Pairwise):**
- Testear combinaciones de biometría + Objetivo (ej. Mujer, 30 años, Objetivo: Volumen vs Hombre, 40 años, Objetivo: Definición) seleccionándolas en los *Dropdowns* o Tarjetas (GoalCards).

**D. Inyección de Contexto a la IA:**
- Para validar R4 sin gastar llamadas reales a DeepSeek ni requerir la API key, el test de integración debe inyectar un *Mock* del cliente HTTP (`http.Client`) o del `LLMAiService` antes de hacer `runApp()`. El mock verificará que el texto del `userPrompt` interceptado contenga explícitamente el BMR, la edad, peso, altura y género ingresados en la pantalla de perfil.

**E. Scenarios (Tier 4):**
- Escenario 1: Flujo completo desde una instalación limpia (SharedPreferences vacío), llenado del perfil, selección de "Volumen", y comprobación del BMR exacto.
- Escenario 2: Actualización de un perfil existente (SharedPreferences precargado), cambio a "Bajar de Grasa", y simulación de un escaneo para verificar que el prompt interceptado usa los nuevos valores biométricos.

## 3. Advertencias / Caveats
- No se ha investigado si el *Implementador* usará Sliders, TextFields o un ScrollPicker para la biometría. Por tanto, el Tester debe coordinar con el Implementador para usar `Key` específicos (ej. `Key('weight_input')`) que faciliten el `tester.tap()`.
- La interceptación del mock HTTP en pruebas de integración completas requiere que la app permita inyección de dependencias (por ejemplo, pasando un `client` opcional a `LLMAiService`). Si no es así, se deberá testear indirectamente el estado interno del Provider.

## 4. Conclusión
El plan de acción para el Worker que escriba las pruebas es:
1. Crear el archivo `integration_test/app_test.dart` importando `integration_test` y `flutter_test`.
2. Opcionalmente crear `integration_test/robots/profile_robot.dart` (Page Object Model) para abstraer `tester.tap` y `tester.enterText`.
3. Escribir tests de límites para la biometría calculando el TMB.
4. Leer `SharedPreferences` para probar la persistencia tras interactuar con la UI.
5. Inyectar un `MockClient` o espiar el servicio de IA para asertar que el prompt final incluye las cadenas de texto del TMB, género, altura, peso y edad.

## 5. Método de Verificación
- Ejecutar el comando del proyecto: `flutter test integration_test/app_test.dart`.
- Las pruebas deben compilar y, una vez que la implementación real esté lista, todos los tests deben pasar mostrando cobertura de los 4 escenarios de `TEST_INFRA.md`.
- Inspeccionar visualmente `integration_test/app_test.dart` para confirmar que se incluyen aserciones de `SharedPreferences` y mock/verificación del payload de IA.
