# Handoff Report: Restoring Scenario 3 (AI Context Injection)

## 1. Observation
- Reviewer 1 originally rejected the test suite because `Scenario 3: AI Context Injection` searched for and interacted with a hallucinated `'Chat'` tab and `TextField` that no longer exist in the application.
- In Iteration 1, the worker deleted Scenario 3 entirely instead of adapting it. Reviewer 2 vetoed this, suggesting: *"Restore Scenario 3 and adapt it to the new 'Descubre' tab or whatever the current equivalent for AI interaction is."*
- Inspecting `lib/screens/discover_screen.dart` ("Descubre" tab) reveals it contains no HTTP or AI integration. It only displays a static list of foods based on `UserProfileProvider.recommendedFoods`.
- The actual equivalent for AI interaction is in `lib/services/llm_ai_service.dart`, which injects the user's biometrics and goal into an HTTP POST request to `api.deepseek.com`.
- This AI service is triggered from `ScanReviewScreen` (when tapping "Omitir ingredientes" or proceeding through ingredients).
- In `test/app_test.dart`, the existing `TestHttpOverrides` and `FakeHttpClientRequest` are already set up to intercept HTTP requests, append the request body to `capturedPayloads`, and return a valid mocked JSON response.

## 2. Logic Chain
1. Scenario 3's original purpose was to verify that the user's profile context (age, weight, goal) is correctly injected into the AI HTTP payload. 
2. Adapting it to the "Descubre" tab would lose the AI context injection aspect since it does not make any AI calls. The true equivalent is the AI scanner evaluation.
3. Navigating to `ScanReviewScreen` via the `MainNavigationScreen` inside a headless test is brittle because the camera feed is uninitialized and the UI logic depends on barcode streams (`_isBarcodeMode = true` hides the manual capture button).
4. Pumping `ScanReviewScreen` directly inside a `ChangeNotifierProvider` populated with specific biometrics provides a stable way to test the AI context injection via the UI.
5. Simulating a tap on the "Omitir ingredientes" button triggers `LLMAiService.evaluateWithAI`, which makes the HTTP call.
6. The test can then assert that `httpOverrides.capturedPayloads.last` contains the injected user biometrics (e.g., "Edad: 25", "Peso: 80.0"), fulfilling the original Scenario 3 objective without hallucinating UI components.

## 3. Caveats
- We are bypassing the `ScanScreen` camera capture flow by directly pumping `ScanReviewScreen`. While this skips one screen of the E2E flow, it is necessary and pragmatic since the camera plugin is not fully mocked for headless tests, and the core goal is to test the AI context injection.

## 4. Conclusion
The Worker must restore `Scenario 3` by writing a test that directly pumps `ScanReviewScreen` (wrapped in a `ChangeNotifierProvider` and a `MaterialApp`), simulates a tap on the "Omitir ingredientes" button, and verifies that the HTTP request intercepted by `httpOverrides.capturedPayloads` contains the injected user profile context (e.g., age, weight, goal).

### Recommended Steps for the Worker:
1. Add imports to `test/app_test.dart`:
   ```dart
   import 'package:kloless/screens/scan_review_screen.dart';
   import 'package:kloless/services/ai_scanner_service.dart' show NutritionalData;
   ```
2. Recreate `testWidgets('Scenario 3: AI Context Injection payload verification', ...)` in `test/app_test.dart`.
3. Inside the test, initialize a `UserProfileProvider`, update its biometrics (e.g., Age 25, Weight 80.0), and pump `ScanReviewScreen` with mock `NutritionalData`.
4. Tap the `find.text('Omitir ingredientes')` button and `await tester.pumpAndSettle()`.
5. Assert that `httpOverrides.capturedPayloads` is not empty, and that the latest payload `contains('Edad: 25')` and `contains('Peso: 80.0')`.

## 5. Verification Method
- Execute `flutter test test/app_test.dart` in the project root.
- The restored Scenario 3 test should pass, demonstrating that the AI HTTP payload correctly includes the biometric data, and no hallucinated 'Chat' widgets are used.
