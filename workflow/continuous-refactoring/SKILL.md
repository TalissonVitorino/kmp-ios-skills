---
name: continuous-refactoring
description: Use when you are about to refactor, clean up, extract, rename, simplify or "tidy" code in a Kotlin Multiplatform, Compose or SwiftUI project, or when a mobile code smell shows up mid-implementation - a ViewModel growing past one screen's job, a composable taking an unstable List/lambda parameter, a LazyColumn without keys, state read too high in Compose, a SwiftUI body with side effects or force-unwraps, an expect/actual leaking platform detail into commonMain, a blocking call on the main thread, a retry/refresh that does not cancel the in-flight job. Runs small, interleaved refactor passes gated by the project's own test suite - green before, green after each pass, revert on red - and REFUSES to refactor when the project has no tests. Triggers - "refactor this", "clean this up", "this ViewModel is too big", "extract this", "simplify", "tech debt", "code smell", "unnecessary recomposition".
---

# Continuous refactoring

A refactor changes structure, never behavior. The only evidence that behavior did not change is a test suite that was green before and is green after. This skill has no script of its own: **the gate is the project's tests.**

**Announce at the start:** "I'm using continuous-refactoring: small passes, gated by the test suite."

**When NOT to use:** adding a feature or fixing a bug (use test-driven-development / systematic-debugging; refactor afterwards, in separate passes), and renames or moves that the IDE or compiler fully verifies and that touch no logic.

## The rule

> **No refactor is accepted unless the suite is green.** No suite, no refactor.

## Step 0 - Is there a gate? (refuse if not)

Before touching code, find the project's tests and run them.

| Stack | Find | Run (examples; use the project's real task names) |
|---|---|---|
| KMP shared | `src/commonTest`, `androidUnitTest`, `iosTest` | `./gradlew :shared:testDebugUnitTest` |
| Android app | `src/test`, Compose UI tests with Robolectric | `./gradlew :androidApp:testDebugUnitTest` |
| iOS | a test target (XCTest, Swift Testing) in the `.xcodeproj` | `xcodebuild test -project X.xcodeproj -scheme X -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'` |

For iOS, the destination needs a concrete simulator (a name plus an OS, or an `id=`); `OS=latest` may not resolve. List what is installed with `xcrun simctl list devices available`.

Run the whole suite once and read the result:

| Situation | Do |
|---|---|
| **No test directories / test targets, or the suite has zero tests** | **STOP. Refuse and warn.** Say: "This project has no tests, so I cannot tell whether a refactor changes behavior. I won't refactor blind." Offer, in this order: (1) write characterization tests for the code in question first (pin what it does today, with test-driven-development discipline), then come back; (2) if the user explicitly insists, limit the work to changes the compiler fully verifies (rename, move, delete unused code) and say plainly that behavior is unverified. Never "just clean it up". |
| Suite exists but **red** | Do not refactor. A red baseline hides regressions. Fix or quarantine the failure first (systematic-debugging), then restart. |
| Suite exists but **cannot run here** (no simulator, no network) | Say so and stop; do not substitute a compile check for tests. |
| Suite exists and is **green** | Record the baseline (command, tests executed, 0 failures). Continue. |
| Suite is green but **does not cover the code you want to change** | That code is untested: add a characterization test first, or leave it alone. Green elsewhere proves nothing about it. |

## Step 1 - Pick ONE smell

Name the smell and the safe refactor from [references/mobile-smells.md](references/mobile-smells.md). One smell per pass. If you cannot name it from the catalog, you are probably about to make a taste change; skip it.

## Step 2 - One small pass

A pass is **one behavior-preserving transformation** with a bounded blast radius:

- one smell, one mechanical move (extract, inline, add a `key`, stabilize a parameter, hoist state, replace a force-unwrap);
- roughly one file, a handful of lines; if the diff outgrows what you can review at a glance, split it into more passes;
- **no test edits in the same pass.** If a test must change, the change was not a refactor (or it tests implementation detail; stop and discuss);
- no feature, no bug fix, no dependency bump riding along. Found a bug? Note it, finish the pass, fix it separately with a failing test first.

## Step 3 - Re-run the covering tests

"Covering tests" means the tests that exercise the code you touched:

- during the pass: the module's suite that owns the file (`:shared:testDebugUnitTest` for `shared/`, `:androidApp:testDebugUnitTest` for `androidApp/`, the iOS test target for Swift);
- after any pass that touches a cross-platform boundary (shared model/state, expect/actual, anything iOS or Android consumes): **every** suite, Android and iOS.

Read the actual output (tests executed, failures). Do not assume.

## Step 4 - Accept or revert

| Result | Do |
|---|---|
| Green, and the number of tests executed did not drop | **Accept.** Commit this pass alone (`refactor: <smell> in <file>`), then loop to step 1. |
| Any failure, a compile error, or fewer tests than baseline | **Revert the pass** (`git restore` the files, or `git checkout -- .` on a clean tree). Do not "fix forward" with test edits. Then either retry with a smaller step or drop that smell. |

Never stack a second pass on top of an unverified first one.

## Step 5 - Stop

Stop when the user's target is met, the catalog has nothing left on the touched code, or a pass was reverted twice (the code resists safe change; report why). Before declaring done, run the full suite on every platform once more and quote the result. If you cannot run a platform's suite, say that platform is unverified.

## Red flags - stop

- "The tests are slow / there are none, I'll just be careful." No tests means refuse (step 0).
- "I'll fix the test to match the new structure." That is a behavior or contract change, not a refactor.
- "I'll do three smells in one commit." One pass, one smell, one commit.
- "It compiles, so it is fine." Compiling is not a gate.
- "The suite was red but my change is unrelated." Red baseline means stop.
