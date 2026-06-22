---
name: Sacred Path Identity
colors:
  surface: '#f9f9fc'
  surface-dim: '#dadadc'
  surface-bright: '#f9f9fc'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f3f6'
  surface-container: '#eeeef0'
  surface-container-high: '#e8e8ea'
  surface-container-highest: '#e2e2e5'
  on-surface: '#1a1c1e'
  on-surface-variant: '#3f4940'
  inverse-surface: '#2f3133'
  inverse-on-surface: '#f0f0f3'
  outline: '#6f7a6f'
  outline-variant: '#bfc9bd'
  surface-tint: '#126c39'
  primary: '#004a23'
  on-primary: '#ffffff'
  primary-container: '#006432'
  on-primary-container: '#8ade9f'
  inverse-primary: '#85d99a'
  secondary: '#735c00'
  on-secondary: '#ffffff'
  secondary-container: '#fed65b'
  on-secondary-container: '#745c00'
  tertiary: '#3f3f3a'
  on-tertiary: '#ffffff'
  tertiary-container: '#575651'
  on-tertiary-container: '#cecbc5'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#a0f5b4'
  primary-fixed-dim: '#85d99a'
  on-primary-fixed: '#00210c'
  on-primary-fixed-variant: '#005228'
  secondary-fixed: '#ffe088'
  secondary-fixed-dim: '#e9c349'
  on-secondary-fixed: '#241a00'
  on-secondary-fixed-variant: '#574500'
  tertiary-fixed: '#e5e2db'
  tertiary-fixed-dim: '#c9c6c0'
  on-tertiary-fixed: '#1c1c18'
  on-tertiary-fixed-variant: '#474742'
  background: '#f9f9fc'
  on-background: '#1a1c1e'
  surface-variant: '#e2e2e5'
typography:
  display-lg:
    fontFamily: Lexend
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Lexend
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
  headline-lg-mobile:
    fontFamily: Lexend
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  title-md:
    fontFamily: Lexend
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Lexend
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Lexend
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-lg:
    fontFamily: Lexend
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.1px
  arabic-display:
    fontFamily: Lexend
    fontSize: 36px
    fontWeight: '500'
    lineHeight: 52px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 8px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 40px
  xxl: 64px
  margin-mobile: 20px
  margin-desktop: 120px
  gutter: 16px
---

## Brand & Style
The design system is anchored in the concept of "The Tranquil Guide." It prioritizes spiritual focus by minimizing visual noise, ensuring that pilgrims can navigate their journey with peace of mind. The aesthetic is **Modern Corporate** with a **Tactile** touch, blending the reliability of a high-end travel service with the reverence of a religious companion.

The target audience ranges from tech-savvy younger pilgrims to elderly users requiring high accessibility. Consequently, the UI utilizes large interactive areas, high-contrast ratios, and a generous use of whitespace to evoke a sense of calm and clarity.

## Colors
The palette is dominated by **Deep Islamic Green (#006432)**, representing life and spirituality, used for primary actions and brand identity. **Sand Gold (#D4AF37)** is reserved for highlights, sacred milestones, and premium indicators. 

Backgrounds utilize a mix of pure white and **Soft Sand (#F4F1EA)** to reduce screen glare during outdoor use in bright environments. Text colors are strictly high-contrast to meet WCAG AA standards, ensuring legibility for older demographics.

## Typography
This design system uses **Lexend** for its exceptional readability and friendly, open character. Its wide letterforms and generous x-height assist users with visual impairments. 

Special care must be taken with bilingual layouts. Arabic text should be scaled 125% relative to English to maintain visual parity and legibility of diacritics. All body text for instructions must be at least 18px (`body-lg`) to ensure ease of reading while in motion or under direct sunlight.

## Layout & Spacing
The layout follows a **Fluid Grid** model with a focus on "Safe Touch Zones." On mobile devices, a 4-column grid is used with 20px outside margins. 

Spacing is intentionally generous (`xl` and `xxl` units) between functional groups to prevent accidental taps and cognitive overload. Content containers should maintain a vertical rhythm of 16px to 24px to separate information clearly. For elderly accessibility, interactive elements (buttons, toggles) must never be smaller than 48dp in height.

## Elevation & Depth
Depth is conveyed through **Tonal Layering** and soft, natural shadows. This design system avoids harsh borders in favor of subtle elevation to indicate interactable surfaces.

- **Level 0 (Base):** Primary background color.
- **Level 1 (Cards):** 1px subtle stroke (#E0E0E0) or a very soft ambient shadow (Y: 2, Blur: 8, Opacity: 0.05).
- **Level 2 (Active Elements):** Focused cards or modals, using a more pronounced shadow (Y: 4, Blur: 12, Opacity: 0.1) with a slight green tint in the shadow for Primary elements.
- **Level 3 (Emergency/SOS):** High-contrast red surfaces with no shadow to emphasize urgency and flatness against the canvas.

## Shapes
The shape language is defined by **High Circularity**. Standard cards and input fields use a **16px (1rem)** corner radius to feel approachable and soft. 

Buttons and specialized chips for Hajj rituals use the **Pill-shaped (3)** radius to distinguish them as high-priority interactive elements. Iconography must follow this logic, using rounded terminals and thick, 2px strokes for better visibility.

## Components
- **Buttons:** Primary buttons use the Deep Green background with White text. Minimum height is 56px. The "SOS" button is a floating action button (FAB) at the bottom-right, styled in SOS Red with a high-contrast icon.
- **Cards:** Used for itinerary items and prayer times. Cards should have a 16px padding and use `title-md` for headers.
- **Inputs:** Use a light grey fill (#F5F5F5) with a 16px radius. Labels must always be visible (not floating) to aid users with memory or cognitive fatigue.
- **Ritual Progress Chips:** Pill-shaped indicators that use Success Green for completed steps and Sand Gold for the current "In Progress" step.
- **Lists:** High-density lists are avoided. Each list item should have a minimum height of 72px with clear dividers and trailing chevron icons for navigation.
- **Modals:** Use a heavy backdrop blur (12px) to keep the focus entirely on the modal content, providing a sense of privacy and focus during spiritual reflection or critical tasks.