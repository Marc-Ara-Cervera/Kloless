# Test Infrastructure

## Testing Layers
- **test/app_test.dart** — 18 tests: Widget + unit tests covering biometrics, BMR, goals, AI context injection, UI rendering, and boundary values.
- **integration_test/app_test.dart** — 3 E2E tests (Escenario 1/2/3) using IntegrationTestWidgetsFlutterBinding with mocked HTTP for DeepSeek + Open Food Facts.
- **test/widget_test.dart** — 1 smoke test (app can be instantiated).

## Key Features Tested
| Feature | Test type | Coverage |
|---------|-----------|----------|
| Biometric Data Input | Widget (onChanged) | Age/Weight/Height/Gender input + SharedPreferences persistence |
| BMR Calculation | Widget (label visible) | Label presence verified; numeric accuracy in unit test |
| Expanded Goals | Widget (onChanged) | 7 GoalType values selectable + SharedPreferences |
| AI Context Injection | Widget + HTTP mock | Payload contains Edad, Peso, goal string |
| Boundary Values | Widget (onChanged) | Weight (30/150), Age (12/100), Invalid values rejected |
| Cross-Feature | Navigation | Tab switching retains values (IndexedStack) |
| Dynamic Sections | Unit | ScanResult defaults + evaluateData population |

## Notes
- API key is user-provided (set in profile screen). No credentials in code.
- Integration E2E tests require a real device/emulator for camera.
- Some tests use `onChanged` directly on Slider/WheelChooser to bypass widget tester drag flakiness.
