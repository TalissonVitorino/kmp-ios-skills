#!/usr/bin/env bash
# Tests for check-symbols.sh. Runs against the real sample-app pins plus small
# local fixtures (v1 Package.resolved, plugin/BOM entries). No network needed.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
S="$HERE/check-symbols.sh"
CATALOG="$ROOT/sample-app/gradle/libs.versions.toml"
RESOLVED="$ROOT/sample-app/iosApp/iosApp.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

pass=0; fail=0
# expect <exit> <output-substring> <description> -- args...
expect() {
  local want_rc="$1" want_out="$2" desc="$3"; shift 4
  local out rc
  out="$(bash "$S" "$@" 2>&1)"; rc=$?
  if [ "$rc" = "$want_rc" ] && [[ "$out" == *"$want_out"* ]]; then
    pass=$((pass+1)); echo "ok   - $desc"
  else
    fail=$((fail+1)); echo "FAIL - $desc (exit $rc, want $want_rc; output: $out)"
  fi
}

# Expected versions come from the live files, so a bump does not break the tests.
toml_ver() { sed -n "s/^$1[ ]*=[ ]*\"\\([^\"]*\\)\".*/\\1/p" "$CATALOG" | head -1; }
KTOR="$(toml_ver ktor)"; MOCKK="$(toml_ver mockk)"; KOTLIN="$(toml_ver kotlin)"
VI="$(grep -A8 '"viewinspector"' "$RESOLVED" | sed -n 's/.*"version" *: *"\([^"]*\)".*/\1/p' | head -1)"

[ -f "$CATALOG" ] && [ -f "$RESOLVED" ] && [ -n "$KTOR$MOCKK$KOTLIN$VI" ] || { echo "fixtures missing"; exit 2; }

# --- Gradle, real catalog ---
expect 0 "pinned at $KTOR" "gradle: real module+version passes"        -- gradle "$CATALOG" io.ktor:ktor-client-core "$KTOR"
expect 0 "pinned at $KTOR" "gradle: lookup by catalog alias"           -- gradle "$CATALOG" ktor-client-core
expect 0 "pinned at $KTOR" "gradle: lookup by dotted accessor"         -- gradle "$CATALOG" ktor.client.core
expect 0 "$MOCKK"         "gradle: version.ref via other table row"   -- gradle "$CATALOG" io.mockk:mockk "$MOCKK"
expect 0 "managed by a BOM" "gradle: BOM-managed lib passes w/o version" -- gradle "$CATALOG" androidx.compose.ui:ui
expect 0 "$KOTLIN"          "gradle: plugin id is checked too"          -- gradle "$CATALOG" org.jetbrains.kotlin.multiplatform "$KOTLIN"
expect 1 "not 0.0.1"       "gradle: wrong version fails"               -- gradle "$CATALOG" io.ktor:ktor-client-core 0.0.1
expect 1 "not declared"    "gradle: hallucinated artifact fails"       -- gradle "$CATALOG" io.ktor:ktor-client-fakecache 3.6.1
expect 1 "not declared"    "gradle: slopsquat-style lookalike fails"   -- gradle "$CATALOG" io.ktor:ktor-client-cores
expect 1 "do not hardcode" "gradle: hardcoding a BOM-managed version fails" -- gradle "$CATALOG" androidx.compose.ui:ui 1.0.0

# --- SwiftPM, real Package.resolved ---
expect 0 "resolved at $VI" "swiftpm: real identity+version passes"  -- swiftpm "$RESOLVED" viewinspector "$VI"
expect 0 "resolved at $VI" "swiftpm: case-insensitive name"         -- swiftpm "$RESOLVED" ViewInspector "$VI"
expect 0 "resolved at $VI" "swiftpm: lookup by repo URL"            -- swiftpm "$RESOLVED" https://github.com/nalexn/ViewInspector
expect 0 "resolved at $VI" "swiftpm: URL with .git suffix"          -- swiftpm "$RESOLVED" https://github.com/nalexn/ViewInspector.git
expect 1 "not 9.9.9"       "swiftpm: wrong version fails"              -- swiftpm "$RESOLVED" ViewInspector 9.9.9
expect 1 "not resolved"    "swiftpm: package not in Package.resolved fails" -- swiftpm "$RESOLVED" Alamofire 5.9.0

# --- Fixtures ---
cat > "$TMP/v1.resolved" <<'JSON'
{
  "object": {
    "pins": [
      {
        "package": "Kingfisher",
        "repositoryURL": "https://github.com/onevcat/Kingfisher.git",
        "state": {
          "branch": null,
          "revision": "abc",
          "version": "7.12.0"
        }
      }
    ]
  },
  "version": 1
}
JSON
expect 0 "resolved at 7.12.0" "swiftpm: legacy v1 format"              -- swiftpm "$TMP/v1.resolved" kingfisher 7.12.0

cat > "$TMP/inline.toml" <<'TOML'
[versions]
koin = "4.2.2"

[libraries]
koin-core = { module = "io.insert-koin:koin-core", version.ref = "koin" }
kermit = { group = "co.touchlab", name = "kermit", version = "2.2.0" }
TOML
expect 0 "pinned at 4.2.2" "gradle: version.ref resolved from fixture" -- gradle "$TMP/inline.toml" io.insert-koin:koin-core 4.2.2
expect 0 "pinned at 2.2.0" "gradle: group/name form + inline version"  -- gradle "$TMP/inline.toml" co.touchlab:kermit 2.2.0

# --- Usage errors ---
expect 2 "file not found"  "usage: missing file exits 2"               -- gradle "$TMP/nope.toml" x:y
expect 2 "unknown kind"    "usage: unknown kind exits 2"               -- maven "$CATALOG" x:y
expect 2 "usage error"     "usage: too few args exits 2"               -- gradle

echo; echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
