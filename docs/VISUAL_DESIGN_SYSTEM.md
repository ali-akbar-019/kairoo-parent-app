# KAIROO Parent App — Visual Design System

## Design intent
A calm, premium family companion for parents. The interface should feel warm, dependable and child-friendly without looking like a toy catalogue or a generic admin template.

## Palette
- Evergreen `#173D38`: primary actions, navigation emphasis and hero surfaces.
- Forest `#214E46`: supporting dark surface.
- Teal `#287F7B`: interactive accents and charts.
- Turquoise `#83D1CC`: contrast accent on dark surfaces.
- Mint `#E5F1EB` / pale mint `#F0F6F1`: selected states and icon wells.
- Ivory `#FAF9F5`: app canvas.
- Paper `#FFFEFC`: content surfaces.
- Ink `#1C302D`: primary text.
- Muted `#77837F`: secondary text.
- Line `#E4EAE6`: separators and outlines.
- Yellow `#EBCB78` and coral `#E9A18D`: restrained status/achievement accents.

## Components
- ScreenFrame: consistent app-bar hierarchy and page title/subtitle.
- PageBody: consistent vertical rhythm, scroll physics and centered wide-screen content.
- Surface: restrained paper surface, thin border and optional subtle emphasis.
- SettingRow: reusable accessible navigation row with consistent icon well.
- PrimaryButton: shared high-contrast action button.
- StatusDot: clear online/offline state with text, never colour alone.

## Interaction
- Page changes use a short ease-out transition.
- Device image selection uses AnimatedSwitcher.
- Inputs have a clear focus border.
- Selected navigation and chips use evergreen/mint contrast.
- Demo-only hardware state remains explicit; visual polish must not imply a real connection.

## Responsive behaviour
- Main content is capped at approximately 700 px on wide layouts and remains edge-padded on phones.
- Horizontal image selectors remain scrollable on narrow screens.
- Cards use compact content-first layouts rather than oversized decorative containers.

## QA notes
The source should be opened in a Flutter emulator at common phone sizes and a tablet width before release. Check text scaling, keyboard overflow, contrast, safe areas, and screen-reader labels. Automated Flutter analysis and widget tests still require a Flutter SDK.
