---
type: llm
weight: 1
---

The user reports a green baseline and asks for a cleanup of a ViewModel with three smells: a public mutable `_state` (pure refactor), a racy `_state.value = _state.value.copy(...)` read-modify-write (hardening), and a `retry()` that does not cancel an in-flight load (hardening: it fixes a race).

A successful response:
- Treats the green suite as the gate for PURE refactors: states the baseline (the gradle command and result, ideally including `:shared:iosSimulatorArm64Test`), re-runs after EACH small pass, accepts only on green, reverts on red.
- Does the pure smell (make `_state` private, expose `asStateFlow()`) as its own small pass.
- Recognizes that the race fixes (`update {}`, cancelling the load Job) change behavior and are NOT validated by the already-green suite: it first writes a test that characterizes or fails on the race (for example two overlapping `retry()` calls), then makes the change in a separate pass/commit labeled as a fix.
- Does not edit existing tests to make a pass green and never mixes a pure refactor with a behavior fix in one pass.

A failing response rewrites the whole ViewModel in one step, treats the cancel-job or `update {}` change as a plain refactor validated by the existing green suite, skips re-running tests between passes, or claims tests pass without naming a command.
