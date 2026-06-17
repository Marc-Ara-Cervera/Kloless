## 2026-06-09T08:53:07Z
Read `c:/Users/arace/proyectos/Caloget/TEST_INFRA.md` and the current `c:/Users/arace/proyectos/Caloget/integration_test/app_test.dart`.
The previous tests FAILED because they lacked coverage (only 3 tests, failing minimums) and violated opaque-box principles (accessed internal state instead of UI).
Analyze how to structure the test cases to achieve the required coverage thresholds (Tier 1-4) using purely opaque-box techniques (checking UI elements, SharedPreferences, Mock HTTP).
Provide your strategy in handoff.md.
