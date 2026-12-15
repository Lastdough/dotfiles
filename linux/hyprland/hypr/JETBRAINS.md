INTELLIJ / ANDROID STUDIO SHORTCUTS      default Linux keymap
====================================================================
                                          press q to close, / to search

FIND ANYTHING
  Shift Shift              search everywhere
  Ctrl + Shift + a         find action (any menu command by name)
  Ctrl + n                 go to class
  Ctrl + Shift + n         go to file
  Ctrl + Alt + Shift + n   go to symbol
  Ctrl + e                 recent files       Ctrl + Shift + e  recent locations
  Ctrl + Tab               switcher (files + tool windows)
  Ctrl + f / r             find / replace in file
  Ctrl + Shift + f / r     find / replace in whole project

NAVIGATE CODE
  Ctrl + b  (Ctrl+click)   go to declaration (on a declaration: show usages)
  Ctrl + Alt + b           go to implementation
  Ctrl + u                 go to super method
  Ctrl + Shift + t         go to test  <->  class
  Alt + F7                 find usages
  Ctrl + F12               file structure (methods in this file)
  Ctrl + h                 type hierarchy     Ctrl + Alt + h  call hierarchy
  Ctrl + g                 go to line
  Ctrl + Alt + ← / →       back / forward
  Ctrl + Shift + Backspace last edit location
  Alt + ↑ / ↓              previous / next method
  F2 / Shift + F2          next / previous error

EDIT
  Ctrl + Space             completion          Ctrl + Shift + Space  smart
  Alt + Enter              quick fix / intention (the light bulb)
  Ctrl + p                 parameter info      Ctrl + q  quick docs
  Ctrl + d                 duplicate line      Ctrl + y  delete line
  Ctrl + /                 comment line        Ctrl + Shift + /  block comment
  Ctrl + w / Ctrl+Shift+w  grow / shrink selection
  Alt + j                  add next occurrence (multi-cursor)
  Ctrl + Alt + Shift + j   select all occurrences
  Alt + Shift + click      add a cursor
  Alt + Shift + ↑ / ↓      move line up / down
  Ctrl + Shift + Enter     complete statement (adds ; { } etc.)
  Ctrl + Shift + j         join lines          Ctrl + Shift + v  paste from history
  Alt + Insert             generate (constructor, getters, toString...)
  Ctrl + o / Ctrl + i      override / implement methods
  Ctrl + Alt + t           surround with (if, try, ...)
  Ctrl + Alt + l           reformat            Ctrl + Alt + o  optimize imports

REFACTOR
  Shift + F6               rename
  Ctrl + Alt + Shift + t   refactor this (menu of everything)
  Ctrl + Alt + v / m / c   extract variable / method / constant
  Ctrl + Alt + f / p       extract field / parameter
  F6                       move              Ctrl + F6  change signature

RUN & DEBUG
  Shift + F10 / Shift + F9 run / debug        Ctrl + F2  stop
  Ctrl + Shift + F10       run the thing under the cursor (test, main)
  Alt + Shift + F10        pick run configuration
  Ctrl + F9                build
  Ctrl + F8                toggle breakpoint
  F8 / F7 / Shift + F8     step over / into / out
  F9                       resume            Alt + F9  run to cursor
  Alt + F8                 evaluate expression

ANDROID STUDIO
  Ctrl + F10               apply changes and restart activity
  (Ctrl + Alt + F10        apply code changes: see warning below)

WINDOWS & GIT
  Alt + 1                  project tree        Esc  back to editor
  Alt + F12                terminal            Alt + 9  git log
  Ctrl + Shift + F12       hide all tool windows (big editor)
  Shift + Esc              hide current tool window
  Ctrl + k / Ctrl+Shift+k  commit / push       Ctrl + t  pull (update project)
  Alt + `                  git popup menu

IDEAVIM LAYER (~/.ideavimrc)   typing = IntelliJ, moving = Vim
  jj                       leave insert mode (Esc still works)
  Insert mode              every Ctrl/Alt/Shift key above works as normal
  Normal mode, Vim keeps:  Ctrl+d/u half page   Ctrl+o/i jump back/forward
                           Ctrl+r redo          Ctrl+v block select
                           Ctrl+h/j/k/l move between splits
                           (all other Ctrl keys above still do the IDE thing)
  y / p                    use the system clipboard (same as Ctrl+c / Ctrl+v)

  gd  gi  gs               declaration / implementation / super method
  gr  gR                   usages popup / find usages panel
  gt                       go to test        K  quick docs
  ]e [e   ]m [m   ]c [c    next/prev error / method / git change
  gcc  gc{motion}          comment line / selection
  cs"'  ds(  ysiw"         change quotes / delete parens / wrap word
  v…  then ( { [ " ' `     wrap the selection (like typing over a selection)
  v…  then Backspace       delete the selection and start typing (clipboard untouched)
  daa  cia                 delete / change a function argument

  Space Space              search everywhere   Space p  find action
  Space f / c / S          file / class / symbol
  Space e / l              recent files / recent locations
  Space g                  find in project     Space o  file structure
  Space a                  quick fix (Alt+Enter)
  Space r / R              rename / refactor menu
  Space m / i / n          reformat / optimize imports / generate
  Space x / d / X / q      run / debug / run this file / stop
  Space b                  toggle breakpoint
  Alt + Shift + q          close tab, any mode  (switch: Alt+Left/Right, Ctrl+Tab)
  Space w C / A / u        close other tabs / close all / reopen closed
  Space v / h              split right / split below
  Ctrl + h j k l           go to split left / down / up / right (normal mode)
  Space w m / o            move tab to other split / close other splits
  Space 1 / t / z          project tree / terminal / hide tool windows
  Space k / G              commit / git menu
  Space V                  reload ~/.ideavimrc

WARNING ON HYPRLAND
  Ctrl + Alt + F1…F12 switch to a text console (TTY), so these IDE keys
  don't work: Ctrl+Alt+F7 (show usages: use Alt+F7) and Ctrl+Alt+F10.
  Ended up on a black text screen? Press Ctrl + Alt + F2 (or F1) to come back.
  Change any key: Settings > Keymap (search by action name or by key).
