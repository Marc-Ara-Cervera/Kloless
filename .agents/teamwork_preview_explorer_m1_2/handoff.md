# Handoff Report - M1: State & AI Integrations

## Observation
1. **`lib/providers/user_profile_provider.dart`**:
   - `GoalType` enum currently has only 3 values: `gainMuscle`, `loseFat`, `maintainBalance`.
   - `UserProfileProvider` stores `_currentGoal`, `_preferredSupermarket`, `_allergies`, `_isLoading`.
   - It loads and saves to `SharedPreferences` but lacks fields for `age`, `weight`, `height`, `gender`, and `bmr`.
   - The `updateBiometrics` method is missing.
2. **`lib/screens/profile_screen.dart`**:
   - Shows a title "Tu Zona", a list of goals, supermarket dropdown, and allergies chips.
   - All are presented in a flat vertical structure (inside a `Column` wrapped in `SingleChildScrollView`).
   - No biometrics input fields exist.
3. **`lib/services/llm_ai_service.dart`**:
   - Prompt generation builds `userPrompt` with `OBJETIVO DEL USUARIO`, `ALERGIAS`, `SUPERMERCADO` and product info.
   - It lacks biometric data and BMR.

## Logic Chain
1. **GoalType Expansion**: We need to update `GoalType` in `user_profile_provider.dart` to include options like `volume`, `definition`, `sportsPerformance`, `generalHealth`. The UI and `recommendedFoods` getter will also need to reflect these new goals.
2. **Biometrics State**: We must add properties (`age`, `weight`, `height`, `gender`, `bmr`) to `UserProfileProvider`. A new method `updateBiometrics({int? age, double? weight, double? height, String? gender})` is needed. This method will calculate the BMR with the Mifflin-St Jeor formula and use `SharedPreferences` to persist the fields.
   - *Mifflin-St Jeor Formula*:
     - Hombres: `10 * weight + 6.25 * height - 5 * age + 5`
     - Mujeres: `10 * weight + 6.25 * height - 5 * age - 161`
3. **AI Context Enrichment**: In `llm_ai_service.dart`, `userPrompt` must be appended with the user's "EDAD", "PESO", "ALTURA", "GÉNERO", and "TMB/BMR".
4. **UI Refactor**: `profile_screen.dart` needs a modular design. We should split it into cards (`Card` or custom `Container` with shadow) such as "Mis Datos Biométricos", "Mi Meta Principal", etc. We recommend packages like `wheel_chooser`, `syncfusion_flutter_sliders`, or `sleek_circular_slider` for the biometrics inputs to make it modern and polished.

## Caveats
- No new UI packages have been added to `pubspec.yaml` yet, so the Implementer will need to run `flutter pub add <package>` before using them.
- The `recommendedFoods` switch in `user_profile_provider.dart` and the `goalString` switch in `llm_ai_service.dart` must handle the new `GoalType` values to avoid compilation errors.
- The default value for biometrics before they are entered needs to be handled gracefully (e.g., using nullable types or sensible defaults like 0/null) so the BMR is not calculated incorrectly at startup.

## Conclusion
The application requires the extension of the `UserProfileProvider` to calculate and store biometrics and BMR using `SharedPreferences`. The AI prompt in `LLMAiService` needs these new fields injected to improve contextual recommendations. Finally, `ProfileScreen` needs a layout refactor to use explicit visual sections/cards and include modern input widgets for the new biometric data.

## Verification Method
1. Inspect `lib/providers/user_profile_provider.dart` to check that `updateBiometrics` calculates the BMR correctly based on Mifflin-St Jeor.
2. Inspect `lib/services/llm_ai_service.dart` to ensure `userPrompt` contains the biometric fields and `profile.bmr`.
3. Run `flutter analyze` and `flutter build apk` to verify the app compiles correctly after adding the new packages and modifying the UI.
4. Manually run the app, modify the biometrics, restart the app, and verify that the data persists via `SharedPreferences`.
