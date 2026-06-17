# Reporte de Entrega (Handoff Report) — explorer_analysis

Este reporte resume la investigación técnica realizada sobre el código base de la aplicación Caloget (Kloless) y proporciona la información de transferencia necesaria.

## 1. Observaciones (Observation)

* **Cliente de Open Food Facts:**
  * Archivo: `lib/services/open_food_facts_service.dart`.
  * Cabecera obligatoria de la API: `'User-Agent': 'CalogetApp/1.0'` (Línea 26, 62, 110, 144).
  * Métodos declarados:
    * `buscarAlternativas(String categoria, String supermercado)` (Línea 10)
    * `buscarProductoPorEAN(String ean)` (Línea 58)
    * `buscarAlternativasConEAN(String categoria, String supermercado)` (Línea 95)
    * `obtenerTarjetaAlimento(String ean, GoalType goal)` (Línea 140)

* **Perfil de Usuario y BMR:**
  * Archivo: `lib/providers/user_profile_provider.dart`.
  * Definición de metas: Enum `GoalType` con 7 opciones (Líneas 4-12): `gainMuscle`, `loseFat`, `maintainBalance`, `volume`, `definition`, `sportsPerformance`, `generalHealth`.
  * Ecuación de cálculo del BMR (Mifflin-St Jeor) diferenciado por sexo (Líneas 123-129):
    ```dart
    void _calculateBmr() {
      if (_gender == 'Masculino' || _gender == 'Hombre') {
        _bmr = 10 * _weight + 6.25 * _height - 5 * _age + 5;
      } else {
        _bmr = 10 * _weight + 6.25 * _height - 5 * _age - 161;
      }
    }
    ```
  * Persistencia: Las variables se guardan en `SharedPreferences` con claves como `'user_goal'`, `'user_age'`, `'user_weight'`, `'user_height'`, `'user_gender'`, `'user_bmr'`, entre otras.

* **Configuración de DeepSeek:**
  * Archivo: `lib/services/llm_ai_service.dart`.
  * API Key estática declarada en el código (Línea 14 y 401):
    ```dart
    const deepSeekApiKey = 'sk-f19212e113e64811b0897a42a823597b';
    ```
  * Endpoint HTTP: `https://api.deepseek.com/chat/completions` (Línea 162).
  * Modelo: `"deepseek-chat"`.
  * Lógica de Tool Calling: Utiliza herramientas como `registrar_evaluacion_nutricional`, `buscar_alternativas_supermercado` y `crear_tarjeta_alimento` en una secuencia de múltiples turnos procesada en un bucle `while` (Líneas 249-363).

* **Flujo de Escaneo y Resultados:**
  * Archivos: `lib/screens/scan_screen.dart`, `lib/screens/scan_review_screen.dart`, `lib/screens/scan_ingredients_screen.dart`, `lib/screens/scan_ingredients_review_screen.dart`, `lib/screens/scan_result_approved_screen.dart`, `lib/screens/scan_result_warning_screen.dart`.
  * Integración con la cámara mediante el lector de códigos de barras (ML Kit) en stream continuo (Línea 70 de `scan_screen.dart`). Si hay un código registrado con ingredientes en OFF, se llama a la IA directamente. Si no tiene ingredientes o falla, pasa a la revisión manual y captura de fotografía de ingredientes mediante OCR.
  * Reconstrucción OCR de tablas nutricionales en base a la alineación de alturas en `_reconstructTextByBoundingBoxes` dentro de `lib/services/ai_scanner_service.dart` (Línea 455).
  * Visualización: Distintivos 3D estilo Duolingo (`APROBADO` en verde en `scan_result_approved_screen.dart`, y `ATENCIÓN` en naranja en `scan_result_warning_screen.dart`).

* **Entorno de Pruebas:**
  * Archivo: `test/app_test.dart`.
  * Documentación obsoleta: Los archivos `TEST_READY.md` (Línea 4) y `TEST_INFRA.md` (Línea 17) afirman que el comando es `flutter test integration_test/app_test.dart`, pero la ruta real y correcta es `test/app_test.dart` y el comando de ejecución es `flutter test test/app_test.dart`.
  * Comando ejecutado y resultado observado:
    ```powershell
    flutter test test/app_test.dart
    ...
    00:02 +12: All tests passed!
    ```

## 2. Cadena Lógica (Logic Chain)

1. **OFF API Integration:** La inspección directa de `open_food_facts_service.dart` revela que las llamadas HTTP devuelven datos en formato JSON de Open Food Facts, los cuales se procesan localmente sin intermediación de SDKs propietarios.
2. **User Profiles:** En `user_profile_provider.dart`, confirmamos que el BMR se actualiza dinámicamente y se persiste localmente en SharedPreferences cada vez que el usuario modifica sus datos biométricos.
3. **DeepSeek Key:** Al analizar `llm_ai_service.dart`, identificamos que la API key está grabada en formato duro en dos constantes. El uso de Tool Calling con el modelo `"deepseek-chat"` delega a la IA la decisión de cuándo buscar y procesar alternativas saludables del supermercado del usuario.
4. **Scan Flow:** Al revisar las pantallas en `lib/screens/`, se deduce que el flujo de control pasa de automático (código de barras EAN) a manual (toma de foto y OCR de tabla + ingredientes) basándose en si Open Food Facts tiene ingredientes guardados.
5. **Testing discrepancy:** Al intentar ejecutar el comando de pruebas indicado por la documentación (`flutter test integration_test/app_test.dart`), comprobamos que falla por no existir la ruta. Sin embargo, al ejecutar en `test/app_test.dart`, las pruebas corren correctamente y validan los 12 casos de uso del perfil y la IA.

## 3. Advertencias (Caveats)

* **Exposición de API Key:** La API key de DeepSeek está expuesta directamente en el código de producción. Si el código se sube a un repositorio público, la clave corre el riesgo de ser robada y cancelada.
* **Dependencia de Red:** Si no hay conexión a internet o los servidores de DeepSeek / Open Food Facts están caídos, la aplicación pasa a usar un analizador de reglas locales de respaldo en `ai_scanner_service.dart`.
* **Discrepancia de Pruebas:** Los desarrolladores deben ignorar las instrucciones de `TEST_READY.md` e `TEST_INFRA.md` en lo que respecta a la ubicación de las pruebas de integración en `integration_test/` y usar en su lugar la ruta de `test/`.

## 4. Conclusión (Conclusion)

La arquitectura de Caloget está lista para la integración con IA. Su flujo de escaneo cuenta con un fallback local robusto para fallos de OCR o de red. La suite de pruebas de 12 casos automatizados de Flutter valida de forma limpia la inyección de contexto de perfil de usuario en el prompt final del LLM. Sin embargo, la clave de DeepSeek debe ser extraída a variables de entorno o configuración remota en una fase posterior.

## 5. Método de Verificación (Verification Method)

Para verificar de manera independiente los hallazgos:
1. Inspeccionar las constantes de la clave API de DeepSeek en `lib/services/llm_ai_service.dart`.
2. Correr la suite de pruebas mediante el comando:
   ```powershell
   flutter test test/app_test.dart
   ```
3. Verificar que la salida devuelva `All tests passed!`.
