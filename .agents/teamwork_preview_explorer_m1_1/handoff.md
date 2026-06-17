# Handoff Report: M1 - State & AI Integrations (Explorer)

## 1. Observation
- **`lib/providers/user_profile_provider.dart`**: Currently tracks `_currentGoal`, `_preferredSupermarket`, and `_allergies`. It uses `SharedPreferences` for persistence. The `GoalType` enum has `gainMuscle`, `loseFat`, `maintainBalance`. It lacks `age`, `weight`, `height`, `gender`, and `bmr`.
- **`lib/screens/profile_screen.dart`**: Currently displays sections for Objectives, Supermarket, and Allergies. It lacks a section for biometrics. The UI uses standard components like `DropdownButton` and `FilterChip`.
- **`lib/services/llm_ai_service.dart`**: Constructs a `userPrompt` string that includes the user's goal, allergies, and supermarket, but lacks biometrics and BMR. The `goalString` switch statement only handles the 3 existing `GoalType` values.

## 2. Logic Chain & Strategy
1. **Expand `GoalType`**: Add `sportsPerformance` and map existing/new goals to the requested terms ("Volumen", "Definición", "Rendimiento Deportivo", "Salud General").
2. **Add Biometrics & BMR to Provider**: 
   - Add fields for `age` (int), `weight` (double), `height` (double), and `gender` (String/enum).
   - Implement a method `updateBiometrics(...)` to update these, persist them to `SharedPreferences`, and recalculate BMR using the Mifflin-St Jeor equation:
     - Male: `(10 * weight) + (6.25 * height) - (5 * age) + 5`
     - Female: `(10 * weight) + (6.25 * height) - (5 * age) - 161`
   - Update `_loadProfile()` to retrieve these values.
3. **Refactor Profile Screen**: 
   - Extract sections into distinct "cards" (e.g., "Mis Datos Biométricos", "Mi Meta Principal", "Mis Preferencias").
   - Use Flutter's `CupertinoPicker` (giratory selector) or `Slider` for inputting weight, height, and age to give it a modern look without needing external dependencies, or optionally propose adding the `numberpicker` package to `pubspec.yaml`.
4. **Enrich AI Prompt**: 
   - In `llm_ai_service.dart`, update the `switch(profile.currentGoal)` to handle new goals.
   - Inject biometrics into `userPrompt`, for example:
     ```text
     BIOMETRÍA Y REQUERIMIENTO CALÓRICO:
     - Género: \${profile.gender}, Edad: \${profile.age} años
     - Peso: \${profile.weight} kg, Altura: \${profile.height} cm
     - Tasa Metabólica Basal (BMR): \${profile.bmr} kcal
     ```

## 3. Caveats
- I did not check `pubspec.yaml` to see if there are already UI packages available. The Implementer should decide whether to use native `CupertinoPicker`/`Slider` or add a new package for the giratory selector.
- The `GoalType` enum is also used in `recommendedFoods` within the provider; updating the enum means we must also update the `recommendedFoods` switch cases to prevent errors.

## 4. Conclusion
The requested features can be implemented by adding state properties and logic to `user_profile_provider.dart`, updating the prompt interpolation in `llm_ai_service.dart`, and refactoring `profile_screen.dart` into modular sections with modern selectors.

## 5. Verification Method
- Ensure `flutter analyze` passes.
- Verify `SharedPreferences` keys (`user_age`, `user_weight`, etc.) are written and read correctly.
- Launch the app, update biometrics in the profile screen, and confirm BMR is calculated correctly.
- Verify that DeepSeek AI prompt logs or responses indicate the LLM is aware of the BMR and biometrics.
