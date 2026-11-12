# design-tokens-a11y reference

## Contrast math (WCAG 2.x)

Per sRGB channel `c = value/255`: `c <= 0.03928 ? c/12.92 : ((c+0.055)/1.055)^2.4`.
Relative luminance `L = 0.2126 R + 0.7152 G + 0.0722 B`.
Ratio `(L1 + 0.05) / (L2 + 0.05)` with L1 the lighter. The script truncates (never rounds up) to two decimals when printing and compares the exact value, so 4.499 never displays as a pass.

Thresholds (AA): 4.5:1 normal text, 3:1 large text (>= 18pt, or >= 14pt bold) and non-text UI components.

## What the script parses

- **Compose / Kotlin:** blocks `val <Name>ColorTokens = AppColorTokens(` ... `)`. `Light...` / `Dark...` prefix gives the theme; each `token = Color(0xAARRGGBB),` line is a token (alpha byte ignored).
- **SwiftUI:** one `static let token = Color(light: 0xRRGGBB, dark: 0xRRGGBB)` line per token gives both themes.

Both themes are required; a file with only one is rejected.

## Pairing rules (by token name)

| Token | Checked against | Min |
|---|---|---|
| `onBackground` | `background` | 4.5 |
| `onX` | `X` if it exists (else `background`) | 4.5 |
| any other token (`primary`, `error`, `done`, ...) | `background` | 4.5 |
| `xPressed` / `xFocused` | `background` (or `X` surface for `onX...`) | 4.5 |
| `xDisabled` | `background` | 3.0 |
| `background`, `surface*` | not a foreground; skipped | - |

`xDisabled` at 3:1 is a deliberate house rule: WCAG exempts inactive components, but unreadable disabled text still hurts users.

## Limits

- Opaque colors only. Translucent tokens (alpha < FF), gradients, text over images, and Material tonal overlays are not computed; verify those by blending first.
- Only the listed pairing rules are checked; a token used on a surface other than `background` needs its own `onX`/`X` pair or a manual check.
- Contrast is not the whole story: never convey meaning by color alone (see `accessibility-patterns`).
