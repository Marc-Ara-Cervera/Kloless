# Scope: M2_Screens

## Architecture
- Module: `lib/screens/`
- Theme Reference: `lib/theme/summer_theme.dart` (provides shapes, colors)
- Assets: `assets/animation.json`

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | M2_Screens | Redesign `lib/screens/*` applying new theme (vibrant colors, `ClipPath`, `CustomPaint`) and include Lottie animations (`Lottie.asset('assets/animation.json')`). Ensure tests and build pass without errors. | none | DONE |

## Interface Contracts
- Screens must retain all existing core logic (scanners, state management, provider usage, camera calls, etc.).
- UI changes only. Wrap screens in vibrant summer designs and include the Lottie animations in empty states, loading screens, or backgrounds.
