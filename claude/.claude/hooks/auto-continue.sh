#!/bin/bash
# StopFailure hook: after an API error, type "continue" + Enter for Claude.
# In Rex it goes to Claude's own pane; elsewhere to the frontmost terminal.
# Loop guard: at most 3 fires in 120s per pane.
cat >/dev/null
state="${TMPDIR:-/tmp}/claude-auto-continue-${REX_BLOCK:-front}.log"
now=$(date +%s)
touch "$state"
recent=$(awk -v n="$now" 'n-$1<120' "$state" | tail -20)
printf '%s\n' "$recent" > "$state"
[ "$(printf '%s' "$recent" | grep -c .)" -ge 3 ] && exit 0
echo "$now" >> "$state"
sleep 3

if [ -n "$REX_BLOCK" ] && command -v rex >/dev/null; then
  rex send -b "$REX_BLOCK" continue && sleep 0.3 && rex send-key -b "$REX_BLOCK" enter
  exit 0
fi

front=$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true')
case "$front" in
  Terminal|iTerm2|Ghostty|WezTerm|wezterm-gui|Alacritty|kitty|Warp|Hyper|Code|Cursor) ;;
  *) exit 0 ;;
esac
osascript -e 'tell application "System Events" to keystroke "continue"' \
          -e 'delay 0.3' \
          -e 'tell application "System Events" to key code 36'
exit 0
