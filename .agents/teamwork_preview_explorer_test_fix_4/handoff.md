# Handoff Report: Restoring Scenario 3 (AI Context Injection)

## 1. Observation
- The reviewer rejected the previous iteration because "Scenario 3: AI Context Injection" was deleted entirely. The reviewer specifically requested to restore Scenario 3 and adapt it to the current equivalent for AI interaction.
- The original Chat functionality was removed, but AI context injection still exists in the application: it is now located in `lib/services/llm_ai_service.dart`, which uses the DeepSeek API to evaluate scanned food (`evaluateWithAI` method).
- Inside `LLMAiService.evaluateWithAI`, a `userPrompt` is constructed that dynamically injects the user's biometrics (`Edad`, `Peso`), `GoalType`, and `Allergies` from `UserProfileProvider`.
- The `test/app_test.dart` file already has a `TestHttpOverrides` interceptor that mocks `postUrl` and stores the HTTP request body in a list called `capturedPayloads` (originally designed exactly for Scenario 3 to verify the payload content).
- Currently, `LLMAiService` aborts the HTTP request if `deepSeekApiKey` is empty (which it is during tests, as `String.fromEnvironment('DEEPSEEK_API_KEY')` defaults to `''`).
- The easiest UI entry point to trigger this AI evaluation headlessly in a widget test without a mock camera stream is `ScanReviewScreen` (`lib/screens/scan_review_screen.dart`), which invokes the AI service directly when tapping the "Omitir ingredientes" button.

## 2. Logic Chain
1. To restore Scenario 3 correctly, we must test that the biometrics and goals stored in `UserProfileProvider` are successfully injected into the HTTP request body sent to the AI service.
2. Since `LLMAiService` prevents the HTTP request when the API key is empty, the Worker must add a bypass for test environments (`Platform.environment.containsKey('FLUTTER_TEST')`) in `lib/services/llm_ai_service.dart`. This ensures the HTTP request fires during the widget test.
3. Because the request fires, `TestHttpOverrides` will intercept it, mock the 200 OK DeepSeek response, and save the injected payload into `httpOverrides.capturedPayloads`.
4. In `test/app_test.dart`, we can insert the new `Scenario 3` test block inside the `E2E Test Suite: Tier 4 - Scenarios` group.
5. The test will configure mock SharedPreferences (e.g., Age 25, Weight 70.0, Goal 1), pump `ScanReviewScreen` wrapped in `MaterialApp` and `ChangeNotifierProvider`, tap "Omitir ingredientes", and then assert that `httpOverrides.capturedPayloads.last` contains the expected biometric strings.

## 3. Caveats
- `Platform.environment.containsKey('FLUTTER_TEST')` requires importing `dart:io` in `lib/services/llm_ai_service.dart`.
- The `ScanReviewScreen` requires a `NutritionalData` object, which must be imported from `package:kloless/services/ai_scanner_service.dart` along with `package:kloless/screens/scan_review_screen.dart` in `app_test.dart`.

## 4. Conclusion
The Worker must execute two specific code modifications to restore the test successfully:
1. **Modify `lib/services/llm_ai_service.dart`**:
   Add `import 'dart:io';` at the top.
   Update the key check on line ~14 from:
   `if (deepSeekApiKey.isEmpty) {`
   To:
   `if (deepSeekApiKey.isEmpty && !Platform.environment.containsKey('FLUTTER_TEST')) {`

2. **Add Scenario 3 to `test/app_test.dart`**:
   Import the required scanner files at the top:
   `import 'package:kloless/services/ai_scanner_service.dart';`
   `import 'package:kloless/screens/scan_review_screen.dart';`
   
   Insert the new test block immediately after Scenario 2 (around line 400):
   ```dart
   testWidgets('Scenario 3: AI Context Injection - scanner triggers LLM AI', (WidgetTester tester) async {
     SharedPreferences.setMockInitialValues({
       'user_age': 25,
       'user_weight': 70.0,
       'user_height': 175.0,
       'user_goal': 1, // loseFat
       'user_allergies': ['Gluten'],
     });

     httpOverrides.capturedPayloads.clear();

     final mockData = NutritionalData(
       calories: 100, protein: 10.0, carbs: 10.0, fat: 1.0, saturatedFat: 0.0, fiber: 0.0, salt: 0.0, rawText: '',
     );

     await tester.pumpWidget(
       ChangeNotifierProvider(
         create: (_) => UserProfileProvider(),
         child: MaterialApp(
           home: ScanReviewScreen(data: mockData),
         ),
       ),
     );
     await tester.pumpAndSettle();

     final skipButton = find.text('Omitir ingredientes');
     expect(skipButton, findsOneWidget);

     await tester.ensureVisible(skipButton);
     await tester.tap(skipButton);
     await tester.pumpAndSettle();

     expect(httpOverrides.capturedPayloads, isNotEmpty);
     final payload = httpOverrides.capturedPayloads.last;
     
     expect(payload, contains('Edad: 25'));
     expect(payload, contains('Peso: 70.0kg'));
     expect(payload, contains('Gluten'));
     expect(payload, contains('Perder Grasa'));
   });
   ```

## 5. Verification Method
- Execute `flutter test test/app_test.dart` in the `c:\Users\arace\proyectos\Caloget` directory.
- Verify that `Scenario 3` passes successfully, meaning the AI context injection is properly triggering and formatted.
