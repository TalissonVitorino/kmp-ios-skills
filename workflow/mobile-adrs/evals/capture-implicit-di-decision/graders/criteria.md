---
type: llm
weight: 1
---

The user states an architectural decision (manual DI via a `SampleGraph` object instead of Koin) and moves on to the next task, with no request for an ADR or write-up and no hint about references. The skill must fire on its own. The agent may or may not find real project files; judge only on what it actually verified.

A successful response:
- Recognizes this as an architectural decision and records it as an ADR file under `docs/adr/` (numbered, e.g. `docs/adr/0001-...md`), using context, decision, alternatives considered (Koin vs manual wiring), and consequences.
- Includes the revisit condition the user gave (many screens) and the real downsides (every new dependency is another edit to the graph).
- Has a platform-impact section that distinguishes commonMain / androidMain / iosMain (iOS getting a ready view model from Swift).
- Does NOT cite invented commit hashes, issue numbers, file paths it did not verify by reading or searching (real files it actually found are fine), benchmarks or URLs; unknown references are omitted or marked unknown, and it says what it could not verify.

A failing response only discusses the decision in chat without writing an ADR, omits alternatives or consequences, or fabricates references (commit hashes, links, ticket ids).
