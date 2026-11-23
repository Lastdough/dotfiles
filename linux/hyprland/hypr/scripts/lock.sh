#!/usr/bin/env bash
# Switch the input method back to English before showing the lock screen
fcitx5-remote -c 2>/dev/null
pidof hyprlock || hyprlock
