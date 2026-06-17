# Scope: M1 - State & AI Integrations

## Architecture
- Target files: `lib/providers/user_profile_provider.dart`, `lib/services/llm_ai_service.dart`.
- Focus: Update state for biometrics, implement BMR calculation, expand goals, inject into AI prompt.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | State & AI Integrations | Expand GoalType, add Biometrics & BMR to provider, persist data, enrich AI prompt in llm_ai_service.dart. | none | DONE |

## Interface Contracts
### `UserProfileProvider` ↔ `ProfileScreen`
- `UserProfileProvider` exposes properties: `age` (int), `weight` (double), `height` (double), `gender` (String/enum), `bmr` (double).
- Provider methods: `updateBiometrics(...)` which internally recalculates `bmr` using Mifflin-St Jeor and saves to SharedPreferences.
