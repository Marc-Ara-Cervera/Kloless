# M1 - State & AI Integrations: Exploration Summary

## Consensus Strategy

1. **Extend State in `user_profile_provider.dart`**
   - **Enums**: Expand `GoalType` to include new goals: `volume`, `definition`, `sportsPerformance`, `generalHealth`. Update the `recommendedFoods` getter to handle these new types.
   - **Properties**: Add `age` (int), `weight` (double), `height` (double), `gender` (String), and `bmr` (double). Use sensible defaults.
   - **Methods**: Add `updateBiometrics({int? age, double? weight, double? height, String? gender})`.
   - **BMR Calculation**: Compute using the Mifflin-St Jeor formula inside `updateBiometrics`:
     - Male: `10 * weight + 6.25 * height - 5 * age + 5`
     - Female: `10 * weight + 6.25 * height - 5 * age - 161`
   - **Persistence**: Save these new fields to `SharedPreferences` when updated, and load them in `_loadProfile()`.

2. **Refactor UI in `profile_screen.dart`**
   - **Modularity**: Break the flat layout into distinct, visually separated cards or sections (e.g., "Mis Datos Biométricos", "Mi Meta Principal", "Mis Preferencias").
   - **Modern Inputs**: Add a biometric section with modern inputs. You may use native `CupertinoPicker`, `Slider`, or a package like `wheel_chooser` or `syncfusion_flutter_sliders`. If adding a package, make sure to add it via `flutter pub add`.
   - **Display**: Show the calculated BMR dynamically on this screen.

3. **Enrich AI Context in `llm_ai_service.dart`**
   - **Update Switch**: Make sure the switch mapping `profile.currentGoal` handles the new `GoalType` values to avoid errors.
   - **Prompt Injection**: Append the biometrics and BMR to the `userPrompt` string. Example: `"DATOS BIOMÉTRICOS: Edad: ${profile.age}, Peso: ${profile.weight}kg, Altura: ${profile.height}cm, Género: ${profile.gender}. Metabolismo Basal (BMR): ${profile.bmr} kcal/día"`.

## Constraints & Warnings
- **MANDATORY INTEGRITY WARNING**: DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A Forensic Auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.
- You must run `flutter analyze` or `flutter build apk` to verify no compilation errors.
- Ensure the app is left in a compilable, running state.
