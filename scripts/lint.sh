#!/usr/bin/env bash
# Lint a release README against the release-readme skill rules.
# Usage: scripts/lint.sh <README.md>
# Exit 0 when only [ok]/[warn] lines are printed, 1 on any [ERR], 2 on usage error.
set -euo pipefail

file="${1:-}"
if [[ -z "$file" || ! -f "$file" ]]; then
  echo "usage: $0 <README.md>" >&2
  exit 2
fi

errors=0
err()  { echo "[ERR]  $*"; errors=$((errors + 1)); }
warn() { echo "[warn] $*"; }
ok()   { echo "[ok]   $*"; }
show() { sed 's/^/         /'; }

# A copy with every line inside a ``` fence blanked out (line numbers preserved),
# so prose-level checks do not trip over shell comments or sample output.
prose="$(mktemp)"
trap 'rm -f "$prose"' EXIT
awk '/^```/ { infence = !infence; print ""; next } infence { print ""; next } { print }' "$file" > "$prose"

# 1. First line: ATX H1 with the project name; no frontmatter, no "Note:" prefix.
first="$(head -n 1 "$file")"
if [[ "$first" == "---" ]]; then
  err "first line is YAML frontmatter; GitHub renders it as a table"
elif [[ "$first" =~ ^#\ Note: ]]; then
  err "H1 carries a 'Note:' prefix (HackMD naming); use the project name"
elif [[ "$first" =~ ^#\ [^#] ]]; then
  ok "first line is an ATX H1"
else
  err "first line must be '# <project>' (found: ${first:0:60})"
fi

# 2. Syntax that GitHub or a terminal cannot render.
check_absent() { # <file> <grep options> <pattern> <error message> <ok message>
  local hits
  hits="$(grep -n $2 -- "$3" "$1" || true)"
  if [[ -n "$hits" ]]; then err "$4"; echo "$hits" | show; else ok "$5"; fi
}
check_absent "$file"  -E '^```[A-Za-z0-9_+-]+=' "code fence with '=' (HackMD line numbers) disables GitHub highlighting" "no '=' code fences"
check_absent "$file"  -E '^```mermaid' "mermaid block found; diagrams belong in the playbook" "no mermaid"
check_absent "$prose" -E '^\[TOC\]' "[TOC] found; GitHub and terminals print it literally" "no [TOC]"
check_absent "$prose" -E '^###### tags:' "HackMD tags line found" "no tags line"
check_absent "$prose" -E '^:::|\{%' "HackMD-only container or template syntax found" "no HackMD-only syntax"
# Images: only inside "## 畫面", at most three, one "![alt](docs/images/x.png)" per line, alt text present, file present.
images_check() {
  local in_screens=0 n=0 lineno=0 line alt path size dir
  local heading_re='^##[[:space:]].*畫面' image_re='^!\[([^]]*)\]\(([^)]+)\)[[:space:]]*$'
  dir="$(dirname "$file")"
  while IFS= read -r line; do
    lineno=$((lineno + 1))
    if [[ "$line" == "## "* ]]; then
      if [[ "$line" =~ $heading_re ]]; then in_screens=1; else in_screens=0; fi
    fi
    [[ "$line" == *'!['* ]] || continue
    if (( in_screens == 0 )); then
      err "line ${lineno}: image or badge outside the 畫面 section; terminals cannot show it and only that section may carry illustrations"
      continue
    fi
    n=$((n + 1))
    if [[ "$line" =~ $image_re ]]; then
      alt="${BASH_REMATCH[1]}"; path="${BASH_REMATCH[2]}"
      [[ -n "$alt" ]] || err "line ${lineno}: image without alt text; raw-text readers only see the alt text"
      case "$path" in
        docs/images/*) ;;
        http*|/*) err "line ${lineno}: image must be a relative path under docs/images/ (found ${path})" ;;
        *) warn "line ${lineno}: image outside docs/images/ (${path})" ;;
      esac
      if [[ -f "${dir}/${path}" ]]; then
        size="$(wc -c < "${dir}/${path}" | tr -d ' ')"
        (( size > 300000 )) && warn "line ${lineno}: ${path} is ${size} bytes; keep illustrations under 300 KB"
      else
        err "line ${lineno}: image file missing: ${path}"
      fi
    else
      err "line ${lineno}: an image line must be exactly ![alt](path) on its own"
    fi
  done < "$prose"
  if (( n > 3 )); then err "${n} images in the 畫面 section; keep it to three"; fi
  if (( n == 0 )); then ok "no images or badges outside the rules"; else ok "${n} illustration(s) in the 畫面 section"; fi
}
images_check
check_absent "$prose" -E '<(br|img|p|div|details|summary|table|tr|td|th|a|span|h[1-6]|sup|sub|kbd)( [^>]*)?/?>' "HTML tag found; keep to plain Markdown" "no HTML tags"
check_absent "$prose" -iE '^> \[!(note|tip|caution)\]' "alert type other than Warning/Important; use a plain paragraph" "alerts limited to Warning/Important"
check_absent "$prose" -E '^#{1,6} +[0-9]+[.、]([^0-9.]|$)' "numbered headings found; leave numbering out" "headings not numbered"

# 3. Required sections, in any order.
for h in '白話版' '支援平台' '校驗' '安裝' '快速上手' '設定檔' '結束碼' '版本紀錄' '授權' '回報'; do
  if grep -q -E "^## .*${h}" "$prose"; then ok "section present: ${h}"; else err "missing section: ## ...${h}"; fi
done

# 3b. The plain-language section comes first and stays short.
plain_line="$(grep -n -E '^## .*白話版' "$prose" | head -n 1 | cut -d: -f1 || true)"
if [[ -n "$plain_line" ]]; then
  first_h2="$(grep -n -E '^## ' "$prose" | head -n 1 | cut -d: -f1)"
  if (( plain_line == first_h2 )); then ok "白話版 is the first section"; else warn "白話版 should be the first section, right after the title block"; fi
  next_h2="$(awk -v start="$plain_line" 'NR > start && /^## / { print NR; exit }' "$prose")"
  [[ -n "$next_h2" ]] || next_h2=$(( $(wc -l < "$prose") + 1 ))
  plain_len=$(( next_h2 - plain_line - 1 ))
  if (( plain_len > 30 )); then warn "白話版 is ${plain_len} lines; keep it within 25"; else ok "白話版 length ${plain_len} lines"; fi
fi

# 4. Length.
lines="$(wc -l < "$file" | tr -d ' ')"
if (( lines > 200 )); then err "${lines} lines; hard limit is 200, move detail to the playbook"
elif (( lines > 150 )); then warn "${lines} lines; aim for 150 or fewer"
else ok "${lines} lines"; fi

# 5. Tables wider than four columns.
wide="$(awk -F'|' '/^\|/ { n = NF - 2; if (n > 4) printf("%d: %d columns\n", NR, n) }' "$prose" || true)"
if [[ -n "$wide" ]]; then warn "table wider than 4 columns:"; echo "$wide" | show; else ok "tables have at most 4 columns"; fi

# 6. Version line, personal paths, leftover placeholders (outside code fences).
if grep -q -E '對應版本' "$prose"; then ok "version line present"; else err "no '對應版本' line; state the version this README describes"; fi
paths="$(grep -n -E '/Users/[A-Za-z0-9_.-]+/' "$file" || true)"
if [[ -n "$paths" ]]; then err "personal absolute path found"; echo "$paths" | show; else ok "no personal absolute paths"; fi
placeholders="$(grep -n -E '<[^<>`]+>' "$prose" || true)"
if [[ -n "$placeholders" ]]; then warn "placeholders left outside code blocks (replace them or list them in the report):"; echo "$placeholders" | show; else ok "no placeholders outside code blocks"; fi

echo
if (( errors > 0 )); then echo "FAILED: ${errors} error(s)"; exit 1; fi
echo "PASSED"
