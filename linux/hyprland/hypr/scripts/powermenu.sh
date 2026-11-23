#!/usr/bin/env bash
# Super+Shift+E: i3-style "exit" menu, using fuzzel
choice=$(printf '%s\n' \
  "  Lock" "  Log out" "  Suspend" "  Reboot" "  Shut down" \
  | fuzzel --dmenu --prompt "Power › " --lines 5 --width 20)

case "$choice" in
  *Lock)      loginctl lock-session ;;
  *"Log out") hyprctl dispatch 'hl.dsp.exit()' ;;
  *Suspend)   systemctl suspend ;;
  *Reboot)    systemctl reboot ;;
  *"Shut down") systemctl poweroff ;;
esac
