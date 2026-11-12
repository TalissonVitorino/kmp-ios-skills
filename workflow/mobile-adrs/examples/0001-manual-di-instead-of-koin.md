# ADR-0001: Wire dependencies manually instead of using Koin

- **Status:** Accepted
- **Date:** 2026-11-12 (written date; the removal commit is 723b7c1)
- **Deciders:** unknown
- **Supersedes:** none

## Context

The sample app has one screen backed by one view model, one repository, a Ktor client and a SQLDelight database. Koin had been added to `:shared` (BOM plus `koin-core`) but nothing used it, and both native apps need a ready view model rather than the pieces to assemble.

## Decision

We build the object graph by hand in `SampleGraph.itemListViewModel(...)`, called by both the Android and iOS apps, and removed the Koin dependencies.

## Alternatives considered

| Option | Why not (or why yes) |
|---|---|
| Manual wiring in `SampleGraph` | Chosen: the graph is four objects; one function is easier to read and to call from Swift than a DI container. |
| Koin in commonMain | Not needed at this size; an unused dependency still has to be versioned, and Swift would need extra glue to resolve from the container. |

## Consequences

- **Positive:** no DI dependency to version; Swift calls a plain Kotlin function; tests build objects directly with hand-written fakes.
- **Negative / costs:** every new dependency is another edit to `SampleGraph`; no scoping or lifecycle handling.
- **Revisit when:** the graph grows to several screens or needs scoped lifetimes.

## Platform impact

| Source set | Impact |
|---|---|
| `commonMain` | `SampleGraph` object holds the wiring. |
| `androidMain` | Supplies a `DriverFactory` implementation and calls `SampleGraph`. |
| `iosMain` / Xcode | Supplies a `DriverFactory` implementation; Swift calls `SampleGraph`. |
| Swift-facing surface | Swift calls `SampleGraph.itemListViewModel(...)` directly; no container type is exported. |
| Build / toolchain | Koin entries removed from `sample-app/gradle/libs.versions.toml` and `sample-app/shared/build.gradle.kts`. |

## References

- Files: `sample-app/shared/src/commonMain/kotlin/dev/kmpskills/sample/di/SampleGraph.kt`
- Commits: `723b7c1 fix(sample): reproducible toolchain and Xcode project, drop unused Koin`
