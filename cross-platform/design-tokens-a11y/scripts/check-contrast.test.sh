#!/usr/bin/env bash
# Tests for check-contrast.sh: real sample-app themes (Kotlin + Swift) plus failing fixtures.
# Each case asserts the exit code AND an output substring so a wrong failure reason cannot pass.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
S="$HERE/check-contrast.sh"
FX="$HERE/../fixtures"
KT="$ROOT/sample-app/androidApp/src/main/kotlin/dev/kmpskills/sample/android/theme/Theme.kt"
SW="$ROOT/sample-app/iosApp/iosApp/Theme.swift"
[ -f "$KT" ] && [ -f "$SW" ] || { echo "sample-app themes missing"; exit 2; }

pass=0; fail=0
# expect <exit> <output-substring> <description> -- files...
expect() {
  local want_rc="$1" want_out="$2" desc="$3"; shift 4
  local out rc
  out="$(bash "$S" "$@" 2>&1)"; rc=$?
  if [ "$rc" = "$want_rc" ] && [[ "$out" == *"$want_out"* ]]; then
    pass=$((pass+1)); echo "ok   - $desc"
  else
    fail=$((fail+1)); echo "FAIL - $desc (exit $rc, want $want_rc; want substring '$want_out'; output: $out)"
  fi
}
# refute <substring> <description> -- files... : output must NOT contain substring
refute() {
  local bad="$1" desc="$2"; shift 3
  local out; out="$(bash "$S" "$@" 2>&1)"
  if [[ "$out" != *"$bad"* ]]; then pass=$((pass+1)); echo "ok   - $desc"
  else fail=$((fail+1)); echo "FAIL - $desc (unexpected '$bad' in: $out)"; fi
}

# --- Sample app: both formats, both themes ---
expect 0 "0 failing"                       "sample Theme.kt passes AA"                 -- "$KT"
expect 0 "dark: onBackground on background" "sample Theme.kt: dark theme is checked"    -- "$KT"
expect 0 "light: primary on background"     "sample Theme.kt: light theme is checked"   -- "$KT"
expect 0 "dark: done on background"         "sample Theme.swift: dark parsed"           -- "$SW"
expect 0 "light: error on background"       "sample Theme.swift: light parsed"          -- "$SW"
expect 0 "0 failing"                        "both sample files together pass"           -- "$KT" "$SW"

# --- Review Focus: passes light, fails dark => rejected ---
expect 1 "FAIL dark: primary (#3d5afe) on background (#121212)" "Kotlin: passes light, fails dark is rejected" -- "$FX/fails-dark.kt"
refute  "FAIL light:"                                           "Kotlin: light is not blamed for the dark failure" -- "$FX/fails-dark.kt"
expect 1 "FAIL dark: primary (#3d5afe) on background (#121212)" "Swift: passes light, fails dark is rejected"  -- "$FX/fails-dark.swift"

# --- Normal-text AA (4.5:1) ---
expect 1 "FAIL light: onBackground (#888888) on background (#ffffff) = 3.54:1, needs 4.5:1" "3.54:1 text fails normal-text AA" -- "$FX/fails-normal-text.kt"

# --- States ---
expect 1 "FAIL dark: primaryPressed"        "pressed state failing in dark is rejected" -- "$FX/fails-pressed.kt"
expect 1 "FAIL light: primaryDisabled"      "disabled state below 3:1 is rejected"      -- "$FX/fails-disabled.kt"
expect 0 "onPrimary on primary"             "onPrimary is checked against primary and passes" -- "$FX/good-with-states.kt"
expect 0 "0 failing"                        "good fixture passes"                       -- "$FX/good.kt"

# --- Gate semantics ---
expect 1 "theme missing"                    "missing dark theme is rejected"            -- "$FX/missing-dark.kt"
expect 1 "FAIL dark"                        "one bad file among good ones fails the run" -- "$KT" "$FX/fails-dark.kt" "$SW"
expect 2 "no color tokens found"            "unparseable file is a usage error (exit 2)" -- "$FX/empty.kt"
expect 2 "no such file"                     "missing file is exit 2"                    -- "$FX/nope.kt"
out="$(bash "$S" 2>&1)"; rc=$?
if [ $rc = 2 ] && [[ "$out" == *usage* ]]; then pass=$((pass+1)); echo "ok   - no args prints usage, exit 2"; else fail=$((fail+1)); echo "FAIL - no args ($rc: $out)"; fi

# --- No silent false-greens ---
expect 1 "FAIL dark: token link missing (defined in light)" "token defined only in light is rejected"      -- "$FX/light-only-token.kt"
expect 1 "FAIL dark: background token missing"              "theme without background is rejected"        -- "$FX/no-dark-background.kt"
expect 1 "no text/background pair could be checked"         "zero checked pairs is rejected"              -- "$FX/only-background.kt"
expect 2 "not parseable"                                    "underscore hex literal => exit 2"            -- "$FX/unparseable-underscore.kt"
expect 2 "not parseable"                                    "Color( split over two lines => exit 2"       -- "$FX/unparseable-split.kt"
expect 2 "not parseable"                                    "unparseable (split) Swift Color(light: line => exit 2"      -- "$FX/unparseable-swift.swift"
expect 0 "0 failing"                                        "indented close + stray val after it does not leak into the block" -- "$FX/indented-close.kt"
refute  "Bad"                                               "stray val after close is not parsed as a token" -- "$FX/indented-close.kt"
expect 0 "0 failing"                                        "CRLF + trailing-comment closers still close blocks" -- "$FX/close-variants.kt"
expect 0 "0 failing"                                        "raw palette vals outside blocks do not trigger exit 2" -- "$FX/palette-outside-blocks.kt"
expect 0 "8 pair(s) checked, 0 failing"                     "Swift Color(.systemBackground)/Color(red:)/Color(uiColor:) helpers are ignored" -- "$FX/helpers.swift"
expect 2 "not parseable"                                    "Color( on a block-opening line is flagged, not dropped" -- "$FX/inline-open.kt"
expect 0 "WARN light: onBackground has alpha 80"            "translucent token warns"                     -- "$FX/translucent.kt"

echo; echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
