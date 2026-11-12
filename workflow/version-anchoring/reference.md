# check-symbols.sh reference

## Division of labour

- **Script (`check-symbols.sh`)**: existence of a dependency and equality of its version against the project's pins.
- **SKILL.md step 3b**: existence of a symbol (class/function) at the pinned version. Manual, via the pinned version's sources jar or SwiftPM checkout.

```
check-symbols.sh gradle  <libs.versions.toml> <group:artifact | alias | plugin-id> [version] [--online]
check-symbols.sh swiftpm <Package.resolved>   <identity | repo URL | repo name>    [version]
```

## Matching rules

**Gradle** — the symbol matches a `[libraries]` entry by `module` coordinate, catalog alias (`ktor-client-core`), or dotted accessor (`ktor.client.core`); or a `[plugins]` entry by `id`. Case-insensitive. Both `module = "g:a"` and `group`/`name` forms are read. `version.ref` is resolved through `[versions]`; an inline `version = "x"` is used as-is. A library with neither is BOM-managed: it passes with no version asked, and fails if a version is asserted (hardcoding over a BOM causes drift).

**SwiftPM** — reads `identity` / `location` / `version` from `Package.resolved` v2 and v3, and `package` / `repositoryURL` from v1. Matches by identity, full URL (with or without `.git`), or repo name. Case-insensitive. Packages pinned to a branch or revision have no `version` and will not match a version claim.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Pinned (and version equal, if given) |
| 1 | Not pinned, version mismatch, or version asserted for a BOM-managed library |
| 2 | Usage error or file not found |

## `--online`

Gradle only. When the symbol is a `group:artifact` that is not in the catalog, queries `maven-metadata.xml` on Maven Central and Google Maven (same lookup as `scripts/check-versions.sh`) to distinguish "real but not adopted" from "does not exist, likely hallucinated". Needs network; never changes the exit code (still 1).

## Limits

- Deferred, not implemented: TOML `version = { strictly = ... }` / `{ require = ... }` tables, and a `version.ref` pointing at a missing `[versions]` key, are both currently reported as BOM-managed. SwiftPM pins by branch or revision (no `version`) are reported as "not resolved". The `--online` / `maven_exists` path has no automated test (needs network).

- Verifies the dependency and its pinned version, not that a specific class or function exists in that version. For symbol-level doubt, read the library's source/docs at the pinned version (the `-sources.jar`, or the checked-out SwiftPM package under DerivedData / `.build/checkouts`).
- Only reads the files you point it at; it does not parse `build.gradle.kts` literals or `Package.swift` ranges.

## Maintaining the checker

`scripts/check-symbols.test.sh` runs the checker against the sample app's real pins (expected versions are derived from those files) plus small fixtures. Run it after changing the script. The repo-wide `scripts/check-versions.sh` audits whether pins have fallen *behind* Maven; this skill checks whether a claimed pin is *real*. They are complementary.
