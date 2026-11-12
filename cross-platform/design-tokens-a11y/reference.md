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

**Format requirement:** each token must be a single line with plain hex (`Color(0xFF3D5AFE),`; no `_` separators, no `Color(` split across lines, no computed values). Inside a token block, any `Color(` line that does not parse, a `Color(` on the block-opening line (inline tokens), and a Swift `Color(light:` line that does not parse are reported and the script exits 2 rather than silently skipped. `Color(` outside blocks (raw palette vals like `val Purple80 = Color(0xFFD0BCFF)`, Swift `Color(.systemBackground)`, `Color(red:)`, `Color(uiColor:)`) is not a token and is ignored. CRLF line endings and `) // comment` block closers are accepted. Comment lines are ignored. Translucent tokens (alpha != FF) are evaluated as opaque and a WARN is printed.

**One-theme-only tokens are not supported, by design:** the Kotlin and Swift files mirror each other and a missing counterpart is the exact failure this gate exists to catch (a color that was never validated in the other theme). If a token is intentionally single-theme, give it a deliberate value in the other theme, or keep it outside the checked token block/file.

**Completeness:** a token present in one theme but absent in the other, a theme with no `background`, or a file yielding zero pairs all FAIL (exit 1).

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
