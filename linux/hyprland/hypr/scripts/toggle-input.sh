#!/usr/bin/env bash
# Super+Space: switch English <-> Japanese (fcitx5 + Anthy)
fcitx5-remote -t
if [ "$(fcitx5-remote)" = "2" ]; then
  notify-send -t 1200 "Input" "日本語 (Anthy)"
else
  notify-send -t 1200 "Input" "English (US)"
fi
