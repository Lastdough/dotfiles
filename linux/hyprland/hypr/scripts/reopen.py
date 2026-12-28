#!/usr/bin/python3
"""Super+Shift+T: launch the most recently closed app again (press again for the one before).

hyprland.lua appends the class of every closed window to $XDG_RUNTIME_DIR/hypr-closed.log.
This takes the last one off the list and starts the matching .desktop launcher.
"""
import fcntl
import os
import subprocess

from gi.repository import Gio

LOG = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "hypr-closed.log")


def find_launcher(cls, apps):
    """Match a window class to a .desktop id: by file name first, then StartupWMClass."""
    cls = cls.lower()
    matches = [a for a in apps if (a.get_id() or "").lower() == cls + ".desktop"]
    matches += [a for a in apps if (a.get_startup_wm_class() or "").lower() == cls]
    matches.sort(key=lambda a: a.get_nodisplay())  # prefer launchers shown in menus
    return matches[0].get_id() if matches else None


def pop_launcher():
    apps = [a for a in Gio.AppInfo.get_all() if hasattr(a, "get_startup_wm_class")]
    with open(LOG, "a+") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        f.seek(0)
        closed = f.read().splitlines()[-50:]
        launcher = None
        while closed and not launcher:  # skip windows that have no launcher
            launcher = find_launcher(closed.pop(), apps)
        f.truncate(0)
        f.write("".join(c + "\n" for c in closed))
    return launcher


launcher = pop_launcher()
if launcher:
    os.execvp("gtk-launch", ["gtk-launch", launcher])
subprocess.run(["notify-send", "-t", "1500", "Reopen", "No closed apps to reopen"])
