# Handoff: M2_Screens Investigation

## 1. Observation
- The `lib/screens/` directory contains 9 screens related to scanning, reviewing, results, profile, and discovery.
- `lib/theme/summer_theme.dart` provides vibrant colors (`yellowSunshine`, `orangeSunset`, `pinkWatermelon`, `blueOcean`, `greenPalm`), `SummerTheme.theme`, `WaveClipper`, and `SunPainter`.
- The current screens heavily use `AppTheme` colors (e.g., `AppTheme.primary`, `AppTheme.background`, `AppTheme.surface`).
- Many screens have loading states using `CircularProgressIndicator` (e.g., `discover_screen.dart:40`, `profile_screen.dart:26`, `scan_review_screen.dart:200`, `scan_screen.dart:201`, `scan_ingredients_review_screen.dart:45`, `scan_ingredients_screen.dart:178`).
- Core logic such as `CameraController`, `AIScannerService`, `LLMAiService`, and `Provider` (for `UserProfileProvider`) are deeply integrated into the stateful widgets and must be preserved.

## 2. Logic Chain
- To fulfill the scope of "M2_Screens redesign applying new theme", we need to replace all usages of `AppTheme` with `SummerTheme` colors and styles.
- Since we must retain existing core logic, all `initState`, `dispose`, state variables, and functions like `_takePictureAndScan`, `_analyze`, and Provider watch/read calls will not be touched. The updates will only modify the `build` method.
- The `Lottie.asset('assets/animation.json')` requirement fits perfectly as a drop-in replacement for the current `CircularProgressIndicator` in loading dialogs and empty/loading states across the screens.
- `WaveClipper` and `SunPainter` from `SummerTheme` can be used to add dynamic, vibrant backgrounds using `ClipPath` and `CustomPaint` widgets within the main `Stack` or `Scaffold` body of screens like results, reviews, profile, and discover.

## 3. Caveats
- `Lottie` must be added to `pubspec.yaml` if it isn't already there (could not verify via read-only). The implementer should verify `lottie: ^3.0.0` or similar exists.
- Adjusting the `CameraPreview` stack needs care so that `CustomPaint` or `ClipPath` layers do not obstruct the actual camera view or the interactable shutter button.
- I assumed `assets/animation.json` is a single animation used across all loading/empty states.

## 4. Conclusion
The redesign can be executed smoothly by targeting the `build` method of the 9 screens in `lib/screens/`. 
**Implementation Plan:**
1. **Theme Replacement:** Replace `AppTheme` colors with `SummerTheme` constants across all files.
2. **Loading States:** Swap `CircularProgressIndicator` with `Lottie.asset('assets/animation.json', width: 100, height: 100)` in `discover_screen`, `profile_screen`, `scan_screen`, `scan_ingredients_screen`, `scan_review_screen`, and `scan_ingredients_review_screen`.
3. **Vibrant Backgrounds:** 
   - Add `CustomPaint(painter: SunPainter())` to the background `Stack` of `scan_result_approved_screen`, `scan_result_warning_screen`, and `profile_screen`.
   - Wrap headers or upper containers in `ClipPath(clipper: WaveClipper())` with a `SummerTheme` color fill for `scan_review_screen`, `scan_ingredients_review_screen`, `healthy_alternatives_screen`, and `discover_screen`.
4. **Logic Preservation:** Leave all `CameraController` initialization, picture-taking, `AIScannerService` extraction, `LLMAiService` evaluation, and `UserProfileProvider` methods entirely intact.

## 5. Verification Method
- **Static Analysis:** Run `flutter analyze` to ensure no unresolved references to `AppTheme` or `Lottie`.
- **UI Testing:** Run the app (e.g., `flutter run`) and navigate through: Profile -> Discover -> Scan -> Review -> Ingredients -> Results. Verify that:
  - The camera opens and scans successfully.
  - The Lottie animation appears during AI analysis loading.
  - The wavy headers and sun painters are visible.
  - State management (saving goals) still functions correctly.
- **Tests:** Run `flutter test` to ensure existing widget/unit tests pass without errors.
