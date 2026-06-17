# Project: Caloget
# Scope: Profile and Biometrics Redesign

## Architecture
- **State Management**: `user_profile_provider.dart` using Provider and SharedPreferences.
- **UI**: `profile_screen.dart` displaying user settings.
- **Service**: `llm_ai_service.dart` generates prompts using user data.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | State & AI Integrations | Expand GoalType, add Biometrics & BMR to provider, persist data, enrich AI prompt in llm_ai_service.dart. | none | DONE |
| 2 | Profile UI Redesign | Refactor profile_screen.dart into modular cards, use modern UI packages for biometrics (sliders/rotary). | M1 | DONE |

## Interface Contracts
### `UserProfileProvider` ↔ `ProfileScreen`
- `UserProfileProvider` exposes properties: `age` (int), `weight` (double), `height` (double), `gender` (String/enum), `bmr` (double).
- Provider methods: `updateBiometrics(...)` which internally recalculates `bmr` using Mifflin-St Jeor and saves to SharedPreferences.

### `UserProfileProvider` ↔ `LlmAiService`
- Prompt generation functions in AI service must receive the calculated BMR and biometric stats, or read them directly if injected, to append to the instructions for deep personalization.

## Code Layout
- lib/providers/user_profile_provider.dart
- lib/screens/profile_screen.dart
- lib/services/llm_ai_service.dart
