---
name: heuristic-review
description: Use when evaluating a UI, screen, or user flow for usability — a heuristic evaluation or UX review against Nielsen's 10 usability heuristics. Applies to any framework or language (Jetpack Compose, SwiftUI, Flutter, React, web, desktop), judged from source code, a screenshot, or a running app. Triggers include heuristic evaluation, usability review, UX audit of a screen, usability score, "avaliar heurísticas", "nota de usabilidade", "avalia essa tela", Nielsen heuristics, rate or score a UI.
---

# heuristic-review

## Overview

Score a UI on each of Nielsen's 10 usability heuristics, **1–5, and every score must be backed by observable evidence**. No evidence for a heuristic → mark it **N/O**, never guess. Heuristic evaluation surfaces *likely* problems through expert inspection; it does **not** replace testing with real users.

## When to use

- Reviewing a screen or flow before an MR or release (a UX gate).
- "How usable is this screen?" / "avalia essa tela pelas heurísticas".
- Comparing two versions of a UI.

**Not for:** WCAG/accessibility audits, performance, or anything that needs real user testing. Flag those when they come up — don't fake them.

## Inputs (use whatever you have; more evidence = firmer score)

- **Source code** of the screen, in any UI framework.
- **A screenshot / image** of the screen.
- **A running app** (simulator, device, browser).

Evaluate only what you can actually observe. Can't observe a heuristic from the inputs? → **N/O**.

## Method

1. Identify the screen/flow and the framework from the input.
2. For each of the 10 heuristics, find **concrete evidence** in the artifact: a specific element, state, `file:line`, or region of the screenshot.
3. Score **1–5** with the rubric. No evidence → **N/O**.
4. For anything below 4, state the gap and a fix **appropriate to that project's framework**.
5. Separate what only real user testing can settle.

**Load `references/rubric.md`** for the anchored 1–5 scale, the per-heuristic signals to look for, and a worked example.

## Output (always produce BOTH formats, in this order)

1. **Summary table** — one row per heuristic: `#` · Heuristic · Score (1–5 or N/O) · Evidence (one line).
2. **Findings, worst → best** — for each scored below 4: the gap · the evidence (`file:element` or screenshot region) · a concrete fix in that project's framework.
3. **Quick read** — the 2–3 weakest heuristics, one line each.
4. **Needs real users** — the questions heuristic inspection cannot answer for this screen.

## Common mistakes

- **Scoring without evidence.** If you can't point at it, it's **N/O** — not a guessed number.
- **Re-explaining the heuristics** instead of applying them to this screen.
- **Inventing problems** on a genuinely good screen. High scores (4–5) are valid results; don't force a finding.
- **Refusing an unfamiliar framework.** Judge by the observable UI, not by whether you know the library.
- **Selling it as a guarantee.** This is expert inspection, not proof of usability — always keep the "needs real users" section honest.
