---
name: Summer Vitality
colors:
  surface: '#f9f9f9'
  surface-dim: '#dadada'
  surface-bright: '#f9f9f9'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f3f3'
  surface-container: '#eeeeee'
  surface-container-high: '#e8e8e8'
  surface-container-highest: '#e2e2e2'
  on-surface: '#1a1c1c'
  on-surface-variant: '#57423d'
  inverse-surface: '#2f3131'
  inverse-on-surface: '#f1f1f1'
  outline: '#8a716c'
  outline-variant: '#dec0b9'
  surface-tint: '#a33d25'
  primary: '#a33d25'
  on-primary: '#ffffff'
  primary-container: '#ff8264'
  on-primary-container: '#731b06'
  inverse-primary: '#ffb4a3'
  secondary: '#2a6a45'
  on-secondary: '#ffffff'
  secondary-container: '#aef2c2'
  on-secondary-container: '#30704a'
  tertiary: '#1b6968'
  on-tertiary: '#ffffff'
  tertiary-container: '#6cb2b0'
  on-tertiary-container: '#004343'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdad2'
  primary-fixed-dim: '#ffb4a3'
  on-primary-fixed: '#3d0700'
  on-primary-fixed-variant: '#832610'
  secondary-fixed: '#aef2c2'
  secondary-fixed-dim: '#93d5a7'
  on-secondary-fixed: '#00210f'
  on-secondary-fixed-variant: '#0a522f'
  tertiary-fixed: '#a8efed'
  tertiary-fixed-dim: '#8cd3d1'
  on-tertiary-fixed: '#00201f'
  on-tertiary-fixed-variant: '#00504f'
  background: '#f9f9f9'
  on-background: '#1a1c1c'
  surface-variant: '#e2e2e2'
typography:
  display:
    fontFamily: Montserrat
    fontSize: 40px
    fontWeight: '900'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Montserrat
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-lg-mobile:
    fontFamily: Montserrat
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 34px
  headline-md:
    fontFamily: Montserrat
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  title-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 26px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '700'
    lineHeight: 16px
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  full: 9999px
spacing:
  base: 8px
  xs: 4px
  sm: 12px
  md: 24px
  lg: 40px
  xl: 64px
  margin-mobile: 20px
  margin-desktop: 48px
  gutter: 16px
---

## Brand & Style
This design system is built to evoke the warmth of a perpetual summer—energetic, optimistic, and refreshingly clean. It targets health-conscious individuals who seek a playful, gamified approach to nutrition without the clinical coldness of traditional fitness trackers.

The aesthetic combines **Minimalism** with **High-Contrast Saturated Pastels**. The interface remains uncluttered with vast amounts of white space, allowing the vibrant palette to act as a reward mechanism. The emotional response is one of encouragement; the UI feels less like a chore and more like a sunny day at the beach, making the habit of logging nutrition feel light and accessible.

## Colors
The palette is a collection of "Saturated Pastels" that mimic a summer sunset and tropical landscape.

- **Primary (Sunset Orange):** Used for primary actions, high-energy achievements, and critical brand touchpoints.
- **Secondary (Mint Green):** Used for health indicators, success states, and "balanced" nutritional data.
- **Tertiary (Pool Blue):** Used for hydration tracking and secondary interactive elements.
- **Quaternary (Sand Yellow):** Used for accents, warnings, or specialty categories like "energy" or "vitamins."
- **Neutral (Off-White):** A soft, slightly warm background (#F9F9F9) that reduces eye strain compared to pure white while maintaining a clean, minimalist base.

## Typography
The typography strategy relies on the contrast between high-impact, geometric headlines and soft, approachable body text.

**Montserrat** is used for all headlines. Its bold and black weights provide the "gamified" and "urgent" energy required for nutritional goals. It should be used with tight tracking in display sizes to feel more cohesive and impactful.

**Plus Jakarta Sans** serves as the functional workhorse. Its slightly rounded terminals and open apertures complement the friendly brand personality while ensuring high legibility for ingredient lists and caloric data. Use Medium weights for labels to ensure they stand out against the saturated background colors.

## Layout & Spacing
This design system utilizes a **Fluid Grid** with generous safe-area margins to emphasize its minimalist base. 

- **Mobile First:** The layout follows a 4-column structure for mobile devices with a 20px margin. 
- **The 8px Rhythm:** All spacing tokens are multiples of 8. This ensures a consistent vertical rhythm, especially important in data-heavy nutritional lists.
- **Whitespace as Content:** Avoid packing elements tightly. Use the `lg` (40px) spacing between major card sections to create a sense of "breeze" and openness consistent with the summer theme.

## Elevation & Depth
To maintain the "clean and friendly" vibe, this design system avoids heavy, dark shadows. Instead, it uses **Tonal Layers**, **Ambient Glows**, and **Flat 3D Vector Shadows**.

- **Surface Tiers:** Use subtle variations of the neutral background to define secondary containers.
- **Ambient Shadows:** Shadows should be highly diffused (30px+ blur) and tinted with the primary or secondary colors at very low opacity (5-8%). This creates a "soft glow" effect rather than a "lifted" effect, making the UI feel like it's resting on a bed of light.
- **Flat 3D Vector Shadows:** Interactive elements (such as buttons and data cards) use thick, solid, non-blurred shadows (typically 4-6px offset). This mimics flat vector illustrations (Adobe Illustrator style), giving elements a clear tactile height.
- **Glassmorphism:** Use backdrop blurs (20px) on navigation bars and modal overlays to maintain a sense of depth and transparency, mimicking the look of frosted glass or pool water.

## Shapes
The shape language is defined by extreme roundedness. Every corner is a soft curve, removing any "sharpness" or "aggression" from the health-tracking experience.

Containers, progress bars, and image frames should utilize `rounded-2xl` (2rem / 32px) and `rounded-3xl` (3rem / 48px) values. This creates a "pill" or "pebble" aesthetic that feels tactile and friendly to the touch. It also reinforces the gamified nature of the app, making UI elements feel like physical toy pieces.

## Components
Consistent component execution is vital for the friendly, visual nature of the product.

- **Buttons (3D Tactile Buttons):** Primary buttons are oversized (56px+ height) with a full pill-shape radius. They feature a solid 3D shadow base. Upon tapping, they animate by physically translating downwards (`Transform.translate`), simulating a mechanical keyboard press. This clicky, squishy response increases engagement.
- **Cards (DuoCard):** Nutritional data cards should use the off-white neutral background with a thick, solid border/shadow (color matched to the outline-variant `#DEC0B9`). Default corner radius is 32px (`rounded-2xl`).
- **Chips:** Used for food categories or diet tags. These should be fully rounded, using low-opacity versions of the primary colors with high-saturation text.
- **Progress Bars:** These are thick (12-16px) and fully rounded. The track should be a very pale version of the fill color to show the path remaining.
- **Input Fields:** Large, rounded boxes (pill-shaped) with 24px horizontal padding and neutral background fill. The focus state features a Pool Blue (`#1B6968`) border glow.
- **Gamification Icons:** Icons should be thick-stroked (2pt minimum) and rounded at the terminals to match the typography and shape language.

## Animations & Transitions
Transitions are designed to feel springy, elastic, and alive, matching the gamified aesthetic of the app.

- **Directional Tab Transitions:** Changing tabs in the main navigation bar uses horizontal shared-axis transitions. The screens slide left or right depending on whether the user is navigating forward or backward in the tab order, providing a cohesive spatial map.
- **Bouncy Page Transitions (DuoPageRoute):** When pushing new screens, the incoming page slides in while scaling from 96% to 100%. The motion utilizes a spring overshoot curve (`Curves.easeOutBack`) to create a playful bounce as it snaps into place.
- **Tactile Loaders:** Dialog loaders avoid heavy third-party assets to prevent runtime crashes. Instead, they feature native circular loaders styled with primary/secondary branding, centered inside a thick, rounded card.