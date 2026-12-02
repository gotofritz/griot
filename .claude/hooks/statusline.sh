#!/usr/bin/env bash
# One statusLine command can only run one script, so this runs the badge
# scripts side by side: [CAVEMAN] [PONYTAIL]. A mode that is off prints nothing.
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out=""
for badge in caveman-statusline.sh ponytail-statusline.sh; do
  part=$(bash "$dir/$badge" 2>/dev/null </dev/null)
  [ -n "$part" ] && out="${out:+$out }$part"
done
printf '%s' "$out"
