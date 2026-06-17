# Project: Autonomous Nutritional Agent & Dynamic Result Screens

## Architecture
- **State & Profiles**: `UserProfileProvider` stores biometric data (age, weight, height, gender), goal types, allergies, and preferred supermarket. It computes BMR using Mifflin-St Jeor.
- **AI Engine**: `LLMAiService` interfaces with DeepSeek using multi-step tool calls to evaluate food data and fetch alternatives.
- **Dynamic UI**: Scanned results screens render layout modules dynamically based on the list of sections returned in `ScanResult.dynamicSections`.
- **E2E Testing**: Automated integration tests in `integration_test/app_test.dart` validating various user profiles and modular result screens.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | Data Structs & LLM service | Introduce `dynamicSections` to `ScanResult`. Configure tool calls with the mandatory `dynamic_sections` parameter and update prompts/fallback logic. | none | DONE |
| 2 | Dynamic UI Render | Refactor `ScanResultApprovedScreen` and `ScanResultWarningScreen` to build sections dynamically based on `result.dynamicSections`. | M1 | DONE |
| 3 | E2E Integration Tests | Implement `integration_test/app_test.dart` verifying dynamic sections under 3 different user profiles. | M2 | IN_PROGRESS |

## Interface Contracts
### `LLMAiService` ↔ `ScanResult`
- `ScanResult` exposes a `List<String> dynamicSections` property.
- Tool call function `registrar_evaluacion_nutricional` requires `dynamic_sections` parameter.

### UI Screens ↔ `ScanResult.dynamicSections`
- `'advertencias_ingredientes'`: renders ingredient warning cards/warnings.
- `'alternativas_saludables'`: renders healthy alternatives carousel.
- `'explicacion_biometricos'`: renders biometric stats & BMR breakdown.

## Code Layout
- lib/services/ai_scanner_service.dart (ScanResult & Local evaluation)
- lib/services/llm_ai_service.dart (DeepSeek integrations & fallbacks)
- lib/screens/scan_result_approved_screen.dart (Approved result screen UI)
- lib/screens/scan_result_warning_screen.dart (Warning result screen UI)
- integration_test/app_test.dart (E2E Integration tests)
