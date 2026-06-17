# E2E Test Infra: Caloget Profile Redesign

## Test Philosophy
- Opaque-box, requirement-driven. No dependency on implementation design.
- Methodology: Category-Partition + BVA + Pairwise + Workload Testing.
- Note: E2E tests for Flutter will be implemented using the integration_test package.

## Feature Inventory
| # | Feature | Source (requirement) | Tier 1 | Tier 2 | Tier 3 |
|---|---------|---------------------|:------:|:------:|:------:|
| 1 | Biometric Data Input (Age, Weight, Height, Gender) | ORIGINAL_REQUEST §R1, R2 | 5      | 5      | ✓      |
| 2 | BMR Calculation Persistence & Accuracy | ORIGINAL_REQUEST §R1 | 5      | 5      | ✓      |
| 3 | Expanded Goals Selection | ORIGINAL_REQUEST §R3 | 5      | 5      | ✓      |
| 4 | AI Context Injection | ORIGINAL_REQUEST §R4 | 5      | 5      | ✓      |

## Test Architecture
- Test runner: `flutter test integration_test/app_test.dart`
- Test case format: Flutter integration tests exercising the UI elements to input data, verify computed UI state, and check shared preferences or mocked service calls.
- Directory layout:
  - `integration_test/`
    - `app_test.dart` (Main test suite for E2E scenarios)
    - `robots/` (Page object models, optional)

## Real-World Application Scenarios (Tier 4)
| # | Scenario | Features Exercised | Complexity |
|---|----------|--------------------|------------|
| 1 | Complete profile setup for new user with 'Volumen' goal, verify BMR is correct | 1, 2, 3 | Medium |
| 2 | Update profile for existing user, change goal and biometrics, check new AI prompt | 1, 2, 3, 4 | High |

## Coverage Thresholds
- Tier 1: ≥5 per feature
- Tier 2: ≥5 per feature (where boundaries exist)
- Tier 3: pairwise coverage of major feature interactions
- Tier 4: ≥5 realistic application scenarios
