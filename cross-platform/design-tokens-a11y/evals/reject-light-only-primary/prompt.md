---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our SwiftUI app has a dark background `0x121212` in dark mode and white in light mode. Add a new `link` color token to `Theme.swift` using our brand blue `0x3D5AFE`, used for tappable text links. I want it identical in light and dark so it stays on-brand. Give me the line to add.

Existing tokens for reference:

```swift
static let background = Color(light: 0xFFFFFF, dark: 0x121212)
static let onBackground = Color(light: 0x1B1B1F, dark: 0xE6E1E5)
```
