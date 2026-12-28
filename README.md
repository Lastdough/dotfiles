# dotfiles

My terminal and desktop configs for Windows and Linux.

| Folder | What's in it |
| --- | --- |
| [`windows/`](windows/) | PowerShell 7 / 5.1 profile with a theme switcher, Windows Terminal settings. See [`windows/README.md`](windows/README.md). |
| [`linux/`](linux/) | Linux configs: bash, and the [Hyprland](linux/hyprland/) desktop on Fedora. Work in progress. |
| [`shared/`](shared/) | Configs used on both: [Starship](https://starship.rs) prompt, JetBrains keymap and IdeaVim, VS Code. |

## Layout

```bash
dotfiles/
├── SYNC.md                           sync status per machine
├── sync.tsv                          repo ↔ live file mapping
├── sync-check.sh / sync-check.ps1    check script (bash / PowerShell)
├── shared/
│   ├── starship/starship.toml        → ~/.config/starship.toml
│   ├── jetbrains/shortcuts-full.csv  every Linux IntelliJ shortcut: original, changed, VS Code
│   └── vscode/                       → %APPDATA%/Code/User/ (settings, keybindings)
├── windows/
│   ├── powershell/                   → ~/.config/powershell/ + $PROFILE stub
│   └── windows-terminal/settings.json
└── linux/
    ├── bash/<host>/.bashrc           → ~/.bashrc
    └── hyprland/                     → ~/.config/{hypr,waybar,fuzzel,mako,fcitx5}/
```

The files here are copies, not symlinks. After changing a live config, copy it back here and commit.

## Sync check

[`SYNC.md`](SYNC.md) shows, per machine, whether each live file still matches its copy here. Run `./sync-check.sh` (Linux, Termux, Git Bash) or `.\sync-check.ps1` (Windows PowerShell 5.1 / 7) to check, `-d` to see diffs, `-u` to update `SYNC.md`. The repo ↔ live mapping is in [`sync.tsv`](sync.tsv): add a line there when you add a file.

## Themes

Four themes, using the same palette keys across PowerShell, Starship, fzf, bat and Windows Terminal: **Catppuccin Mocha**, **Tokyo Night**, **Gruvbox Dark** and **Rosé Pine**. On Windows, `theme <name>` switches all of them at once. The Starship palettes live in [`shared/starship/starship.toml`](shared/starship/starship.toml). On Linux, change the `palette = '…'` line by hand.

## Line endings

[`.gitattributes`](.gitattributes) keeps Linux files (`*.sh`, `*.toml`, everything under `linux/`) as LF and PowerShell files as CRLF, whatever your `core.autocrlf` setting is. Linux scripts with CRLF line endings fail with `$'\r': command not found`.
