# Scope: Autonomous Nutritional Agent & Dynamic Screens

## Architecture
- **State Management**: `UserProfileProvider` (BMR and profile metadata).
- **AI Service**: `LLMAiService` calling DeepSeek with tool calls (`registrar_evaluacion_nutricional`, `buscar_alternativas_supermercado`, etc.).
- **UI screens**: `ScanResultApprovedScreen` and `ScanResultWarningScreen` rendering widgets based on `ScanResult.dynamicSections`.
- **Tests**: `integration_test/app_test.dart` simulating multiple user profiles and verifying dynamic section rendering.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | Data Structs & LLM service | Add `dynamicSections` to `ScanResult`. Configure DeepSeek tool calling with `dynamic_sections` parameter and off-calls. | none | DONE |
| 2 | Dynamic UI Render | Update approved/warning result screens to render sections conditionally based on `result.dynamicSections`. | M1 | DONE |
| 3 | E2E Integration Tests | Create `integration_test/app_test.dart` with 3 test scenarios verifying dynamic rendering. | M2 | IN_PROGRESS |

## Interface Contracts
### `LLMAiService` ↔ `ScanResult`
- `ScanResult` includes `final List<String> dynamicSections`.
- `registrar_evaluacion_nutricional` function parameters include `"dynamic_sections"`.

### UI Screens ↔ `ScanResult`
- If `result.dynamicSections.contains('advertencias_ingredientes')`, display ingredient/nutrient warning widgets.
- If `result.dynamicSections.contains('alternativas_saludables')`, display healthy alternatives widgets.
- If `result.dynamicSections.contains('explicacion_biometricos')`, display biometric stats/explanations.

## Code Layout
- lib/services/ai_scanner_service.dart
- lib/services/llm_ai_service.dart
- lib/screens/scan_result_approved_screen.dart
- lib/screens/scan_result_warning_screen.dart
- integration_test/app_test.dart
