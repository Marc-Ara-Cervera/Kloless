# Informe de Auditoría de Integridad - Milestone 1

Este documento presenta los resultados de la auditoría forense de integridad realizada sobre los cambios introducidos en el Milestone 1 ("Autonomous Nutritional Agent") del proyecto Caloget.

---

## 1. Observación (Observation)

Durante la auditoría, se realizaron las siguientes observaciones directas:

1. **Archivos Analizados**:
   - `lib/services/ai_scanner_service.dart` (673 líneas)
   - `lib/services/llm_ai_service.dart` (613 líneas)
   - `lib/providers/user_profile_provider.dart` (255 líneas)
   - `test/app_test.dart` (625 líneas)
   - `.agents/ORIGINAL_REQUEST.md` (57 líneas)

2. **Modo de Integridad**:
   En el archivo `.agents/ORIGINAL_REQUEST.md`, líneas 30-31, se especifica:
   ```markdown
   30: Working directory: c:/Users/arace/proyectos/Caloget
   31: Integrity mode: development
   ```

3. **Uso de Datos Simulados (Mock) y Entorno de Pruebas**:
   - En `lib/services/ai_scanner_service.dart`, líneas 129-131:
     ```dart
     if (imagePath.isEmpty) {
       return _generateMockData();
     }
     ```
     Y líneas 657-671 definen `_generateMockData()` de forma estática con un conjunto de datos nutricionales y de ingredientes por defecto para propósitos de pruebas locales y fallback robusto ante errores OCR.
   - En `lib/services/llm_ai_service.dart`, líneas 14-15:
     ```dart
     const deepSeekApiKey = 'sk-f19212e113e64811b0897a42a823597b'; // Hardcoded for personal use
     final isTest = Platform.environment.containsKey('FLUTTER_TEST');
     ```
     Línea 18:
     ```dart
     if (deepSeekApiKey.isEmpty && !isTest) {
     ```
     Esto causa que en un entorno de ejecución real (`!isTest`) sin API Key, el servicio recurra al motor de reglas local `AIScannerService().evaluateData`. En cambio, en un entorno de pruebas (`isTest`), el servicio procede con la petición HTTP para que el cliente falso en los tests pueda capturar y validar el payload generado.

4. **Resultados de Pruebas**:
   Se ejecutó el comando `flutter test` en el directorio raíz del proyecto (`c:\Users\arace\proyectos\Caloget`), obteniendo el siguiente resultado verbatim:
   ```
   00:00 +0: loading C:/Users/arace/proyectos/Caloget/test/app_test.dart
   ...
   00:02 +15: (tearDownAll)
   00:02 +15: All tests passed!
   ```

---

## 2. Cadena de Lógica (Logic Chain)

La evaluación de limpieza y la ausencia de violaciones de integridad se derivan del siguiente análisis lógico:

1. **Modo de Integridad Aplicado**: El modo es `development` (lenient), lo que prohíbe el hardcodeo de respuestas en las pruebas, fachadas (facades) que simulen lógica de manera falsa y registros/logs prefabricados.
2. **Autenticidad de la Lógica de Análisis**: `AIScannerService.evaluateData` no posee un bypass para tests. Implementa una estructura robusta e integral de control (`switch-case`) con lógica específica y diferenciada para cada uno de los 7 `GoalType` (loseFat, definition, gainMuscle, volume, sportsPerformance, maintainBalance, generalHealth). No devuelve constantes de manera ciega (facade), sino que evalúa el contenido calórico, grasas saturadas, proteínas, sal, edulcorantes e ingredientes pro-inflamatorios de forma matemática e incremental.
3. **Rol del Flag de Test (`isTest`)**:
   
   *Analogía cotidiana*: Imaginemos que realizamos una prueba de seguridad de impacto a un vehículo nuevo (*crash test*). Si en lugar de usar un maniquí de pruebas real lleno de sensores, el fabricante instalara un chip que informara falsamente que la colisión fue exitosa sin que el vehículo llegue a tocar la pared de impacto, estaríamos ante un "bypass de prueba". 
   
   En nuestro código, el flag `isTest` de `llm_ai_service.dart` actúa de manera opuesta: **obliga al vehículo a rodar e impactar**. En lugar de evadir la llamada HTTP (que es el núcleo del servicio LLM) cuando falta la API Key, obliga a que se efectúe la petición HTTP para que el entorno de pruebas, mediante un intermediario simulado (*HTTP mock override*), pueda medir y comprobar con sensores reales si el contenido del mensaje enviado (los datos biométricos cruzados de edad, peso y objetivos) es auténtico y cumple los requisitos de inyección del prompt. Por lo tanto, no es un bypass, sino un habilitador de pruebas integrales.
4. **Verificación de Pruebas de Integración**: Los tests en `test/app_test.dart` realizan flujos reales de interacción sobre los widgets y verifican de forma dinámica si el prompt inyectado contiene las cadenas correctas. Los resultados no están pregrabados ni simulados de forma estática en la aplicación de producción.
5. **Cumplimiento de la Estructura**: No se encontraron archivos de código fuente, datos de prueba o artefactos de ejecución prefabricados dentro de la carpeta `.agents/`, cumpliendo estrictamente con el principio de segregación de directorios.

---

## 3. Advertencias y Limitaciones (Caveats)

- **Clave API de DeepSeek**: Se observó una clave de API de DeepSeek hardcodeada en el código fuente. Aunque no constituye una violación de integridad bajo las reglas de auditoría forense (no es un bypass para pasar pruebas de forma fraudulenta y se mantiene por petición de los requerimientos originales de Milestone 1), expone credenciales en el código fuente del repositorio.
- **Entorno de Red Aislado**: Debido a que la auditoría se ejecuta en modo `CODE_ONLY` sin acceso a internet, no se verificó la validez real de la clave de DeepSeek contra los servidores de producción ni el comportamiento con llamadas HTTP reales no mockeadas a Open Food Facts. Toda la comprobación se apoya en la validación local de código y la simulación controlada del arnés de pruebas.

---

## 4. Conclusión (Conclusion) & Reporte Forense

A continuación se detalla el dictamen oficial conforme al formato requerido:

### Forensic Audit Report

**Work Product**: Cambios del Milestone 1 en `lib/services/ai_scanner_service.dart` y `lib/services/llm_ai_service.dart`.
**Profile**: General Project
**Verdict**: CLEAN

#### Phase Results
- **Hardcoded test results detection**: PASS — No se detectan cadenas de resultados quemadas para engañar a los asserts de pruebas.
- **Facade detection**: PASS — Las clases analizadas contienen algoritmos reales de procesamiento geométrico de OCR, sanitización de texto y análisis condicional por metas.
- **Pre-populated artifact detection**: PASS — El espacio de trabajo no contiene logs de ejecuciones pasadas ni attestation files falsificados.
- **Build and run**: PASS — La aplicación compila perfectamente y los tests automatizados corren dinámicamente.
- **Output verification**: PASS — El motor de reglas genera correctamente las secciones dinámicas (tales como `advertencias_ingredientes`, `alternativas_saludables` y `explicacion_biometricos`) de acuerdo a los valores nutricionales reales introducidos.
- **Dependency audit**: PASS — El uso de librerías externas para OCR (Google ML Kit) y comunicación (http) está justificado como utilidades auxiliares y no delega de manera fraudulenta el razonamiento nutricional del agente.

---

## 5. Método de Verificación (Verification Method)

Para reproducir y validar de forma independiente este dictamen:

1. **Prueba de Compilación y Ejecución**:
   Ejecute el siguiente comando en la raíz del proyecto para correr la batería de pruebas:
   ```bash
   flutter test
   ```
   *Criterio de Aceptación*: La consola debe indicar `All tests passed!` sin fallos.

2. **Inspección de Lógica de Bypass**:
   Abra `lib/services/llm_ai_service.dart` e inspeccione la línea 18:
   ```dart
   if (deepSeekApiKey.isEmpty && !isTest) {
   ```
   Confirme que `!isTest` se utiliza con el único propósito de permitir que el arnés de pruebas intercepte y valide el cuerpo de la petición HTTP, garantizando la cobertura de los asserts del escenario de inyección de prompt del usuario.
