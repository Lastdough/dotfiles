# Hyprland (Fedora 44)

Hyprland desktop on the Fedora laptop. Hyprland 0.57 from the COPR `lionheartp/Hyprland`, with i3-based keybinds (Super is the mod key; Super+E files, Super+V clipboard history, Super+Shift+T reopens the last closed app). The cheat sheet is in [`hypr/KEYBINDS.md`](hypr/KEYBINDS.md), toggled with `Super+F1` (press again to close). [`hypr/JETBRAINS.md`](hypr/JETBRAINS.md) lists IntelliJ / Android Studio shortcuts and the IdeaVim layer ([`shared/ideavim/.ideavimrc`](../../shared/ideavim/.ideavimrc)), toggled with `Super+F2`.

Each folder here maps to the same folder under `~/.config/`:

| Folder | What's in it |
| --- | --- |
| `hypr/` | `hyprland.lua` (main config, Lua `hl.*` API), hyprlock / hypridle / hyprpaper `.conf`, helper scripts |
| `waybar/` | Bar config and style |
| `fuzzel/` | App launcher, also used by the power menu |
| `alacritty/` | Terminal: right-click pastes |
| `mako/` | Notifications |
| `fcitx5/` | Input method profile: English ⇄ Japanese (Anthy), toggled with `Super+Space` (fcitx5's default `Ctrl+Space` trigger disabled in `config`) |

## Install

```bash
sudo dnf copr enable lionheartp/Hyprland
sudo dnf install hyprland hyprlock hypridle hyprpaper hyprpolkitagent hyprland-guiutils \
    waybar fuzzel mako network-manager-applet fcitx5 fcitx5-anthy
cp -r hypr waybar fuzzel mako fcitx5 ~/.config/
Hyprland --verify-config
```

## Notes

- **Laptop panel turns off while an external monitor is connected**, and comes back on when it's unplugged. Hyprland's `FALLBACK` placeholder and `HEADLESS-*` outputs don't count as external. Each check is logged to `$XDG_RUNTIME_DIR/hypr-panel.log`.
- Japanese input uses fcitx5, not ibus: Hyprland only supports input-method-v2. GNOME (the fallback session) still uses ibus.
- After editing `hyprland.lua`, run `Hyprland --verify-config`, then `hyprctl reload`.
