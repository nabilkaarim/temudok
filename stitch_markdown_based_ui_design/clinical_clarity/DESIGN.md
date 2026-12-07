---
name: Clinical Clarity
colors:
  surface: '#FFFFFF'
  surface-dim: '#d7dbd7'
  surface-bright: '#f7faf6'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f1f4f1'
  surface-container: '#ebefeb'
  surface-container-high: '#e5e9e5'
  surface-container-highest: '#e0e3e0'
  on-surface: '#181d1a'
  on-surface-variant: '#3f4944'
  inverse-surface: '#2d312f'
  inverse-on-surface: '#eef2ee'
  outline: '#6f7a74'
  outline-variant: '#bec9c3'
  surface-tint: '#086b53'
  primary: '#005440'
  on-primary: '#ffffff'
  primary-container: '#0f6e56'
  on-primary-container: '#9aedcf'
  inverse-primary: '#84d6b9'
  secondary: '#1960a6'
  on-secondary: '#ffffff'
  secondary-container: '#7ab3ff'
  on-secondary-container: '#00447e'
  tertiary: '#78352b'
  on-tertiary: '#ffffff'
  tertiary-container: '#954c41'
  on-tertiary-container: '#ffd3cc'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#a0f3d4'
  primary-fixed-dim: '#84d6b9'
  on-primary-fixed: '#002117'
  on-primary-fixed-variant: '#00513e'
  secondary-fixed: '#d4e3ff'
  secondary-fixed-dim: '#a4c9ff'
  on-secondary-fixed: '#001c39'
  on-secondary-fixed-variant: '#004883'
  tertiary-fixed: '#ffdad4'
  tertiary-fixed-dim: '#ffb4a8'
  on-tertiary-fixed: '#3b0804'
  on-tertiary-fixed-variant: '#743329'
  background: '#f7faf6'
  on-background: '#181d1a'
  surface-variant: '#e0e3e0'
  primary-light: '#E1F5EE'
  success: '#3B6D11'
  success-light: '#EAF3DE'
  warning: '#854F0B'
  danger: '#A32D2D'
  neutral-text-primary: '#1A1A1A'
  neutral-text-secondary: '#666666'
  neutral-text-muted: '#9E9E9E'
  border: '#E0E0E0'
  page-bg: '#F9F9F9'
typography:
  headline-lg:
    fontFamily: Public Sans
    fontSize: 24px
    fontWeight: '500'
    lineHeight: 32px
  headline-md:
    fontFamily: Public Sans
    fontSize: 18px
    fontWeight: '500'
    lineHeight: 24px
  title-card:
    fontFamily: Public Sans
    fontSize: 16px
    fontWeight: '500'
    lineHeight: 20px
  body-lg:
    fontFamily: Public Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Public Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-sm:
    fontFamily: Public Sans
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  caption:
    fontFamily: Public Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  container-max: 600px
  section-gap: 24px
  element-gap: 16px
  stack-gap-sm: 8px
  touch-target-min: 40px
  page-margin: 16px
---

## Brand & Style

The design system is engineered to provide a **clean, professional, and trustworthy** experience for patients navigating healthcare logistics. The brand personality is clinical yet approachable, prioritizing clarity and ease of use to reduce the cognitive load and anxiety often associated with medical appointments.

The chosen design style is **Corporate / Modern**, characterized by:
- **Mobile-First Efficiency:** A compact, centered layout optimized for touch targets and one-handed operation.
- **Trust-Based Aesthetics:** A palette rooted in healthcare greens (Teal) and professional blues, signaling reliability.
- **Functional Minimalism:** Elimination of unnecessary shadows or decorative elements, using subtle 1px borders and ample white space to guide the user's eye through the multi-step booking process.
- **Accessibility-First:** High-contrast text and clear status indicators (Success, Warning, Danger) that do not rely solely on color.

## Colors

The color system is divided into functional categories to assist in user decision-making during the booking flow.

- **Primary (Teal):** Used for primary actions, active stepper states, and brand accents. It represents health and vitality.
- **Secondary (Blue):** Reserved for informational links, secondary buttons, and supplementary icons.
- **Status Tints:** 
    - **Success (Green):** Indicates available slots and successful confirmations.
    - **Warning (Amber):** Alerts users to "almost full" slots (1-2 remaining).
    - **Danger (Red):** Used for error validation and unavailable/full slots.
- **Neutral Palette:** Utilizes an off-white background (`page-bg`) to reduce screen glare, with high-contrast dark grays for primary typography to ensure WCAG AA compliance.

## Typography

This design system utilizes **Public Sans** for its institutional clarity and excellent legibility on mobile screens.

- **Weight Discipline:** Only two weights are permitted—**400 (Regular)** for all body text and labels, and **500 (Medium)** for headings and emphasis. This ensures a clean, non-aggressive hierarchy.
- **Casing:** Use **Sentence case** for all headings, buttons, and labels. Avoid ALL CAPS to maintain a friendly, conversational tone.
- **Scale:** The scale is tight, ranging from 12px to 24px, ensuring that information remains dense but readable on devices with a maximum content width of 600px.

## Layout & Spacing

The layout is **Mobile-First** with a **Fixed-Width** approach for larger screens.

- **Grid Strategy:** For desktop viewing, the main content area is capped at **600px** and centered. This mimics the mobile experience, ensuring consistency in form layouts and button placements.
- **Spacing Rhythm:** A vertical rhythm of **24px** separates major sections, while internal card elements use **16px** padding.
- **Touch Targets:** All interactive elements, specifically the time slot grid and navigation buttons, must maintain a minimum target of **40px** to accommodate diverse physical abilities.
- **Breakpoints:**
  - **Mobile (<480px):** Full-width containers with 16px side margins.
  - **Tablet/Desktop (>480px):** Content containers fixed at 480px to 600px, horizontally centered.

## Elevation & Depth

To maintain a "Clinical" feel, the system avoids heavy drop shadows and complex blurs. Hierarchy is established through:

- **Tonal Layering:** The primary background uses `page-bg` (#F9F9F9), while active content areas (Cards, Forms) use `surface` (#FFFFFF).
- **Low-Contrast Outlines:** 1px solid borders in `border` (#E0E0E0) define the boundaries of cards and input fields.
- **Focused Elevation:** Only the primary "Call to Action" buttons may use a very subtle, diffused shadow to indicate clickability. Otherwise, depth is conveyed through color fills (e.g., `primary-light` for selected slots).

## Shapes

The shape language balances modern software aesthetics with professional restraint.

- **Input & Buttons:** Use a **0.5rem (8px)** corner radius (`rounded-md`). This provides a soft, approachable feel while maintaining a structured look.
- **Cards & Containers:** Use a **1rem (16px)** corner radius (`rounded-lg`) for larger containers like doctor profiles and booking summaries to visually group related information.
- **Avatars:** Doctor photos and initials should always be **Circular (Full rounded)** to provide a humanizing, friendly counterpoint to the rectangular grid.

## Components

### Buttons
- **Primary:** Full-width, `primary` background, white text. State transitions include a 10% darken on hover/press.
- **Secondary:** Transparent background with `primary` border and text, or `secondary` (blue) for links.
- **Loading State:** Buttons must display a "Memproses..." label and be disabled during form submission.

### Input Fields
- **Structure:** Label (13px) positioned above the field. 1px border.
- **Authentication:** Password fields must include a visibility toggle (eye icon).
- **Validation:** Error messages appear in `danger` (#A32D2D) directly below the field.

### Stepper (Mobile Optimized)
- Instead of a full horizontal list, use a **Progress Bar** at the top of the booking flow.
- Text label: "Langkah X dari 5: [Nama Langkah]".

### Time Slot Grid
- **Available:** `success-light` background with `success` border.
- **Limited:** `warning` border with text label "Sisa 1-2".
- **Full:** `neutral-text-muted` background and text, disabled state.

### Cards (Doctor/Poli)
- White background, 1px border, 12px padding. 
- Layout: Avatar on the left, Name and Details in a vertical stack to the right. 
- Action: "Pilih" button aligned to the bottom right or full-width bottom.