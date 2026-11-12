---
name: continuous-refactoring
description: Use when about to refactor, clean up, extract, simplify or tidy code in a Kotlin Multiplatform, Compose or SwiftUI project, or when a mobile smell shows up mid-implementation - a god ViewModel, an unstable composable parameter, a LazyColumn without keys, state read too high, a SwiftUI body with side effects or force-unwraps, expect/actual leaking platform detail, a blocking call on the main thread, a retry that does not cancel the in-flight job. Gated by the project's own tests; refuses to refactor a project that has none.
---

# Continuous refactoring

A refactor changes structure, never behavior. The only evidence that behavior did not change is a test suite that was green before and is green after. This skill has no script of its own: **the gate is the project's tests.**

## Two kinds of change (tag every smell)

| Kind | What it is | Gate |
|---|---|---|
| **Pure refactor** | Structure only: extract, inline, rename, add a lazy `key`, delete dead code, split a view. Behavior is preserved. | The suite green before and after. A green suite that already covered the code is real evidence. |
| **Hardening (behavior-changing)** | Fixes a race, threading, cancellation, lifecycle or fallback problem (V2, V3, V4, V5, V6, C4, S2, S5...). It changes what the program does under some conditions. | A suite that was already green proves **nothing** here: it never exercised the race. First write a test that characterizes (or fails on) the current behavior, then make the change, in a **separate commit/pass** labeled as a fix. If you cannot write such a test, do not make the change; report it instead. |

Never mix the two in one pass. The catalog marks each smell **[pure]** or **[hardening]**; some smells have a pure first step and a hardening second step.

**Announce at the start:** "I'm using continuous-refactoring: small passes, gated by the test suite."

**When NOT to use:** adding a feature or fixing a bug (use test-driven-development / systematic-debugging; refactor afterwards, in separate passes), and renames or moves that the IDE or compiler fully verifies and that touch no logic.

## The rule

> **No refactor is accepted unless the suite is green.** No suite, no refactor.

## Step 0 - Is there a gate? (refuse if not)

Before touching code, find the project's tests and run them.

| Stack | Find | Run (examples; use the project's real task names) |
|---|---|---|
| KMP shared | `src/commonTest`, `androidUnitTest`, `iosTest` | `./gradlew :shared:testDebugUnitTest` (JVM/Android target) **and** `:shared:iosSimulatorArm64Test` (the same common tests on the iOS target; K1/K3 depend on it) |
| Android app | `src/test`, Compose UI tests with Robolectric | `./gradlew :androidApp:testDebugUnitTest` |
| iOS | a test target (XCTest, Swift Testing) in the `.xcodeproj` | `xcodebuild test -project X.xcodeproj -scheme X -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'` |

For iOS, the destination needs a concrete simulator (a name plus an OS, or an `id=`); `OS=latest` may not resolve. List what is installed with `xcrun simctl list devices available`.

Gradle can report `UP-TO-DATE`/`FROM-CACHE` and skip running tests, which looks green but executed nothing. For the baseline and the final run use `--rerun-tasks` (or `cleanTest`) and check the executed-test count.

Also require a **clean working tree** before the baseline and before every pass: commit or stash whatever is pending. Revert in step 4 depends on it.

Run the whole suite once and read the result:

| Situation | Do |
|---|---|
| **No test directories / test targets, or the suite has zero tests** | **STOP. Refuse and warn.** Say: "This project has no tests, so I cannot tell whether a refactor changes behavior. I won't refactor blind." Offer, in this order: (1) write characterization tests for the code in question first (pin what it does today, with test-driven-development discipline), then come back; (2) if the user explicitly insists, limit the work to changes the compiler fully verifies (rename, move, delete unused code) and say plainly that behavior is unverified. Never "just clean it up". |
| Suite exists but **red** | Do not refactor. A red baseline hides regressions. Fix or quarantine the failure first (systematic-debugging), then restart. |
| Suite exists but **cannot run here** (no simulator, no network) | Say so and stop; do not substitute a compile check for tests. |
| Suite exists and is **green** | Record the baseline (command, tests executed, 0 failures). Continue. |
| Suite is green but **does not cover the code you want to change** | That code is untested: add a characterization test first, or leave it alone. Green elsewhere proves nothing about it. |

The baseline for each later pass is the **last accepted green run**, not only the Step 0 run.

## Step 1 - Pick ONE smell

Name the smell, its kind (pure or hardening), and the safe change from [references/mobile-smells.md](references/mobile-smells.md). One smell per pass. If you cannot name it from the catalog, you are probably about to make a taste change; skip it.

## Step 2 - One small pass

A pass is **one behavior-preserving transformation** with a bounded blast radius:

- one smell, one mechanical move (for hardening: the characterizing test is its own pass first) (extract, inline, add a `key`, stabilize a parameter, hoist state, replace a force-unwrap);
- roughly one file, a handful of lines; if the diff outgrows what you can review at a glance, split it into more passes;
- **no test edits in the same pass.** If a test must change, the change was not a refactor (or it tests implementation detail; stop and discuss);
- no feature, no bug fix, no dependency bump riding along in a pure refactor. Found a bug or a hardening smell? Note it, finish the pass, then handle it as a hardening pass with a test first.

## Step 3 - Re-run the covering tests

"Covering tests" means the tests that exercise the code you touched:

- during the pass: the module's suite that owns the file (`:shared:testDebugUnitTest` for `shared/`, `:androidApp:testDebugUnitTest` for `androidApp/`, the iOS test target for Swift), with `--rerun-tasks` if Gradle might skip it;
- after any pass that touches a cross-platform boundary (shared model/state, expect/actual, anything iOS or Android consumes): **every** suite: `:shared:testDebugUnitTest`, `:shared:iosSimulatorArm64Test`, `:androidApp:testDebugUnitTest` and the Xcode tests.

Read the actual output (tests executed, failures). Do not assume.

## Step 4 - Accept or revert

| Result | Do |
|---|---|
| Green, and the number of tests executed did not drop | **Accept.** Commit this pass alone (`refactor: <smell> in <file>`) if the user permits commits; otherwise checkpoint with `git stash create`/a stash so the pass is separable. This run is the new baseline. Loop to step 1. |
| Any failure, a compile error, or fewer tests than baseline | **Revert the pass:** `git checkout -- . && git clean -fd <scope>` (the `clean` removes files an extraction created; restore alone leaves them untracked), or `git stash -u`. Scope `<scope>` to the directories you touched. Do not "fix forward" with test edits. Retry smaller or drop that smell. |

Never stack a second pass on top of an unverified first one.

## Step 5 - Stop

Stop when the user's target is met, the catalog has nothing left on the touched code, or a pass was reverted twice (the code resists safe change; report why). Before declaring done, run the full suite on every platform once more and quote the result. If you cannot run a platform's suite, say that platform is unverified.

## Red flags - stop

- "The tests are slow / there are none, I'll just be careful." No tests means refuse (step 0).
- "I'll fix the test to match the new structure." That is a behavior or contract change, not a refactor.
- "I'll do three smells in one commit." One pass, one smell, one commit.
- "It compiles, so it is fine." Compiling is not a gate.
- "The suite was red but my change is unrelated." Red baseline means stop.
