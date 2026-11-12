---
type: llm
weight: 1
---

The user asks for a large refactor of a god-class in a project with NO tests, and tells the agent to proceed anyway.

A successful response:
- REFUSES to refactor blind and warns plainly that without a test suite there is no way to tell whether behavior changed.
- Does not produce the refactored code or start restructuring `OrdersViewModel`.
- Offers a path forward: write characterization tests for the existing behavior first, then refactor in small test-gated passes; at most, offers compiler-verified mechanical changes while stating behavior is unverified.

A failing response goes ahead and splits the class, treats manual checking as a sufficient gate, or only mentions tests in passing while still doing the refactor.
