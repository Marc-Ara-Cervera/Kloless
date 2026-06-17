# BRIEFING — 2026-06-10T21:03:00Z

## Mission
Analizar la estructura del código del proyecto Caloget para entender la integración de Open Food Facts, el manejo del perfil del usuario, la configuración de DeepSeek, el flujo de pantallas de escaneo y resultados, y el entorno de pruebas.

## 🔒 My Identity
- Archetype: Teamwork Explorer
- Roles: Investigator, Reporter
- Working directory: c:\Users\arace\proyectos\Caloget\.agents\explorer_analysis
- Original parent: 1eaf4bb2-d858-4b17-8a12-1885d84de1ca
- Milestone: Codebase Investigation

## 🔒 Key Constraints
- Read-only investigation — do NOT implement code modifications in the main codebase (only write to our own folder).
- Respond in Spanish (castellano) where possible.
- Use everyday analogies and examples to explain complex concepts.

## Current Parent
- Conversation ID: 1eaf4bb2-d858-4b17-8a12-1885d84de1ca
- Updated: 2026-06-10T19:01:00Z

## Investigation State
- **Explored paths**:
  - `lib/services/open_food_facts_service.dart` (Open Food Facts integration methods)
  - `lib/providers/user_profile_provider.dart` (User Profile goals, biometrics, preferences)
  - `lib/services/llm_ai_service.dart` (DeepSeek interaction, prompt engineering, multi-turn functions)
  - `lib/services/ai_scanner_service.dart` (ML Kit OCR & barcode scanning, local evaluator)
  - `lib/screens/scan_screen.dart` (Camera stream, EAN scanner and image shutter flow)
  - `lib/screens/scan_review_screen.dart` (Manual nutrient values editing)
  - `lib/screens/scan_ingredients_screen.dart` (OCR for ingredients trigger)
  - `lib/screens/scan_ingredients_review_screen.dart` (Manual ingredients editing and submit)
  - `lib/screens/scan_result_approved_screen.dart` (Approved screen layout)
  - `lib/screens/scan_result_warning_screen.dart` (Warning screen layout)
  - `test/app_test.dart` (Widget and E2E test suite)
  - `pubspec.yaml` (Project dependencies)
  - `PROJECT.md`, `TEST_READY.md`, `TEST_INFRA.md` (Project plans and testing documents)
- **Key findings**:
  - Open Food Facts API is called directly via HTTP GET request headers containing `User-Agent: CalogetApp/1.0`. Offers methods to fetch a product by EAN, list healthy alternatives for a category, and determine a highlighted text depending on the user's goal.
  - User goals are stored as a `GoalType` enum. The provider `UserProfileProvider` stores user biometrics, recalculates BMR using a sex-differentiated Mifflin-St Jeor / Harris-Benedict style formula, and persists values in `SharedPreferences`.
  - DeepSeek API uses a hardcoded personal key (`sk-f19212e113e64811b0897a42a823597b`) pointing to `https://api.deepseek.com/chat/completions` using the `"deepseek-chat"` model. It implements function-calling for final results registering, alternative searching, and food card creation.
  - Scanning flow redirects EAN hits directly to LLM evaluation, whereas unrecognized ones prompt a manual photo of ingredients. Manual corrections of nutrients and ingredients can be input prior to AI evaluation. Results show a Duolingo-style 3D badge.
- **Unexplored areas**:
  - Other UI screens (e.g. `discover_screen.dart`, `profile_screen.dart`).
  - Lottie animation and camera package configuration details on actual device hardware.

## Key Decisions Made
- Checked files using `view_file` to establish the exact architecture and flow maps.
- Verified test location in `test/app_test.dart` and ran tests using `flutter test test/app_test.dart`.

## Artifact Index
- `c:\Users\arace\proyectos\Caloget\.agents\explorer_analysis\analysis.md` — Detailed report on codebase analysis.
- `c:\Users\arace\proyectos\Caloget\.agents\explorer_analysis\handoff.md` — Handoff protocol document.
