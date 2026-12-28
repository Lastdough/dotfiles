HYPRLAND KEYBINDS (i3-based)             Mod = Super (Windows key)
====================================================================
                                          press q to close this

THE BASICS
  Mod + Enter              terminal (alacritty)
  Mod + d                  app launcher (fuzzel, type to search)
  Mod + Shift + q          close window
  Mod + Shift + t          reopen the last closed app (again = the one before it)
  Mod + Shift + e          power menu: lock / log out / suspend / reboot / off
  Mod + Shift + c / r      reload config (after editing hyprland.lua)
  Mod + F1                 this cheat sheet (press again to close)
  Mod + F2                 IntelliJ / Android Studio shortcuts (toggle)

FOCUS & MOVE
  Mod + h j k l            focus  left / down / up / right
  Mod + arrows             focus  (same)
  Mod + Shift + h j k l    move window left / down / up / right
  Mod + Shift + arrows     move window (same)

TILING (where the next window goes)
  Mod + Shift + v          toggle: next window opens RIGHT <-> BELOW (popup says which)
  Mod + s                  flip the current split  side-by-side <-> stacked
  Note: the direction sticks until you toggle again, like i3 containers.

LAYOUT MODES
  Mod + f                  fullscreen on/off
  Mod + w   (or Mod + t)   tabbed on/off (puts the window in a tab group)
  Mod + Tab / Shift+Tab    next / previous tab
  Mod + Shift + Space      floating on/off
  Mod + left-drag          move window   (any window)
  Mod + right-drag         resize window

RESIZE MODE
  Mod + r                  enter resize mode (bar shows an orange "resize")
    h / l   or  ← / →      narrower / wider
    k / j   or  ↑ / ↓      shorter  / taller
    Enter / Esc / Mod+r    leave resize mode

WORKSPACES
  Mod + 1 … 0              go to workspace 1 … 10
  Mod + Shift + 1 … 0      send window to workspace (you stay here)
  Mod + scroll wheel       next / previous workspace
  3-finger swipe ← →       next / previous workspace (touchpad)

SCRATCHPAD
  Mod + Shift + minus      send window to scratchpad
  Mod + minus              show / hide scratchpad

EXTRAS (not in i3)
  Mod + Space              switch English <-> Japanese (fcitx5 + Anthy)
                           (in i3 this is "focus tiling/floating")
  Mod + Esc                lock screen
  Mod + e                  file manager (Nautilus)
  Mod + v                  clipboard history (cliphist + fuzzel)
  Print                    screenshot of an area  -> ~/Pictures/Screenshots + clipboard
  Shift + Print            screenshot of the whole screen
  Volume / brightness / media keys work as normal

IF SOMETHING GOES WRONG
  * Red error bar at the top = typo in config. Fix it, then Mod + Shift + c.
    Check without logging in:  Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
  * Lock screen won't take your password: Ctrl+Alt+F3, log in, run
      pkill -USR1 hyprlock      (unlocks), then Ctrl+Alt+F1 / F2 to go back
  * Stuck in resize mode: press Esc.
  * Totally stuck: Ctrl + Alt + F3, log in, run:  hyprctl --instance 0 dispatch 'hl.dsp.exit()'
  * GNOME is still there: pick it on the login screen.

FILES (~/.config/...)
  hypr/hyprland.lua        main config (keybinds, looks, autostart)
  hypr/hyprpaper.conf      wallpaper
  hypr/hyprlock.conf       lock screen        hypr/hypridle.conf   idle timers
  waybar/                  top bar            fuzzel/              launcher
  mako/config              notifications
  Old 2023 config backed up in ~/.config/hypr.bak-2023/
