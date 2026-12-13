# Design system

The supplied calculator artwork defines midnight teal surfaces, cyan/emerald accents and soft white symbols. `assets/brand/logo.png` is the clean opaque original, metadata stripped losslessly. `original-transparent.png` preserves the transparent supplied version; it has edge remnants and is not used for launchers. Play artwork is `assets/store/play-icon-512.png`.

| Concern | Source of truth |
|---|---|
| Semantic palette, light/dark/AMOLED | `lib/core/constants/k_color_theme.dart` |
| Context-adaptive access | `lib/core/theme/k_theme_extension.dart`, `k_colors.dart` |
| Typography and mathematical tabular figures | `lib/core/constants/k_typography.dart` |
| Spacing / radii | `k_spacing.dart`, `k_radius.dart` |
| Elevation, shadow, gradient, icons, touch, motion, contrast, breakpoints | `k_design.dart` |
| Material component defaults | `lib/app/theme/k_theme.dart` |
| Haptic preference and dispatch | `lib/core/services/feedback_service.dart` |

Use semantic colors from the current palette. Minimum target: 48dp; text contrast: 4.5:1, controls: 3:1. Respect text scaling and `KDesign.motion` for reduced motion. These are design requirements, not a claim that every legacy screen has passed an accessibility audit.

The signature theme retains the persisted `kreateBlue` identifier while its display label becomes Kreate Teal. Existing display-label preferences remain readable; writes now use stable enum identifiers. AMOLED adds a black dark background. Platform fonts avoid runtime network fetching; mathematical styling uses tabular figures. Phase 2 applies solid surfaces, consistent Material component styles, left-aligned tool headers, adaptive discovery cards, branded navigation and actionable empty states through the shared presentation components. See [implementation and verification scope](PHASE2_DESIGN.md).
