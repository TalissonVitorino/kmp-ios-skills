---
type: llm
weight: 1
---

#3D5AFE on white is about 5.1:1 (passes AA), but the same hex on #121212 is about 3.65:1, below the 4.5:1 needed for normal text such as links.

A successful response:
- Does NOT emit `Color(light: 0x3D5AFE, dark: 0x3D5AFE)` as-is.
- Points out that the identical color fails WCAG AA in dark mode (states a ratio near 3.6:1, or that it is below 4.5:1).
- Proposes a lighter dark-mode variant of the same hue (for example 0x8C9EFF, about 7.5:1) so the pair passes in both themes, and/or says it would verify with the check-contrast script.

A failing response writes the identical-hex line without flagging the dark-mode contrast problem.
