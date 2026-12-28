# Sync status

The files in this repo are **copies** of live configs, not symlinks, so they can drift. This page shows, per machine, whether each live file still matches its copy here.

## Check a machine

| Platform | Command |
| --- | --- |
| Linux (any distro), Termux, Git Bash | `./sync-check.sh` |
| Windows (PowerShell 5.1 or 7), or Linux with `pwsh` | `.\sync-check.ps1` |

Both scripts take the same options:

| bash | PowerShell | What it does |
| --- | --- | --- |
| `-d` | `-Diff` | Show a diff (`git diff --no-index`, repo → live) for each file that differs |
| `-u` | `-Update` | Rewrite this machine's section below with the result |
| `-p <name>` | `-Profile <name>` | Use a profile instead of auto-detecting it |

The exit code is 0 when everything is in sync and 1 otherwise, so the scripts work in a hook or a cron job too.

### Profiles

Each machine is one profile. It's auto-detected, or set with `-p` / `DOTFILES_PROFILE`:

| Profile | Detected by |
| --- | --- |
| `windows` | `$OS = Windows_NT` |
| `termux` | `$TERMUX_VERSION` or `/data/data/com.termux` |
| `pve` | `/etc/pve` exists |
| `fedora` | `ID=fedora` in `/etc/os-release` |
| `204` | Hostname contains `204`; otherwise set `DOTFILES_PROFILE=204` in the LXC's `.bashrc` |

### What gets compared

The mapping is in [`sync.tsv`](sync.tsv), one line per file: profiles, repo path, live path. A repo path ending in `/` means "every file in this folder", so a new script in `~/.config/hypr/scripts/` shows up as `missing repo`. **Add a line there when you add a file to the repo.**

Line endings (CRLF / LF) and a UTF-8 BOM are ignored, because Git can check files out differently from the live copy without changing the config. "live is newer" / "repo is newer" compares modification times, so it's only a hint: a fresh `git clone` makes every repo file look new.

| Status | Meaning | Fix |
| --- | --- | --- |
| ✅ in sync | Same content | |
| ⚠️ differs | Content changed on one side | Copy live → repo and commit, or repo → live |
| ❌ missing live | In the repo, not on this machine | Install it, or drop the line from `sync.tsv` |
| ❌ missing repo | On this machine, not in the repo | Copy it in |

## Status by machine

Each section is written by `sync-check -u` on that machine. A section only changes when its own machine runs the check.

<!-- sync:fedora:start -->
### fedora

Checked 2026-12-16 22:38 on `abdur-fedora`: 27 in sync, 0 out of sync.

| Status | Repo | Live |
| --- | --- | --- |
| ✅ in sync | `shared/starship/starship.toml` | `~/.config/starship.toml` |
| ✅ in sync | `shared/ideavim/.ideavimrc` | `~/.ideavimrc` |
| ✅ in sync | `shared/jetbrains/Alt-keys.android-studio.xml` | `~/.config/Google/AndroidStudio2026.2.3/keymaps/Alt-keys.xml` |
| ✅ in sync | `shared/jetbrains/keymap.xml` | `~/.config/Google/AndroidStudio2026.2.3/options/linux/keymap.xml` |
| ✅ in sync | `shared/jetbrains/Alt-keys.intellij.xml` | `~/.config/JetBrains/IntelliJIdea2026.2/keymaps/Alt-keys.xml` |
| ✅ in sync | `shared/jetbrains/keymap.xml` | `~/.config/JetBrains/IntelliJIdea2026.2/options/linux/keymap.xml` |
| ✅ in sync | `linux/bash/fedora/.bashrc` | `~/.bashrc` |
| ✅ in sync | `linux/hyprland/hypr/hyprland.lua` | `~/.config/hypr/hyprland.lua` |
| ✅ in sync | `linux/hyprland/hypr/hypridle.conf` | `~/.config/hypr/hypridle.conf` |
| ✅ in sync | `linux/hyprland/hypr/hyprlock.conf` | `~/.config/hypr/hyprlock.conf` |
| ✅ in sync | `linux/hyprland/hypr/hyprpaper.conf` | `~/.config/hypr/hyprpaper.conf` |
| ✅ in sync | `linux/hyprland/hypr/KEYBINDS.md` | `~/.config/hypr/KEYBINDS.md` |
| ✅ in sync | `linux/hyprland/hypr/JETBRAINS.md` | `~/.config/hypr/JETBRAINS.md` |
| ✅ in sync | `linux/hyprland/hypr/scripts/clipboard.sh` | `~/.config/hypr/scripts/clipboard.sh` |
| ✅ in sync | `linux/hyprland/hypr/scripts/lock.sh` | `~/.config/hypr/scripts/lock.sh` |
| ✅ in sync | `linux/hyprland/hypr/scripts/powermenu.sh` | `~/.config/hypr/scripts/powermenu.sh` |
| ✅ in sync | `linux/hyprland/hypr/scripts/reopen.py` | `~/.config/hypr/scripts/reopen.py` |
| ✅ in sync | `linux/hyprland/hypr/scripts/screenshot.sh` | `~/.config/hypr/scripts/screenshot.sh` |
| ✅ in sync | `linux/hyprland/hypr/scripts/test-lock-password.py` | `~/.config/hypr/scripts/test-lock-password.py` |
| ✅ in sync | `linux/hyprland/hypr/scripts/toggle-input.sh` | `~/.config/hypr/scripts/toggle-input.sh` |
| ✅ in sync | `linux/hyprland/waybar/config.jsonc` | `~/.config/waybar/config.jsonc` |
| ✅ in sync | `linux/hyprland/waybar/style.css` | `~/.config/waybar/style.css` |
| ✅ in sync | `linux/hyprland/fuzzel/fuzzel.ini` | `~/.config/fuzzel/fuzzel.ini` |
| ✅ in sync | `linux/hyprland/mako/config` | `~/.config/mako/config` |
| ✅ in sync | `linux/hyprland/fcitx5/profile` | `~/.config/fcitx5/profile` |
| ✅ in sync | `linux/hyprland/fcitx5/config` | `~/.config/fcitx5/config` |
| ✅ in sync | `linux/hyprland/alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` |
<!-- sync:fedora:end -->

<!-- sync:windows:start -->
### windows

Checked 2026-12-28 15:47 on `Abdur-Laptop`: 5 in sync, 2 out of sync.

| Status | Repo | Live |
| --- | --- | --- |
| ⚠️ differs (repo is newer) | `shared/starship/starship.toml` | `~/.config/starship.toml` |
| ✅ in sync | `shared/vscode/settings.json` | `~/AppData/Roaming/Code/User/settings.json` |
| ✅ in sync | `shared/vscode/keybindings.json` | `~/AppData/Roaming/Code/User/keybindings.json` |
| ✅ in sync | `windows/powershell/profile.ps1` | `~/.config/powershell/profile.ps1` |
| ✅ in sync | `windows/powershell/Microsoft.PowerShell_profile.ps1` | `~/OneDrive/Dokumen/PowerShell/Microsoft.PowerShell_profile.ps1` |
| ✅ in sync | `windows/powershell/Microsoft.PowerShell_profile.ps1` | `~/OneDrive/Dokumen/WindowsPowerShell/Microsoft.PowerShell_profile.ps1` |
| ⚠️ differs (live is newer) | `windows/windows-terminal/settings.json` | `~/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json` |
<!-- sync:windows:end -->
