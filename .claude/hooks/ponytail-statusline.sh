#!/usr/bin/env bash
# ponytail — statusline badge, like caveman-statusline.sh.
# Reads the flag file and prints [PONYTAIL] or [PONYTAIL:LEVEL]; nothing when
# ponytail is off. Hardened the same way as the caveman one: a symlinked flag
# is refused, the read is capped at 64 bytes, and anything outside [a-z0-9-]
# is stripped, so a planted file cannot put escape sequences on the terminal.
FLAG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/.ponytail-active"

[ -L "$FLAG" ] && exit 0
[ ! -f "$FLAG" ] && exit 0

MODE=$(head -c 64 "$FLAG" 2>/dev/null | tr -d '\n\r' | tr '[:upper:]' '[:lower:]')
MODE=$(printf '%s' "$MODE" | tr -cd 'a-z0-9-')

case "$MODE" in
  lite | full | ultra) ;;
  *) exit 0 ;;
esac

# Ultra is amber so it stands out from the default green; the level is also in
# the text, so colour is a redundant cue.
color=108
[ "$MODE" = "ultra" ] && color=173

if [ "$MODE" = "full" ]; then
  printf '\033[38;5;%sm[PONYTAIL]\033[0m' "$color"
else
  printf '\033[38;5;%sm[PONYTAIL:%s]\033[0m' "$color" "$(printf '%s' "$MODE" | tr '[:lower:]' '[:upper:]')"
fi
