# Scope: Test Pipeline Fix

## Architecture
- Target files: `integration_test/app_test.dart` -> move to `test/app_test.dart` or similar.
- Focus: The integration tests cannot run on the host environment because of missing developer mode (symlinks) and no web support. The tests must be converted to standard Flutter Widget Tests (`flutter test`) that can run headlessly.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | Convert to Widget Tests | Migrate integration tests to widget tests in `test/`, run `flutter test`, and ensure they PASS genuinely. | none | PLANNED |
