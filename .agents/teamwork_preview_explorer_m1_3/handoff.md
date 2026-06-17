# Reporte de Análisis: M1 - State & AI Integrations

## 1. Observación
- He revisado el archivo `lib/providers/user_profile_provider.dart` (líneas 1-136). El enum `GoalType` solo contiene `gainMuscle`, `loseFat`, y `maintainBalance`. La clase `UserProfileProvider` guarda y recupera datos vía `SharedPreferences`, pero actualmente no incluye variables biométricas (edad, peso, altura, género) ni el cálculo de la Tasa Metabólica Basal (BMR).
- En `lib/screens/profile_screen.dart` (líneas 1-263), la interfaz de usuario está construida como una sola lista vertical plana dentro de un `SingleChildScrollView`. No hay secciones claramente delimitadas mediante tarjetas (Cards) ni espacios específicos para datos biométricos.
- En `lib/services/llm_ai_service.dart` (líneas 58-73), el `userPrompt` que se envía a la IA se construye utilizando únicamente `goalString`, `alergiasString` y `supermercadoString`, sin ninguna mención al estado físico del usuario o sus necesidades calóricas base.

## 2. Cadena de Lógica
1. **Ampliación de Estado y BMR:** Para personalizar la dieta como un traje hecho a medida (en lugar de una talla única genérica), la app necesita conocer el cuerpo del usuario. Al agregar `age` (int), `weight` (double), `height` (double) y `gender` (String/enum) a `UserProfileProvider`, podremos calcular el BMR. La fórmula de Mifflin-St Jeor varía ligeramente entre hombres y mujeres. El método `updateBiometrics(...)` actuará como un contador inteligente: cada vez que reciba un cambio de la pantalla, recalculará el BMR, lo guardará en la "memoria a largo plazo" (`SharedPreferences`) y notificará a la aplicación (`notifyListeners`).
2. **Refactorización de UI:** La pantalla de perfil actual es como una habitación donde todos los muebles están apelotonados. Para modernizarla, el implementador deberá crear "islas" o "secciones" visuales separadas (ej. "Mis Datos Biométricos", "Mi Meta Principal", "Mis Preferencias de Compra"). Además, introducir la altura o el peso con el teclado es anticuado; se recomienda integrar un paquete como `wheel_chooser` (que funciona como los selectores giratorios de los candados numéricos) o usar `Slider` nativo de Flutter, haciendo que configurar el perfil sea tan divertido como jugar con un termostato inteligente.
3. **Expansión de Metas:** Es necesario añadir valores como `sportsPerformance` (Rendimiento Deportivo) y `generalHealth` (Salud General) al enum `GoalType`. Como consecuencia, el switch de `recommendedFoods` en el provider deberá manejar estos nuevos casos.
4. **Contexto de IA:** Para que el "cerebro" (la IA de DeepSeek) sepa cuánta gasolina necesita el motor del usuario en reposo, debemos inyectar la información directamente en su cerebro. Modificaremos la cadena de texto `userPrompt` en `llm_ai_service.dart` para incluir una línea como: `"DATOS BIOMÉTRICOS: Edad: X, Peso: Y, Altura: Z, Género: W. BMR (Metabolismo Basal): K kcal/día"`.

## 3. Advertencias y Consideraciones (Caveats)
- **Fórmula Mifflin-St Jeor:** He asumido que solo calcularemos el Metabolismo Basal en reposo (BMR). Para obtener el Gasto Energético Total Diario (TDEE), se requeriría añadir un factor de actividad física (sedentario, activo, etc.). Sin embargo, dado que los requisitos solo piden explícitamente BMR, la lógica propuesta se limita a eso.
- **Elección de Paquetes UI:** Sugiero herramientas visuales giratorias o sliders. El agente implementador tendrá la libertad de usar librerías nativas o de terceros (permitido en "Integrity mode: development"). Si usa librerías externas (como `cupertino_icons` para selectores tipo iOS o `syncfusion_flutter_sliders`), deberá asegurar la correcta ejecución de `flutter pub get`.

## 4. Conclusión
La estrategia de implementación debe enfocarse en tres pilares:
1. **Modificar `UserProfileProvider`**: Inyectar las cuatro variables biométricas, implementar la matemática de Mifflin-St Jeor para el BMR en un getter o al actualizar, añadir persistencia en `SharedPreferences` y ampliar `GoalType`.
2. **Refactorizar `profile_screen.dart`**: Trocear la vista plana actual en al menos tres contenedores visuales distintos. Implementar UI táctil interactiva (sliders o giratorios) para ingresar el peso, altura y edad, en vez de campos de texto genéricos. Mostrar el BMR en tiempo real.
3. **Actualizar `llm_ai_service.dart`**: Interceptar el bloque del `userPrompt` e incluir la telemetría biológica del usuario (peso, altura, edad, género y BMR).

## 5. Método de Verificación
- **Prueba de Persistencia:** Cambiar un dato (ej. peso) en la app, cerrar la aplicación completamente y volver a abrirla. El peso modificado y el BMR resultante deben permanecer idénticos.
- **Validación de Fórmula:** Configurar un usuario masculino de 30 años, 80 kg y 180 cm. El BMR debe reflejar exactamente `(10 * 80) + (6.25 * 180) - (5 * 30) + 5 = 1780 kcal`. Comprobar este valor en pantalla.
- **Inspección de IA:** Poner un punto de interrupción (breakpoint) o un `print(userPrompt)` en la línea 74 de `llm_ai_service.dart` para confirmar visualmente en la consola que los datos biométricos se están enviando al modelo de DeepSeek.
- **Prueba de Compilación:** Ejecutar `flutter analyze` y `flutter test` (o `flutter build apk`) para comprobar la integridad y ausencia de errores tras agregar nuevas dependencias UI.
