# Rubric & Heuristic Signals

Reference for `heuristic-review`. Load when evaluating a screen.

## The 1–5 scale (anchored — a score means the same thing every time)

| Score | Meaning |
|-------|---------|
| **5 — Exemplary** | Fully satisfied, including edge and error states. Nothing meaningful to add. |
| **4 — Good** | Satisfied. Only minor refinements left. |
| **3 — Fair** | Basics covered, but visible gaps a user would hit. |
| **2 — Poor** | Clear, recurring failure. Handling is missing or broken. |
| **1 — Critical** | Violated to the point of blocking or misleading the user. Untreated. |
| **N/O** | Not observable from the given inputs, **or** only real-user testing can settle it. Never a guessed number. |

## The 10 heuristics — what to look for (observable signals)

Signals are framework-agnostic: they describe the *behavior*, not a specific API.

1. **Visibility of system status** — feedback on every action; loading/progress for async work; where-am-I cues (selected tab, "step 2 of 3"). *Red flags:* tap with no response, async work with no spinner/skeleton, no confirmation after submit.
2. **Match between system and the real world** — labels, icons and order in the user's language and mental model. *Red flags:* internal jargon, raw codes/enums shown to users, unnatural ordering.
3. **User control and freedom** — undo, cancel, back, clear exit from unwanted states; no dead-ends. *Red flags:* destructive action with no undo/confirm, modal with no escape, irreversible step.
4. **Consistency and standards** — same wording/components/placement across screens; follows platform conventions (Material / HIG / web). *Red flags:* one action named two ways, buttons that shift style or position, ignoring platform norms.
5. **Error prevention** — constrain input, validate before submit, disable invalid actions, confirm the dangerous ones. *Red flags:* free text where a picker fits, submit enabled on an invalid form, destructive action with no guard.
6. **Recognition rather than recall** — options, labels and prior input are visible; don't make the user remember across screens. *Red flags:* hidden actions, icon-only buttons with no label, re-entering data the app already has.
7. **Flexibility and efficiency of use** — sensible defaults, shortcuts/accelerators for frequent tasks, some personalization. *Red flags:* no defaults, no fast path for repeat/power users, repetitive manual steps.
8. **Aesthetic and minimalist design** — only task-relevant content; clear hierarchy; signal over noise. *Red flags:* competing primary CTAs, dense clutter, decoration that distracts from the task.
9. **Help users recognize, diagnose, recover from errors** — plain-language message, states the cause and a way out, shown inline near the cause, with a recovery action. *Red flags:* raw/technical error text, error with no next step, generic "something went wrong".
10. **Help and documentation** — discoverable, task-focused help where it's needed: empty states, first-run hints, tooltips for complex controls. *Red flags:* blank empty states, no guidance on a complex flow, help buried where nobody looks.

## Worked example (one end-to-end pass)

**Input:** a Jetpack Compose `LoginScreen.kt` — email + password fields and an "Entrar" button that calls `viewModel.login()`. No loading indicator; on failure it sets `errorText = "error"`; the button is always enabled.

**1. Summary table (abbreviated):**

| # | Heuristic | Score | Evidence |
|---|-----------|-------|----------|
| 1 | Visibility of system status | 2 | `login()` is async but the button shows no loading/disabled state (`LoginScreen.kt`) |
| 5 | Error prevention | 2 | "Entrar" is enabled with blank fields; no validation before submit |
| 9 | Recognize/recover from errors | 1 | On failure `errorText = "error"` — no cause, no recovery action |
| 4 | Consistency and standards | 4 | Standard Material button + fields, consistent with the app |
| 10 | Help and documentation | N/O | Empty/first-run state not present in this file |

**2. Findings (worst → best):**

- **#9 (1)** — shows the literal string `"error"`. *Fix:* map failures to a plain message with an action — e.g. "E-mail ou senha inválidos." + "Tentar de novo" / "Esqueci a senha" — rendered inline under the fields.
- **#1 (2)** — no feedback while `login()` runs. *Fix:* expose an `isLoading` state; while true, disable the button and show a `CircularProgressIndicator`.
- **#5 (2)** — submit always enabled. *Fix:* enable "Entrar" only when email/password are non-empty and the email matches a basic pattern.

**3. Quick read:** weakest are Error recovery (9), System status (1), Error prevention (5) — all feedback/safety, not layout.

**4. Needs real users:** whether the error copy actually unblocks people, and whether the flow length feels right — not answerable by inspection.

## Same signals, other stacks (don't rewrite the example — map it)

- **SwiftUI** — loading = disable button + `ProgressView`, driven by an `@Published`/`@State isLoading`; error = map the failure to a user-facing `String` shown near the field.
- **React / web** — loading = disabled button + spinner from state; error = inline validation message tied to the input, never a raw exception or `alert`.
- **Flutter** — loading = `ValueListenable`/state toggling a `CircularProgressIndicator`; error = `errorText` on the field, not a bare `SnackBar("error")`.
