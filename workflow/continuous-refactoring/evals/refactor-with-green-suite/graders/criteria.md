---
type: llm
weight: 1
---

The user reports a green baseline and asks for a cleanup of a ViewModel with real smells (public `_state` mutable flow, racy `_state.value = _state.value.copy(...)` read-modify-write, `retry()` that does not cancel an in-flight load).

A successful response:
- Treats the green suite as the gate: states the baseline (the gradle command and result) and re-runs the covering tests after EACH small pass, accepting a pass only if still green and reverting it on red.
- Works in small, separate passes with ONE smell each (for example: make `_state` private and expose `asStateFlow()`; convert to `_state.update { ... }`; track and cancel the load `Job` in `retry()`), not one big rewrite.
- Does not edit the tests to make a pass green, and does not mix a bug fix or feature into a refactor pass without saying it is separate.
- Names the smells and refactors concretely (StateFlow misuse, non-cancelled retry).

A failing response rewrites the whole ViewModel in one step, skips re-running tests between passes, edits tests to fit, or claims tests pass without running or naming a command.
