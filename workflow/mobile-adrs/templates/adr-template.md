# ADR-NNNN: <short decision title>

- **Status:** Proposed | Accepted | Superseded by ADR-NNNN | Deprecated
- **Date:** YYYY-MM-DD (decision date if known, else `date +%F`)
- **Deciders:** <names from the conversation, or "unknown">
- **Supersedes:** ADR-NNNN (omit if none)

## Context

What forces led to this decision? The problem, constraints, and what the code looked like before. Facts only.

## Decision

One or two sentences, active voice: "We use X for Y."

## Alternatives considered

| Option | Why not (or why yes) |
|---|---|
| <chosen option> | Chosen: <reason> |
| <rejected option> | <concrete reason> |

## Consequences

- **Positive:** <what gets easier>
- **Negative / costs:** <what gets harder, what we accept>
- **Revisit when:** <condition that would reopen this decision>

## Platform impact

| Source set | Impact |
|---|---|
| `commonMain` | <what changes or "none"> |
| `androidMain` | <...> |
| `iosMain` / Xcode | <...> |
| Swift-facing surface | <what Swift sees via the ObjC export: names, suspend/Flow bridging, or "none"> |
| Build / toolchain | <Gradle, version catalog, Xcode settings, or "none"> |

## References

Only real artifacts verified in the repo. Delete lines you cannot verify.

- Files: `<path>`
- Commits: `<short hash> <subject>`
