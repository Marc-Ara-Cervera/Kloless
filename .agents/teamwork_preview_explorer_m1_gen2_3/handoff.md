# Reporte de Investigación: Iteración 2 (M1)

## 1. Observación

Se han detectado dos problemas principales en la base de código que impiden el correcto funcionamiento y compilación del proyecto:

1. **Error de compilación en `lib/screens/discover_screen.dart` (líneas 15-25):** 
   El `switch (provider.currentGoal)` no cubre todos los valores posibles del enum `GoalType`. Actualmente solo evalúa `loseFat`, `gainMuscle` y `maintainBalance`.
2. **Interpolación de strings rota:**
   - En `lib/services/llm_ai_service.dart` (líneas 67-78), las variables dentro del string multilinea están escapadas con una barra invertida, por ejemplo: `\${profile.age}`.
   - En `lib/screens/profile_screen.dart` (líneas 115, 130, 140, 175), los textos muestran la misma barra invertida: `Text('Edad: \${provider.age} años', ...)`.

## 2. Cadena de Lógica

1. **Sobre el error del `switch`:**
   Al revisar `lib/providers/user_profile_provider.dart`, podemos ver que el enum `GoalType` incluye nuevos valores: `volume`, `definition`, `sportsPerformance`, y `generalHealth`. Dart requiere que los sentencias `switch` sobre enums sean exhaustivas. Como faltan estos nuevos casos en `discover_screen.dart`, el compilador lanza un error. 
   *Analogía:* Es como tener un semáforo con cuatro colores, pero que el manual de conducción solo te explique qué hacer con el verde, amarillo y rojo. El conductor (el compilador) se bloquea porque no sabe qué hacer con el cuarto color.

2. **Sobre la interpolación de strings:**
   En Dart, para inyectar el valor de una variable en un texto, se usa el símbolo de dólar `$`, como en `${variable}`. Si ponemos una barra invertida antes `\${variable}`, le estamos diciendo a Dart que trate al dólar como texto normal, ignorando la variable. Esto causa que el usuario vea el código literal `\${profile.age}` en pantalla en lugar de ver su edad real (ej. "30").

## 3. Advertencias / Caveats

- No se han investigado otros archivos fuera de los solicitados para ver si hay más `switch` incompletos para `GoalType`.
- En `discover_screen.dart` (línea 72), hay un texto descriptivo que también asume solo 3 objetivos: `'Basado en tu objetivo actual de ${provider.currentGoal == GoalType.loseFat ? 'bajar grasa' : provider.currentGoal == GoalType.gainMuscle ? 'ganar músculo' : 'mantener equilibrio'}.'`. Aunque no da error de compilación, debería refactorizarse usando un `switch` o una función de ayuda para manejar todos los objetivos.

## 4. Conclusión y Estrategia de Solución

1. **Arreglar el `switch` en `lib/screens/discover_screen.dart`:**
   Agrupar los nuevos casos con los existentes para que el `switch` sea exhaustivo.
   *Sustituir líneas 15-25 por:*
   ```dart
    switch (provider.currentGoal) {
      case GoalType.loseFat:
      case GoalType.definition:
        headerText = 'Opciones Ligeras para ti';
        break;
      case GoalType.gainMuscle:
      case GoalType.volume:
        headerText = 'Proteína para tus músculos';
        break;
      case GoalType.maintainBalance:
      case GoalType.sportsPerformance:
      case GoalType.generalHealth:
        headerText = 'Equilibrio Perfecto';
        break;
    }
   ```

2. **Arreglar la interpolación en `lib/services/llm_ai_service.dart`:**
   Quitar todas las barras invertidas `\` antes de los `$`.
   Por ejemplo, cambiar `\${profile.age}` por `${profile.age}`, `\${data.productName}` por `${data.productName}`, etc. (Líneas 67 a 78).

3. **Arreglar la interpolación en `lib/screens/profile_screen.dart`:**
   Igual que el caso anterior, quitar las barras invertidas en las líneas 115, 130, 140 y 175.
   - Línea 115: `Text('Edad: ${provider.age} años', ...)`
   - Línea 130: `Text('Peso: ${provider.weight.toStringAsFixed(1)} kg', ...)`
   - Línea 140: `Text('Altura: ${provider.height.toStringAsFixed(0)} cm', ...)`
   - Línea 175: `'Metabolismo Basal (BMR):\n${provider.bmr.toStringAsFixed(0)} kcal/día'`

## 5. Método de Verificación

- Ejecutar `flutter analyze` para verificar que ya no haya errores de compilación por el enum no exhaustivo en `discover_screen.dart`.
- Abrir la pantalla de "Tu Zona" (ProfileScreen) en el emulador y comprobar visualmente que muestra "Edad: 30 años" en lugar de "Edad: \${provider.age} años".
- Revisar que el servicio AI (`llm_ai_service.dart`) compone correctamente el prompt con los valores reales probándolo con un alimento.
