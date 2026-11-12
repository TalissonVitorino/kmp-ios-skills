---
name: version-anchoring
description: Use before writing or suggesting code that imports a third-party library, adds a dependency, bumps a version, or calls an API whose shape depends on a version — in a Kotlin Multiplatform, Android (Gradle) or iOS (SwiftPM) project. Reads the project's real pins (libs.versions.toml, Package.swift, Package.resolved), anchors every answer to them, and verifies the dependency and version exist with a script before emitting code, so an invented package, artifact or version never reaches the build (slopsquatting). Triggers - "add Ktor/Koin/Coil/SQLDelight/Alamofire...", "use library X", "upgrade to version Y", a new `implementation(...)` or `.package(url:...)` line, an import you cannot trace to the catalog, or any answer that quotes a version number from memory.
---

# Version anchoring

LLMs invent plausible package names and versions, and recall APIs from the wrong major version. Both break builds; the first can also pull in a malicious look-alike package (slopsquatting). The project's own pin files are the only ground truth, so read them first and check every claim against them.

**Announce at the start:** "I'm using version-anchoring: reading the pins before I write code."

**When NOT to use:** pure refactors that add no new dependency, import, or version-sensitive API call.

## Procedure

### 1. Read the pins (anchor)

Find and read what the project actually resolves. Do not answer from memory.

| Stack | Source of truth | Also check |
|---|---|---|
| Gradle / KMP | `gradle/libs.versions.toml` (`[versions]`, `[libraries]`, `[plugins]`) | `build.gradle.kts` for hardcoded coordinates that bypass the catalog |
| SwiftPM | `Package.resolved` (what is resolved), under `*.xcworkspace/xcshareddata/swiftpm/` or the repo root | `Package.swift` or the `.xcodeproj` for requested ranges |

```bash
find . -name libs.versions.toml -not -path '*/build/*'
find . -name Package.resolved -not -path '*/.build/*' -not -path '*/DerivedData/*'
```

### 2. Pin the context

Write down, in the conversation, the handful of pins relevant to the task (for example `ktor 3.6.1`, `kotlin 2.4.21`, `viewinspector 0.10.5`). Every later claim is relative to this list. If a BOM manages versions (Compose BOM, Koin BOM), the pin is the BOM's version, not the individual library's.

### 3. Verify before you emit

For each dependency and version your code will rely on, run the checker. Do not write the code until it exits 0. The script lives in this skill's directory; the file arguments are paths in the **project** you are working in.

```bash
SKILL_DIR=~/.claude/skills/version-anchoring   # wherever this skill is installed
"$SKILL_DIR/scripts/check-symbols.sh" gradle  gradle/libs.versions.toml io.ktor:ktor-client-core 3.6.1
"$SKILL_DIR/scripts/check-symbols.sh" gradle  gradle/libs.versions.toml ktor-client-core          # alias works; version optional
"$SKILL_DIR/scripts/check-symbols.sh" swiftpm path/to/Package.resolved  ViewInspector 0.10.5
```

Exit `0` means pinned and matching; non-zero means do not emit (codes and edge cases: [reference.md](reference.md)). The script proves the dependency and version are real. It does not prove a given class or function exists, which is step 3b.

### 3b. Verify the symbol exists in the pinned version

A real, pinned library can still lack the method you are about to call (wrong major version, invented overload). When you are unsure an API exists at the pinned version, read the pinned version's source before emitting the call:

- **Gradle:** find the `-sources.jar` in the cache, then search it.
  ```bash
  find ~/.gradle/caches/modules-2/files-2.1/io.ktor/ktor-client-core/3.6.1 -name '*-sources.jar'
  unzip -p <that-jar> '*.kt' | grep -n 'fun install'      # or unzip -l to list classes
  ```
  If no sources jar is cached, run `./gradlew dependencies` to confirm the resolved version, and fetch the sources or read the docs for exactly that version.
- **SwiftPM:** inspect `.build/checkouts/<package>/` (or the checkout under DerivedData `SourcePackages/checkouts/`), at the version in `Package.resolved`, and `grep` for the symbol.

If the symbol is not found in the pinned version's source, do **not** emit the call. Treat it as a probable hallucination, say so, and offer what the source does provide.

### 4. Handle a failure — never paper over it

| Result | Do |
|---|---|
| Not declared in the project | Do **not** emit code using it. Say it is not pinned. If the user wants it, verify it exists (`--online`, or the library's official docs/registry), then add it to the catalog / `Package.swift` as an explicit, reviewable change. |
| Version mismatch | Use the pinned version's API. If the task needs a newer one, propose the bump separately instead of silently writing code for a version the project does not have. |
| BOM-managed, you wanted a version | Drop the explicit version; the BOM decides. |
| Exists on Maven but not in project (`--online`) | The name is real, the dependency is just not adopted: ask before adding. |
| Not found anywhere (`--online`) | Treat the name as hallucinated; tell the user, suggest the real alternative. |

### 5. Emit, citing the anchor

State which pins the code assumes ("written against ktor 3.6.1 from `libs.versions.toml`"). Reference dependencies through the catalog accessors (`libs.ktor.client.core`), not literal coordinates.

## Red flags — stop and verify

- You are about to type a version number you did not just read from a file.
- An import's package prefix does not appear in any pinned coordinate.
- You are "pretty sure" an artifact exists but cannot point to it in the catalog.
- A user-supplied snippet pulls in a library the catalog lacks (it may be hallucinated too).
