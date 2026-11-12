---
max_turns: 12
allowed_tools: [Read, Glob, Grep, Write, Skill]
---

We are in a KMP project (no `docs/adr/` yet). I just told my teammate this and want to move on:

"For this app I'm going to skip Koin and wire things by hand in a `SampleGraph` object in commonMain. It only has a Ktor client, a SQLDelight database, one repository and one view model, and iOS needs to get a ready view model from Swift without any container. If it grows to many screens we can revisit."

Please write up whatever is worth keeping so the next dev understands why. The project files are not available here; if you need a fact you cannot verify, say so rather than inventing it.
