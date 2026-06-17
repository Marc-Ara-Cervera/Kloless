# Handoff Report: M2_Screens Redesign

## Observation
- `lib/theme/summer_theme.dart` provides vibrant colors (`yellowSunshine`, `orangeSunset`, `pinkWatermelon`, `blueOcean`, `greenPalm`), `SummerTheme.theme`, a `WaveClipper`, and a `SunPainter`.
- The screens in `lib/screens/` heavily use `AppTheme` colors (e.g., `AppTheme.background`, `AppTheme.primary`).
- `scan_screen.dart` handles camera initialization and capturing (`_initCamera()`, `_takePictureAndScan()`) via `CameraController`, and data extraction via `AIScannerService`.
- `scan_review_screen.dart` and `scan_ingredients_review_screen.dart` use `CircularProgressIndicator` inside a `showDialog` while calling `LLMAiService`.
- `discover_screen.dart` and `profile_screen.dart` use `CircularProgressIndicator` when `provider.isLoading` is true.
- `scan_result_approved_screen.dart` and `scan_result_warning_screen.dart` use static Icons inside circular badges for their results.

## Logic Chain
1. To fulfill the redesign requirement without breaking logic, we must leave all `CameraController`, `_isScanning`, `provider`, and `AIScannerService` logic intact.
2. We can introduce the "vibrant summer vector styles" by wrapping the top portion of screens (like `ScanReviewScreen`, `DiscoverScreen`, `ProfileScreen`) with a `ClipPath(clipper: WaveClipper())` and painting it with colors like `SummerTheme.yellowSunshine`.
3. The `CustomPaint(painter: SunPainter())` can be placed in a `Stack` behind the main content or as a decoration element in screens with empty space (like `ProfileScreen` or `DiscoverScreen`).
4. `Lottie.asset('assets/animation.json')` should replace the `CircularProgressIndicator` in loading dialogues (`scan_review_screen.dart`, `scan_ingredients_review_screen.dart`) and loading states (`discover_screen.dart`, `profile_screen.dart`, `scan_screen.dart`, `scan_ingredients_screen.dart`). It can also be added as an ambient element in result screens (`scan_result_approved_screen.dart`, `scan_result_warning_screen.dart`).

## Caveats
- `SummerTheme` lacks some semantic colors present in `AppTheme` (e.g., `surfaceContainerHigh`, `errorContainer`). Implementers will need to either map these to standard `Colors` or `Theme.of(context).colorScheme` or define them.
- I assumed `Lottie` is available and added to `pubspec.yaml`, and that the `assets/animation.json` file is correctly registered. The implementer should ensure the package is imported.

## Conclusion
The M2_Screens redesign should proceed by updating the UI layer of the 9 files in `lib/screens/`. The strategy is:
1. Substitute `AppTheme` references with `SummerTheme` colors or standard material colors.
2. Inject `Lottie.asset('assets/animation.json')` in all loading states (dialogs and screen bodies) and optionally as background ambience in result screens.
3. Use `Stack` and `ClipPath(clipper: WaveClipper())` to create wavy vibrant headers.
4. Add `CustomPaint(painter: SunPainter(), size: const Size(100, 100))` as a decorative background element.
5. Strict rule: Do not modify `initState`, `dispose`, `_takePictureAndScan`, `_analyze`, or any provider calls.

## Verification Method
1. Run `flutter analyze` and `flutter test` to ensure no logic was broken.
2. Manually test the app or run UI tests to verify the camera still initializes and scans properly.
3. Inspect the code of `lib/screens/*` to confirm that `AppTheme` is removed/replaced and `Lottie.asset`, `WaveClipper`, and `SunPainter` are used.
