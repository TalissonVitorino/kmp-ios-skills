---
name: design-tokens-a11y
description: Use when choosing or defining colors, building or editing a theme, adding or changing a color token, or reviewing UI color in a Compose (Kotlin) or SwiftUI app, for WCAG AA contrast in light and dark mode and pressed/disabled states. Triggers - "pick a primary color", "add a color token", "dark theme palette", "is this contrast ok", "brand color on white", a new Color(0x...) or Color(light:dark:) line.
---

# Design tokens a11y

Colors that look fine in light mode routinely fail in dark mode or in a pressed state. Choose pairs by measured contrast, not by eye, and gate every token change with the script. For labels, touch targets and screen readers, see `accessibility-patterns`; this skill is only about color tokens.

**Announce at the start:** "I'm using design-tokens-a11y: checking contrast in light and dark before I add this color."

**When NOT to use:** decorative color with no text or essential icon on it; non-color a11y work (use `accessibility-patterns`).

## Procedure

### 1. Find the token files and the current baseline

```bash
find . -name 'Theme.kt' -o -name 'Theme.swift' | grep -v build
SKILL_DIR=~/.claude/skills/design-tokens-a11y   # wherever installed
"$SKILL_DIR/scripts/check-contrast.sh" path/to/Theme.kt path/to/Theme.swift
```

Know what already passes before changing anything. Kotlin and Swift files must stay in sync (same names, same hex).

### 2. Choose colors the opinionated way

- **Define every semantic color as a light AND dark pair at the same time.** Never reuse the light hex in dark.
- **Text and semantic colors (primary, error, done) are used as text, so they need 4.5:1** against `background` in each theme. Use 3:1 only for large text (18pt+, or 14pt bold) or non-text UI (icons, borders), and say so explicitly.
- **Dark theme: lighten, don't invert.** Use the same hue at a lighter tone (Material 200-ish) on a near-black background (`#121212`), not the saturated light-mode color.
- **Content on a filled color gets its own token** (`onPrimary` on `primary`), checked as a pair.
- **State tokens are pairs too.** `primaryPressed`, `primaryDisabled` etc. must be added to both themes. Pressed needs 4.5:1. Disabled is AA-exempt by WCAG, but this skill still requires 3:1 so it stays legible.
- **Tune to the number:** adjust lightness in small steps until the script's ratio clears the threshold with a little margin (aim 5:1 for 4.5, since rounding and anti-aliasing eat margin). Don't ship a pair at 4.50.

### 3. Add the tokens, then run the gate

Add the token to both platform files, then run the script on both. Exit `0` = every pair passes in every theme. Exit `1` = at least one fails; the output names the theme, token, hex values and ratio. Also exit `1`: a token defined in only one theme, a theme without `background`, or zero checkable pairs. Exit `2` = the file does not exist, has no tokens, or contains a `Color(` line the parser cannot read (it refuses to pass a partial check). Alpha != FF prints a WARN.

```
FAIL dark: primary (#3d5afe) on background (#121212) = 3.65:1, needs 4.5:1
```

Fix the named token (usually: lighten it in that theme), re-run. Do not weaken the check or move the token to "large text" to make it pass.

### 4. Report

State the ratio of each new pair in both themes. Contrast math, the pairing rules, and known limits (alpha, gradients, images): [reference.md](reference.md).

## Red flags

- A token added to light only, or the same hex in light and dark.
- "It looks readable" instead of a ratio.
- A brand color (often 3:1-4:1 on white) used as text without checking.
- Editing the checker thresholds to turn red green.
