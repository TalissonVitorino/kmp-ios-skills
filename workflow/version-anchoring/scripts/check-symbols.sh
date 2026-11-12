#!/usr/bin/env bash
#
# check-symbols.sh — verify that a dependency (and optionally its version) is
# really pinned by the project, before code that uses it is emitted.
#
# Anti-slopsquatting: LLMs invent plausible package names and versions. The only
# ground truth is what the project resolves: the Gradle version catalog
# (libs.versions.toml) and SwiftPM's Package.resolved. This script checks a claim
# against those files and fails when the claim is not backed by them.
#
# Usage:
#   check-symbols.sh gradle <libs.versions.toml> <group:artifact | alias | plugin-id> [version] [--online]
#   check-symbols.sh swiftpm <Package.resolved>  <identity | repo-url-or-name>        [version]
#
# Exit:  0 = pinned (and version matches, when one was given)
#        1 = not pinned, version mismatch, or version not pinned (BOM-managed)
#        2 = usage error / file not found
#
# --online (gradle only) additionally asks Maven Central / Google Maven whether the
# group:artifact exists at all, to tell "not in this project" from "does not exist".
# Reuses the maven-metadata.xml lookup from scripts/check-versions.sh.

set -uo pipefail

CENTRAL="https://repo1.maven.org/maven2"
GOOGLE="https://dl.google.com/android/maven2"

die() { echo "usage error: $*" >&2; exit 2; }

[ $# -ge 3 ] || die "check-symbols.sh <gradle|swiftpm> <file> <symbol> [version] [--online]"
kind="$1"; file="$2"; symbol="$3"; shift 3
want=""; online=0
for a in "$@"; do
  case "$a" in
    --online) online=1 ;;
    *) want="$a" ;;
  esac
done
[ -f "$file" ] || die "file not found: $file"

# Strip quotes/space helper
norm() { tr '[:upper:]' '[:lower:]' <<<"$1"; }

# --- Gradle ------------------------------------------------------------------
# Emits "alias|coordinate|version-or-empty" for every [libraries] and [plugins] entry,
# resolving version.ref against [versions].
gradle_entries() {
  awk '
    function val(s, key,   m) {            # extract "..." after key =
      if (match(s, key "[ ]*=[ ]*\"[^\"]*\"")) {
        m = substr(s, RSTART, RLENGTH); sub(/^[^"]*"/, "", m); sub(/"$/, "", m); return m
      }
      return ""
    }
    /^\[versions\]/  { sec="v"; next }
    /^\[libraries\]/ { sec="l"; next }
    /^\[plugins\]/   { sec="p"; next }
    /^\[/            { sec=""; next }
    sec=="v" && /^[A-Za-z0-9_.-]+[ ]*=/ {
      k=$1; v=$0; sub(/^[^=]*=[ ]*"/, "", v); sub(/".*$/, "", v); ver[k]=v; next
    }
    sec=="l" || sec=="p" {
      if ($0 !~ /^[A-Za-z0-9_.-]+[ ]*=/) next
      alias=$1
      coord = (sec=="l") ? val($0, "module") : val($0, "id")
      if (coord=="" && sec=="l") { g=val($0,"group"); n=val($0,"name"); if (g!="") coord=g ":" n }
      v = val($0, "version.ref"); if (v!="") v = ver[v]; else v = val($0, "version")
      lines[++c] = alias "|" coord "|" v
    }
    END { for (i=1;i<=c;i++) print lines[i] }
  ' "$file"
}

check_gradle() {
  local entries hit alias coord ver s
  entries="$(gradle_entries)"
  s="$(norm "$symbol")"
  hit=""
  while IFS='|' read -r alias coord ver; do
    [ -z "$alias" ] && continue
    if [ "$(norm "$coord")" = "$s" ] || [ "$(norm "$alias")" = "$s" ] \
       || [ "$(norm "${alias//-/.}")" = "$s" ]; then hit="$alias|$coord|$ver"; break; fi
  done <<<"$entries"

  if [ -z "$hit" ]; then
    echo "FAIL: '$symbol' is not declared in $file"
    if [ "$online" = 1 ] && [[ "$symbol" == *:* ]]; then
      maven_exists "$symbol" && echo "      (it exists on Maven, but this project does not pin it: add it to the catalog first)" \
                             || echo "      (and it was not found on Maven Central / Google Maven: likely hallucinated)"
    fi
    return 1
  fi
  IFS='|' read -r alias coord ver <<<"$hit"
  if [ -z "$want" ]; then
    if [ -n "$ver" ]; then echo "OK: $coord pinned at $ver (alias: $alias)"
    else echo "OK: $coord declared (alias: $alias), version managed by a BOM"; fi
    return 0
  fi
  if [ -z "$ver" ]; then
    echo "FAIL: $coord has no pinned version (managed by a BOM); do not hardcode '$want'"
    return 1
  fi
  if [ "$ver" = "$want" ]; then echo "OK: $coord pinned at $ver (alias: $alias)"; return 0; fi
  echo "FAIL: $coord is pinned at $ver, not $want"
  return 1
}

maven_exists() {  # group:artifact -> 0 if maven-metadata.xml resolves
  local g="${1%%:*}" a="${1#*:}" p
  p="${g//./\/}/$a/maven-metadata.xml"
  curl -fsS --max-time 15 "$CENTRAL/$p" >/dev/null 2>&1 || curl -fsS --max-time 15 "$GOOGLE/$p" >/dev/null 2>&1
}

# --- SwiftPM -----------------------------------------------------------------
# Emits "identity|location|version" per pin (Package.resolved v2/v3 and v1).
swift_pins() {
  awk '
    /"identity"[ ]*:/      { gsub(/.*:[ ]*"|".*/, ""); id=$0; next }
    /"package"[ ]*:/       { gsub(/.*:[ ]*"|".*/, ""); id=$0; next }
    /"location"[ ]*:/      { gsub(/.*:[ ]*"|".*/, ""); loc=$0; next }
    /"repositoryURL"[ ]*:/ { gsub(/.*:[ ]*"|".*/, ""); loc=$0; next }
    /"version"[ ]*:[ ]*"/  { gsub(/.*:[ ]*"|".*/, ""); print tolower(id) "|" loc "|" $0 }
  ' "$file"
}

check_swiftpm() {
  local s hit id loc ver
  s="$(norm "$symbol")"; s="${s%.git}"; s="${s%/}"
  hit=""
  while IFS='|' read -r id loc ver; do
    [ -z "$id" ] && continue
    local l; l="$(norm "$loc")"; l="${l%.git}"
    if [ "$id" = "$s" ] || [ "$l" = "$s" ] || [ "${l##*/}" = "$s" ]; then hit="$id|$loc|$ver"; break; fi
  done <<<"$(swift_pins)"
  if [ -z "$hit" ]; then echo "FAIL: '$symbol' is not resolved in $file"; return 1; fi
  IFS='|' read -r id loc ver <<<"$hit"
  if [ -z "$want" ] || [ "$ver" = "$want" ]; then echo "OK: $id resolved at $ver ($loc)"; return 0; fi
  echo "FAIL: $id is resolved at $ver, not $want"
  return 1
}

case "$kind" in
  gradle) check_gradle ;;
  swiftpm) check_swiftpm ;;
  *) die "unknown kind '$kind' (gradle|swiftpm)" ;;
esac
exit $?
