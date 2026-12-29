#!/usr/bin/env bash
# Turn Japanese input off before showing the lock screen.
# (Only if it's running: fcitx5-remote would start it otherwise.)
pidof hyprlock >/dev/null && exit 0
pidof fcitx5 >/dev/null && timeout 1 fcitx5-remote -e 2>/dev/null
hyprlock
