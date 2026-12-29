#!/usr/bin/env bash
# Super+Space: Japanese on (starts fcitx5 + Anthy) / off (quits fcitx5).
# fcitx5 only runs while Japanese is on: with it running, Hyprland 0.57 can
# drop the first press of a key after switching windows.
# Don't call fcitx5-remote while fcitx5 is off: D-Bus would start it.
exec 9>"$XDG_RUNTIME_DIR/toggle-input.lock"
flock -n 9 || exit 0

if pidof fcitx5 >/dev/null && [ "$(timeout 1 fcitx5-remote)" = "2" ]; then
  timeout 2 fcitx5-remote -e
  notify-send -t 1200 "Input" "English (US)"
  exit 0
fi

pidof fcitx5 >/dev/null || fcitx5 -d >/dev/null 2>&1 9>&-

# Wait up to 3s for it to be ready and switched to Anthy
for _ in {1..30}; do
  if busctl --user status org.fcitx.Fcitx5 >/dev/null 2>&1; then
    timeout 1 fcitx5-remote -s anthy
    [ "$(timeout 1 fcitx5-remote)" = "2" ] && break
  fi
  sleep 0.1
done

if [ "$(timeout 1 fcitx5-remote)" = "2" ]; then
  notify-send -t 1200 "Input" "日本語 (Anthy)"
else
  notify-send -t 2500 "Input" "Click a text box, then press Super+Space again"
fi
