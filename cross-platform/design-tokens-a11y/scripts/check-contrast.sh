#!/usr/bin/env bash
# check-contrast.sh <theme-file...>
# WCAG 2.x contrast gate for color tokens. Parses Compose (Kotlin AppColorTokens blocks)
# and SwiftUI (Color(light:dark:) lines) theme files, then checks every text/background
# pair in BOTH light and dark (and pressed/disabled state tokens where present).
# Exit 0 = all pairs pass AA; 1 = at least one pair fails (or a theme is missing); 2 = usage/parse error.
set -uo pipefail

[ $# -ge 1 ] || { echo "usage: check-contrast.sh <theme-file...>" >&2; exit 2; }

rc=0
for f in "$@"; do
  if [ ! -f "$f" ]; then echo "ERROR: $f: no such file" >&2; rc=2; continue; fi
  out="$(awk -v FILE="$f" '
  function hexval(h,   i, c, v, d) {
    h = tolower(h); v = 0
    for (i = 1; i <= length(h); i++) { c = substr(h, i, 1); d = index("0123456789abcdef", c) - 1; v = v * 16 + d }
    return v
  }
  function chan(v,   c) { c = v / 255; return (c <= 0.03928) ? c / 12.92 : ((c + 0.055) / 1.055) ^ 2.4 }
  function lum(hex6,   n) {
    n = hexval(hex6)
    return 0.2126 * chan(int(n / 65536)) + 0.7152 * chan(int(n / 256) % 256) + 0.0722 * chan(n % 256)
  }
  function ratio(a, b,   la, lb, t) {
    la = lum(a); lb = lum(b); if (la < lb) { t = la; la = lb; lb = t }
    return (la + 0.05) / (lb + 0.05)
  }
  function six(h) { h = tolower(h); sub(/^0x/, "", h); return substr(h, length(h) - 5) }   # drop alpha byte
  function add(theme, name, hex,   h) {
    h = tolower(hex); sub(/^0x/, "", h)
    if (length(h) == 8 && substr(h, 1, 2) != "ff") warn[++nw] = sprintf("WARN %s: %s has alpha %s (treated as opaque; blend it first)", theme, name, substr(h, 1, 2))
    val[theme, name] = six(hex); if (!((name) in seen)) { seen[name] = 1; names[++n] = name } }
  function lcfirst(s) { return tolower(substr(s, 1, 1)) substr(s, 2) }
  function check(theme, fg, bg, min,   r, rs) {
    if (!((theme, fg) in val) || !((theme, bg) in val)) return
    r = ratio(val[theme, fg], val[theme, bg]); rs = sprintf("%.2f", int(r * 100) / 100)
    total++
    if (r + 0 < min) { bad++; printf "FAIL %s: %s (#%s) on %s (#%s) = %s:1, needs %.1f:1\n", theme, fg, val[theme, fg], bg, val[theme, bg], rs, min }
    else printf "ok   %s: %s on %s = %s:1 (>= %.1f)\n", theme, fg, bg, rs, min
  }
  function flag(l) { unparsed++; if (unparsed <= 5) printf "ERROR %s:%d: looks like a color token but is not parseable (single-line, plain hex required): %s\n", FILE, NR, l }
  BEGIN { n = 0 }
  {
    line = $0; sub(/\r$/, "", line)
    if (line ~ /^[ \t]*(\/\/|\*|\/\*)/) next
    parsed = 0
    # Kotlin: val LightColorTokens = AppColorTokens(   ...   name = Color(0xFFRRGGBB),
    if (match(line, /val[ \t]+[A-Za-z]+ColorTokens[ \t]*=/)) {
      blk = line; sub(/^.*val[ \t]+/, "", blk); sub(/ColorTokens.*$/, "", blk); cur = tolower(blk)
      # tokens on the opening line are unsupported: flag instead of dropping them
      if (line ~ /(^|[^A-Za-z])Color\(/) flag(line)
      next
    }
    if (cur != "" && match(line, /^[ \t]*[A-Za-z0-9_]+[ \t]*=[ \t]*Color\(0x[0-9A-Fa-f]+\)/)) {
      nm = line; sub(/^[ \t]*/, "", nm); sub(/[ \t]*=.*$/, "", nm)
      hx = line; sub(/^.*Color\(/, "", hx); sub(/\).*$/, "", hx); add(cur, nm, hx); kfmt = 1; next
    }
    if (cur != "" && line ~ /^[ \t]*\)[ \t]*(\/\/.*)?$/) { cur = ""; next }
    # Swift: static let name = Color(light: 0xRRGGBB, dark: 0xRRGGBB)
    if (match(line, /(let|var)[ \t]+[A-Za-z0-9_]+[ \t]*=[ \t]*Color\([ \t]*light:[ \t]*0x[0-9A-Fa-f]+,[ \t]*dark:[ \t]*0x[0-9A-Fa-f]+/)) {
      nm = line; sub(/^.*(let|var)[ \t]+/, "", nm); sub(/[ \t]*=.*$/, "", nm)
      l = line; sub(/^.*light:[ \t]*/, "", l); sub(/,.*$/, "", l)
      d = line; sub(/^.*dark:[ \t]*/, "", d); sub(/[^0-9A-Fa-fx].*$/, "", d)
      add("light", nm, l); add("dark", nm, d); sfmt = 1; parsed = 1
    }
    # Scoped: a Color( inside a token block, or a Swift Color(light: that did not parse. Raw palette
    # vals (val Purple80 = Color(0x..)) and helpers (Color(.systemBackground)) outside blocks are ignored.
    if (!parsed && ((cur != "" && line ~ /(^|[^A-Za-z])Color\(/) || line ~ /(^|[^A-Za-z])Color\([ \t]*light:/)) flag(line)
  }
  END {
    if (unparsed > 0) { printf "ERROR %s: %d unparseable color line(s); refusing to pass a partial check\n", FILE, unparsed; exit 2 }
    if (n == 0) { printf "ERROR %s: no color tokens found (expected Kotlin AppColorTokens blocks or Swift Color(light:dark:) lines)\n", FILE; exit 2 }
    split("light dark", themes, " ")
    for (t = 1; t <= 2; t++) {
      th = themes[t]; have = 0
      for (i = 1; i <= n; i++) if ((th, names[i]) in val) have = 1
      if (!have) { bad++; printf "FAIL %s: theme missing in %s (both light and dark are required)\n", th, FILE; continue }
      if (!((th, "background") in val)) { bad++; printf "FAIL %s: background token missing, no pair can be checked\n", th }
      other = (th == "light") ? "dark" : "light"
      for (i = 1; i <= n; i++) if (!((th, names[i]) in val) && ((other, names[i]) in val)) { bad++; printf "FAIL %s: token %s missing (defined in %s)\n", th, names[i], other }
      for (i = 1; i <= n; i++) {
        nm = names[i]
        if (nm == "background" || nm ~ /^surface/) continue
        min = 4.5
        base = nm
        if (base ~ /Disabled$/) { min = 3.0; sub(/Disabled$/, "", base) }       # inactive text: AA-exempt, we require 3:1 (see reference.md)
        else if (base ~ /(Pressed|Focused)$/) sub(/(Pressed|Focused)$/, "", base)
        # "onX" sits on X (same state suffix), else on background
        bg = "background"
        if (base ~ /^on[A-Z]/) {
          cand = lcfirst(substr(base, 3)); suffix = substr(nm, length(base) + 1)
          if ((th, cand suffix) in val) bg = cand suffix
          else if ((th, cand) in val) bg = cand
        }
        if (nm ~ /^onBackground/ ) bg = "background"
        check(th, nm, bg, min)
      }
    }
    if (total == 0) { bad++; printf "FAIL %s: no text/background pair could be checked\n", FILE }
    for (i = 1; i <= nw; i++) print warn[i]
    printf "%s: %d pair(s) checked, %d failing\n", FILE, total, bad + 0
    exit (bad > 0) ? 1 : 0
  }' "$f")"
  arc=$?
  printf '%s\n' "$out"
  [ $arc -gt $rc ] && rc=$arc
done
exit $rc
