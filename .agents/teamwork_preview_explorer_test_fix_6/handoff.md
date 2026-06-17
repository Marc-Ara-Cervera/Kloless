# Observation
- In `test/app_test.dart` from the initial commit, "Scenario 3: AI Context Injection" was checking an AI integration by looking for a 'Chat' tab (`find.text('Chat')`) and a `TextField`.
- The UI no longer contains a 'Chat' tab. AI evaluation has been migrated to the `ScanScreen` workflow using the `LLMAiService.evaluateWithAI` method.
- The `test/app_test.dart` already sets up a `TestHttpOverrides` class that intercepts POST requests and captures payloads in `capturedPayloads`.
- The `ScanReviewScreen` has an "Omitir ingredientes" button which triggers `LLMAiService.evaluateWithAI(data, userProfile)` and sends a POST request to the LLM API.

# Logic Chain
1. Since the 'Chat' tab is gone, the current way the application communicates with the AI is through the food scanning feature.
2. The AI Context Injection test aims to verify that the HTTP payload sent to the LLM API contains the user's biometrics and goal (e.g., "Edad: 35", "Peso: 85.0kg", "Ganar Masa Muscular").
3. Because simulating a physical camera barcode scan using `google_mlkit_barcode_scanning` within a headless widget test is complex and fragile, we can adapt the test by simulating the step immediately after scanning.
4. By using `Navigator.push` to navigate directly to the `ScanReviewScreen` with dummy `NutritionalData`, we bypass the camera feed.
5. Tapping the "Omitir ingredientes" button on `ScanReviewScreen` will invoke the `LLMAiService`, which will hit the mocked HTTP client. We can then inspect `httpOverrides.capturedPayloads` to verify context injection.

# Caveats
- Using `Navigator.push` directly in a widget test is a slight departure from pure black-box E2E testing, but it is a necessary and standard compromise to test camera/AI flows in a headless environment.

# Conclusion
Restore "Scenario 3" in `test/app_test.dart` inside the `Tier 4 - Scenarios` group. Adapt it to trigger the AI by pushing `ScanReviewScreen` with dummy data and clicking "Omitir ingredientes". Assert that `httpOverrides.capturedPayloads` contains the injected user profile context.

# Verification Method
Run `flutter test test/app_test.dart`. The test `Scenario 3: AI Context Injection test` should pass and confirm the AI receives the biometrics.

### Proposed Code Change for Worker
1. Insert these imports at the top of `test/app_test.dart`:
```dart
import 'package:kloless/screens/scan_review_screen.dart';
import 'package:kloless/services/ai_scanner_service.dart';
```

2. Insert this inside the `Tier 4 - Scenarios` group in `test/app_test.dart`:

```dart
    testWidgets('Scenario 3: AI Context Injection test', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'user_age': 35,
        'user_weight': 85.0,
        'user_goal': 0, // 0 = gainMuscle
        'user_height': 180.0,
      });

      // Asegurarse de que el historial de peticiones esté limpio
      httpOverrides.capturedPayloads.clear();

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(),
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navegar a la pantalla de Review saltando la cámara para desencadenar la IA
      final BuildContext context = tester.element(find.byType(app.MainNavigationScreen));
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScanReviewScreen(
            data: NutritionalData(calories: 100, fat: 5, carbs: 10, protein: 20, rawText: '', salt: 1.0, saturatedFat: 1.0, fiber: 2.0),
          ),
        ),
      );
      
      await tester.pumpAndSettle();

      // Pulsar omitir ingredientes para forzar el escaneo de IA
      await tester.tap(find.text('Omitir ingredientes'));
      await tester.pumpAndSettle();

      // Verificar que el payload contiene el contexto biométrico
      expect(httpOverrides.capturedPayloads, isNotEmpty);
      final payload = httpOverrides.capturedPayloads.first;
      
      expect(payload, contains('Edad: 35'));
      expect(payload, contains('Peso: 85.0kg'));
      expect(payload, contains('Ganar Masa Muscular'));
    });
```
