#!/bin/bash
IFS=$'\t' read -r model ctx cost q5h r5h q7d r7d < <(
  jq -r '
    (if (.model.id // "" | test("claude"; "i")) then "3p" else "gemini" end) as $p |
    [
      (.model.display_name // .model.id // "unknown"),
      (.context_window.used_percentage // 0),
      (.cost.total_usd // 0),
      (.quota["\($p)-5h"].remaining_fraction // "-"),
      (.quota["\($p)-5h"].reset_in_seconds | if . then floor else "-" end),
      (.quota["\($p)-weekly"].remaining_fraction // "-"),
      (.quota["\($p)-weekly"].reset_in_seconds | if . then floor else "-" end)
    ] | @tsv
  '
)

RST=$'\033[0m'
DIM=$'\033[90m'
CYAN=$'\033[36m'
GREEN=$'\033[32m'
YELLOW=$'\033[33m'
RED=$'\033[31m'
MAGENTA=$'\033[35m'

# Ctx の色（50%以上で黄、80%以上で赤）と小数点以下2桁フォーマット
ctx_fmt=$(awk -v v="$ctx" 'BEGIN { printf "%.2f", v }')
ctx_lv=$(awk -v v="$ctx" 'BEGIN { if (v >= 80) print "R"; else if (v >= 50) print "Y"; else print "G" }')
case "$ctx_lv" in
  R) C_CTX="$RED" ;;
  Y) C_CTX="$YELLOW" ;;
  *) C_CTX="$GREEN" ;;
esac

# リセットまでの残り時間フォーマット
fmt_reset() {
  local s="$1"
  if [ -n "$s" ] && [ "$s" != "-" ] && [ "$s" -gt 0 ] 2>/dev/null; then
    awk -v s="$s" 'BEGIN {
      d = int(s / 86400)
      h = int((s % 86400) / 3600)
      m = int((s % 3600) / 60)
      if (d > 0)      printf " (%dd%dh)", d, h
      else if (h > 0) printf " (%dh%dm)", h, m
      else            printf " (%dm)", m
    }'
  fi
}

# Quota の色（残量50%以下で黄、20%以下で赤）＋リセット時間
fmt_quota() {
  local frac="$1" reset_sec="$2"
  if [ -n "$frac" ] && [ "$frac" != "-" ]; then
    local pct lv rst_str
    pct=$(awk -v v="$frac" 'BEGIN { printf "%.2f%%", v * 100 }')
    lv=$(awk -v v="$frac" 'BEGIN { if (v <= 0.2) print "R"; else if (v <= 0.5) print "Y"; else print "G" }')
    rst_str=$(fmt_reset "$reset_sec")
    case "$lv" in
      R) printf '%s%s%s%s%s%s' "$RED" "$pct" "$RST" "$DIM" "$rst_str" "$RST" ;;
      Y) printf '%s%s%s%s%s%s' "$YELLOW" "$pct" "$RST" "$DIM" "$rst_str" "$RST" ;;
      *) printf '%s%s%s%s%s%s' "$GREEN" "$pct" "$RST" "$DIM" "$rst_str" "$RST" ;;
    esac
  else
    printf '%s-%s' "$DIM" "$RST"
  fi
}

SEP="${DIM}|${RST}"
printf '%s%s%s %s Ctx: %s%s%%%s %s 5h: %s %s 7d: %s %s %s$%.4f%s\n' \
  "$CYAN" "$model" "$RST" \
  "$SEP" \
  "$C_CTX" "$ctx_fmt" "$RST" \
  "$SEP" \
  "$(fmt_quota "$q5h" "$r5h")" \
  "$SEP" \
  "$(fmt_quota "$q7d" "$r7d")" \
  "$SEP" \
  "$MAGENTA" "$cost" "$RST"
