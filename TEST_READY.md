# Test Suite Status

## Test Runner
- Command: `flutter test` (unit + widget tests, 18 tests)
- Command: `flutter test integration_test/app_test.dart` (E2E tests, 3 tests, requires device/emulator)
- Expected: all tests pass with exit code 0

## Coverage Summary (test/app_test.dart)
| Tier | Count | Description |
|------|------:|-------------|
| 1. Feature Coverage | 3 | Biometrics, BMR display, Goals (SharedPreferences) |
| 2. Boundary & Corner | 3 | Weight (30/150), Age (12/100), Invalid values rejected |
| 3. Cross-Feature | 1 | State transitions across tabs |
| 4. Real-World Application | 5 | Full scenarios + AI Context Injection |
| Unit: Dynamic Sections | 2 | ScanResult defaults, evaluateData sections |
| Unit: Widget Rendering | 3 | Approved/Warning screens, conditional sections |
| Smoke | 1 | App can be instantiated |
| **Total** | **18** | |

## Notes
- Tests use a mix of opaque-box (UI assertions) and pragmatic techniques (direct `onChanged` calls on sliders/wheels to bypass drag flakiness).
- AI Context Injection test sets a test API key and verifies the HTTP payload contains biometric context.
- No conditional skips are used.
- API key is user-provided via profile settings (no longer hardcoded).
