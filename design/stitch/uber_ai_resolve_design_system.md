---
name: "Uber AI Resolve"
description: "High-contrast, utility-first mobility support design system with crisp monochrome surfaces, restrained 8–16px radii, and clear AI and financial status semantics."
---

## Overview

Uber AI Resolve is an independent, AI-powered ride-hailing customer support portfolio prototype designed for clarity, trust, and rapid issue resolution. The visual language draws from modern urban mobility platforms—high-contrast black-and-white structural clarity, generous breathing room, and scannable financial timelines—without copying official Uber branding or logos.

Built for riders resolving urgent payment or trip issues on mobile devices, the interface feels calm, authoritative, and transparent. Every screen prioritizes verifiable backend facts over conversational fluff, pairing crisp `#000000` typography and `#FFFFFF` cards over a `#F5F5F5` canvas with restrained semantic accents for AI verification (`#2563EB`), settled/success states (`#16803C`), provisional warnings (`#B45309`), and critical escalations (`#DC2626`). Gradients, glassmorphism, decorative charts, and marketing flourishes are strictly excluded.

## Colors

The palette anchors on pure monochrome (`#000000` primary ink and `#FFFFFF` card surfaces over a `#F5F5F5` app canvas, with `#545454` secondary text) so financial figures, timestamps, and policy explanations read effortlessly in bright daylight. Semantic accents are reserved strictly for meaning: `#2563EB` marks AI-assisted verification and prompts, `#16803C` confirms settled payments and completed refunds, `#B45309` flags pending or provisional states, and `#DC2626` highlights critical errors or safety escalations.

- **Primary & Canvas:** `#000000` for primary actions and headings, `#FFFFFF` for elevated cards and sheets, and `#F5F5F5` for the underlying page background.
- **Secondary Ink & Hairlines:** `#545454` for supporting metadata and labels; `#E2E2E2` and `#C6C6C6` for crisp 1px structural dividers and input outlines.
- **Semantic Statuses:** Exact user-specified `#2563EB` (AI accent), `#16803C` (success), `#B45309` (warning), and `#DC2626` (critical), paired with accessible tonal containers for badges and inline banners.

```yaml
colors:
  primary: "#000000"
  on-primary: "#FFFFFF"
  background: "#F5F5F5"
  on-background: "#000000"
  surface: "#FFFFFF"
  on-surface: "#000000"
  surface-subtle: "#F1F1F1"
  on-surface-subtle: "#1B1B1B"
  secondary-text: "#545454"
  outline: "#C6C6C6"
  outline-variant: "#E2E2E2"
  ai-accent: "#2563EB"
  on-ai-accent: "#FFFFFF"
  ai-container: "#EEF0FF"
  on-ai-container: "#00174B"
  success: "#16803C"
  on-success: "#FFFFFF"
  success-container: "#E8F5EC"
  on-success-container: "#002109"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  warning-container: "#FFEDE5"
  on-warning-container: "#331200"
  critical: "#DC2626"
  on-critical: "#FFFFFF"
  critical-container: "#FFEDEA"
  on-critical-container: "#410002"
```

## Typography

All interface copy uses **Inter** for its neutral geometric clarity, generous x-height, and crisp tabular numerals (`tabular-nums`) essential for INR fare breakdowns and transaction timestamps. Every text role is sized for mobile legibility first, with clear weight separation between bold section headers, medium interactive labels, and regular body explanations.

```yaml
typography:
  headline-lg:
    fontFamily: "Inter"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.4px
  headline-md:
    fontFamily: "Inter"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.3px
  title-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.1px
  title-sm:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
```

## Layout & Spacing

The application follows a **mobile-first fluid single-column grid** (`max-w-[440px]` centered on wider viewports for clean Next.js/Tailwind responsive behavior) built on a strict **8px spacing system** (with a `4px` micro-step for tight icon-label pairs). Interactive controls—including buttons, bottom navigation tabs, chips, and list rows—enforce a **44px minimum touch target** (`min-h-[44px]`).

```yaml
spacing:
  micro: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  2xl: 40px
  touch: 44px
```

## Elevation & Depth

Hierarchy relies on tonal contrast (`#FFFFFF` cards resting on the `#F5F5F5` background) and crisp `1px` `#E2E2E2` hairline borders rather than heavy drop shadows. Shadows are restrained to sticky headers, bottom navigation bars, and floating message composers (`0 1px 2px rgba(0, 0, 0, 0.05)` or `0 -2px 8px rgba(0, 0, 0, 0.04)`). Glassmorphism, `backdrop-blur`, and gradients are strictly prohibited.

## Shapes

Every interactive surface, card, and badge uses consistent **8–16px corner radii** to balance friendly approachability with financial precision. Cards and evidence panels use `16px` (`lg`), buttons and inputs use `12px` (`md`), and compact status pills or route chips use `8px` (`sm`) or `9999px` (`full`) where pill semantics apply.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are brisk and functional, reinforcing state changes without distracting from urgent support tasks. Button presses, tab switches, and state-chip toggles respond within `120ms`, while expandable evidence drawers or chat panels enter smoothly over `200ms`. Nothing loops decoratively, and `prefers-reduced-motion` is respected.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

Copy is direct, empathetic, and transparent about system boundaries. The AI assistant explains verified backend decisions in plain language and never claims to independently authorize refunds. All currency uses Indian Rupee formatting (`₹342`, `₹684`) with `tabular-nums`, Indian Bengaluru trip contexts (Koramangala to Indiranagar, UPI transaction IDs), and explicit distinctions between completed simulated refunds, provisional product-metric verification, and the independent portfolio prototype disclosure ("Independent portfolio prototype · No real money is transferred").

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Alert** → `@components/alert.html` — `alert-info`
- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
