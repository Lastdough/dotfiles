#!/usr/bin/env bash
# Clipboard history (cliphist + fuzzel).
#   clipboard.sh watch  -> start recording copies (autostart)
#   clipboard.sh        -> Super+V picker: choose an entry, it goes back on the clipboard
if ! command -v cliphist >/dev/null; then
  [ "$1" = watch ] || notify-send "Clipboard" "cliphist is not installed:  pkexec dnf install -y cliphist"
  exit 1
fi
# Start the recorders if they aren't running (also covers installing mid-session).
if ! pgrep -f "wl-paste --type text --watch cliphist" >/dev/null; then
  setsid -f wl-paste --type text  --watch cliphist store
  setsid -f wl-paste --type image --watch cliphist store
fi
[ "$1" = watch ] && exit 0
cliphist list | fuzzel --dmenu --prompt "clipboard ❯ " | cliphist decode | wl-copy
