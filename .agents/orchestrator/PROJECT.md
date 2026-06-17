# Project: Kloless UI Redesign

## Architecture
- **Framework:** Flutter
- **Theme:** Vibrant, summer, organic shapes (`ClipPath`, `CustomPaint`), vector style.
- **Animations:** Lottie (`lottie` flutter package). Use minimal local JSON assets.
- **Module Boundaries:**
  - `lib/theme/` for colors and shapes.
  - `lib/screens/` for redesigned UI components.
  - `pubspec.yaml` & `assets/` for dependencies and resources.

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| 1 | M1_Setup | Add `lottie` dependency, create `assets/animation.json`, update `pubspec.yaml`. Create custom theme components. | none | DONE |
| 2 | M2_Screens | Redesign `lib/screens/*` applying new theme and Lottie animations. Ensure tests and build pass. | M1_Setup | DONE |

## Interface Contracts
### Assets ↔ Screens
- `assets/animation.json` provides a valid Lottie file that can be loaded via `Lottie.asset()`.

## Code Layout
- `c:\Users\arace\proyectos\Caloget\lib\screens\`
- `c:\Users\arace\proyectos\Caloget\lib\theme\`
- `c:\Users\arace\proyectos\Caloget\assets\`
