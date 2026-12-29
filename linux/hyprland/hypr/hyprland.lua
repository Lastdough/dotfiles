-- ============================================================================
--  Hyprland 0.57 config: i3-style keybinds (default i3 layout, Mod = Super)
--  Cheat sheet:   Super + F1        (or read ~/.config/hypr/KEYBINDS.md)
--  IDE keys:      Super + F2        (IntelliJ / Android Studio, JETBRAINS.md)
--  Check config:  Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
--  Wiki:          https://wiki.hypr.land/configuring/
-- ============================================================================


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "alacritty"
local fileManager = "nautilus"
local menu        = "fuzzel"
local hyprDir     = os.getenv("HOME") .. "/.config/hypr"

-- Colors (shared look with waybar / fuzzel / mako / hyprlock)
local accent  = "rgba(89b4faee)"   -- blue
local accent2 = "rgba(cba6f7ee)"   -- mauve
local muted   = "rgba(45475aaa)"


------------------
---- MONITORS ----
------------------

-- Laptop panel + anything you plug in. Run `hyprctl monitors` to see names.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Laptop panel turns off while an external monitor is plugged in, and comes
-- back when it's unplugged. Monitor rules only take effect on a config
-- reload, so hotplug events schedule a reload (after a short delay, so the
-- unplugged monitor has left the list) whenever the panel state is wrong.
-- Real external screens only: ignore the laptop panel, Hyprland's built-in
-- FALLBACK placeholder (exists when no real screen is on) and HEADLESS-* outputs.
local function is_external(name)
    return name ~= "eDP-1" and name ~= "FALLBACK" and not name:match("^HEADLESS")
end
local function external_connected()
    for _, m in ipairs(hl.get_monitors() or {}) do
        if is_external(m.name) then return true end
    end
    return false
end

-- Debug trail: $XDG_RUNTIME_DIR/hypr-panel.log (tmpfs, cleared on reboot)
local function panel_log(msg)
    local f = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-panel.log", "a")
    if f then f:write(os.date("%H:%M:%S "), msg, "\n"); f:close() end
end

if external_connected() then
    hl.monitor({ output = "eDP-1", disabled = true })
else
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 2 })
end

local function panel_check()
    local panel_on = false
    for _, m in ipairs(hl.get_monitors({ all = true }) or {}) do
        if m.name == "eDP-1" then panel_on = m.enabled end
    end
    local names = {}
    for _, m in ipairs(hl.get_monitors() or {}) do names[#names + 1] = m.name end
    local ext = external_connected()
    panel_log(("check: monitors=[%s] external=%s panel_on=%s"):format(
        table.concat(names, ","), tostring(ext), tostring(panel_on)))
    if panel_on == ext then   -- on with external, or off without
        panel_log("reloading config")
        hl.dispatch(hl.dsp.reload_config())
    end
end
local function panel_check_later()
    hl.timer(panel_check, { timeout = 500, type = "oneshot" })
end
hl.on("monitor.added",   panel_check_later)
hl.on("monitor.removed", panel_check_later)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Japanese input: fcitx5 + Anthy (ibus can't talk to Hyprland's input-method
-- protocol; GNOME keeps using ibus). Don't set GTK_IM_MODULE on Wayland.
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("SDL_IM_MODULE", "fcitx")

-- Prefer Wayland for Qt / Electron apps
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/libexec/hyprpolkitagent")
    hl.exec_cmd("nm-applet --indicator")
    -- fcitx5 is not started here: Super+Space starts it when needed (scripts/toggle-input.sh)
    hl.exec_cmd(hyprDir .. "/scripts/clipboard.sh watch")   -- clipboard history (cliphist)

    -- My apps (start minimized to the tray, same as in GNOME)
    hl.exec_cmd("insync start")
    hl.exec_cmd(os.getenv("HOME") .. "/.local/share/JetBrains/Toolbox/bin/jetbrains-toolbox --minimize")
end)


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,

        col = {
            active_border   = accent,
            inactive_border = muted,
        },

        resize_on_border = true,   -- drag window edges with the mouse
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 5,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 0.95,

        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 3,
            color        = 0xaa11111b,
        },

        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.1696,
            popups   = true,
        },
    },

    animations = {
        enabled = true,
    },

    -- Tiling that feels like i3:
    --   new windows go right/below the focused one,
    --   Super+H / Super+V choose the direction and it sticks until changed.
    dwindle = {
        preserve_split               = true,
        force_split                  = 2,
        permanent_direction_override = true,
    },

    master = {
        new_status = "master",
    },

    -- Tabbed containers (i3 "tabbed" = Hyprland "group")
    group = {
        col = {
            border_active   = accent,
            border_inactive = muted,
        },
        groupbar = {
            font_family = "Adwaita Sans",
            font_size   = 11,
            height      = 18,
            gradients   = true,
            rounding    = 6,
            text_color  = "rgba(1e1e2eff)",
            text_color_inactive = "rgba(cdd6f4ff)",
            col = {
                active   = "rgba(89b4faee)",
                inactive = "rgba(313244ee)",
            },
        },
    },

    binds = {
        movefocus_cycles_groupfirst = true,   -- Super+arrows also walks through tabs
        workspace_back_and_forth    = false,
    },

    misc = {
        force_default_wallpaper = 0,      -- hyprpaper draws the wallpaper
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        focus_on_activate       = true,
    },

    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },

    cursor = {
        hide_on_key_press = false,
    },
})

-- Animations (Hyprland defaults: smooth but quick)
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,   -- same as your GNOME setting
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

-- 3-finger swipe left/right switches workspace
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


---------------------
---- KEYBINDINGS ----
---------------------
-- i3 defaults. Everything here is also listed in KEYBINDS.md (Super + F1).

local mod = "SUPER"

local function key(k) return mod .. " + " .. k end

-- Launch / close ------------------------------------------------------------
hl.bind(key("Return"),         hl.dsp.exec_cmd(terminal))
hl.bind(key("D"),              hl.dsp.exec_cmd(menu))
hl.bind(key("SHIFT + Q"),      hl.dsp.window.close())

-- Super+Shift+T: launch the last closed app again (fresh start, not the old session).
-- Closed windows are logged to a file so the list survives config reloads.
hl.on("window.close", function(w)
    if not w or not w.class or w.class == "" or w.class == "cheatsheet" then return end
    if w.floating then   -- a dialog/popup of an app that's still open doesn't count
        for _, o in ipairs(hl.get_windows() or {}) do
            if o.pid == w.pid and o.address ~= w.address then return end
        end
    end
    local f = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-closed.log", "a")
    if f then f:write(w.class, "\n"); f:close() end
end)
hl.bind(key("SHIFT + T"),      hl.dsp.exec_cmd(hyprDir .. "/scripts/reopen.py"))

-- Focus: h j k l (vim style) and arrows ---------------------------------------
local dirs = {
    { "H", "left"  }, { "J", "down" }, { "K", "up"  }, { "L", "right" },
    { "left", "left" }, { "down", "down" }, { "up", "up" }, { "right", "right" },
}
for _, d in ipairs(dirs) do
    hl.bind(key(d[1]),             hl.dsp.focus({ direction = d[2] }))
    hl.bind(key("SHIFT + " .. d[1]), hl.dsp.window.move({ direction = d[2] }))
end

-- Split direction for the NEXT window (i3 "split h" / "split v") ------------
-- Super+Shift+V toggles where the next window opens: right <-> below.
-- (Sticks until toggled again, because of permanent_direction_override.)
local splitBelow = false
hl.bind(key("SHIFT + V"), function()
    splitBelow = not splitBelow
    hl.dispatch(hl.dsp.layout(splitBelow and "preselect d" or "preselect r"))
    hl.exec_cmd("notify-send -t 1000 Split '" .. (splitBelow and "Next window: below" or "Next window: right") .. "'")
end)
hl.bind(key("S"),         hl.dsp.layout("togglesplit"))   -- flip current split h <-> v

-- Layout modes --------------------------------------------------------------
hl.bind(key("F"),             hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(key("W"),             hl.dsp.group.toggle())     -- tabbed on/off
hl.bind(key("T"),             hl.dsp.group.toggle())     -- (same as W)
hl.bind(key("TAB"),           hl.dsp.group.next())       -- next tab
hl.bind(key("SHIFT + TAB"),   hl.dsp.group.prev())       -- previous tab
hl.bind(key("SHIFT + space"), hl.dsp.window.float({ action = "toggle" }))

-- Workspaces 1-10 (0 = 10). Shift moves the window and stays put, like i3.
for i = 1, 10 do
    local k = tostring(i % 10)
    hl.bind(key(k),             hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. k), hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Super + mouse wheel: next / previous workspace
hl.bind(key("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))

-- Scratchpad (i3: Mod+minus / Mod+Shift+minus)
hl.bind(key("minus"),         hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind(key("SHIFT + minus"), hl.dsp.window.move({ workspace = "special:scratchpad" }))

-- Mouse: Super + left drag = move, Super + right drag = resize (floating_modifier)
hl.bind(key("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Reload / exit -------------------------------------------------------------
hl.bind(key("SHIFT + C"), hl.dsp.reload_config())
hl.bind(key("SHIFT + R"), hl.dsp.reload_config())
hl.bind(key("SHIFT + E"), hl.dsp.exec_cmd(hyprDir .. "/scripts/powermenu.sh"))

-- Resize mode (i3: Mod+r, then j k l ; or arrows, Enter/Esc to leave) -------
hl.bind(key("R"), hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    local step = 10
    local r = { repeating = true }
    hl.bind("H",         hl.dsp.window.resize({ x = -step, y = 0, relative = true }), r) -- shrink width
    hl.bind("J",         hl.dsp.window.resize({ x = 0, y =  step, relative = true }), r) -- grow height
    hl.bind("K",         hl.dsp.window.resize({ x = 0, y = -step, relative = true }), r) -- shrink height
    hl.bind("L",         hl.dsp.window.resize({ x =  step, y = 0, relative = true }), r) -- grow width
    hl.bind("left",      hl.dsp.window.resize({ x = -step, y = 0, relative = true }), r)
    hl.bind("down",      hl.dsp.window.resize({ x = 0, y =  step, relative = true }), r)
    hl.bind("up",        hl.dsp.window.resize({ x = 0, y = -step, relative = true }), r)
    hl.bind("right",     hl.dsp.window.resize({ x =  step, y = 0, relative = true }), r)
    hl.bind("Return",    hl.dsp.submap("reset"))
    hl.bind("escape",    hl.dsp.submap("reset"))
    hl.bind(key("R"),    hl.dsp.submap("reset"))
end)

-- Extras (not in i3, but you'll want them) ----------------------------------
-- Cheat sheets toggle: press once to open, again to close.
-- If `less` is already showing the file, kill it (its window closes); otherwise open it.
-- The ^ anchor matters: without it pkill would also match (and kill) the sh -c running this line.
local function cheatsheet(file)
    local path = hyprDir .. "/" .. file
    return hl.dsp.exec_cmd("pkill -f '^less " .. path .. "' || " .. terminal .. " --class cheatsheet -e less " .. path)
end
hl.bind(key("F1"), cheatsheet("KEYBINDS.md"))
hl.bind(key("F2"), cheatsheet("JETBRAINS.md"))   -- IntelliJ / Android Studio keys
hl.bind(key("escape"), hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(key("E"),      hl.dsp.exec_cmd(fileManager))
hl.bind(key("V"),      hl.dsp.exec_cmd(hyprDir .. "/scripts/clipboard.sh"))   -- clipboard history
hl.bind(key("space"),  hl.dsp.exec_cmd(hyprDir .. "/scripts/toggle-input.sh"))   -- English <-> Japanese

-- Screenshots: Print = select area, Shift+Print = whole screen (saved + copied)
hl.bind("Print",         hl.dsp.exec_cmd(hyprDir .. "/scripts/screenshot.sh area"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(hyprDir .. "/scripts/screenshot.sh full"))

-- Laptop keys: volume, brightness, media
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Apps ask to "maximize" themselves; ignore that so tiling stays in control
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Small utility windows float instead of tiling
for _, cls in ipairs({
    "cheatsheet",
    "org.pulseaudio.pavucontrol",
    "nm-connection-editor",
    "hyprland-share-picker",
    "xdg-desktop-portal-gtk",
}) do
    hl.window_rule({
        name  = "float-" .. cls,
        match = { class = "^(" .. (cls:gsub("%.", "\\.")) .. ")$" },
        float = true,
    })
end

hl.window_rule({
    name  = "float-dialogs",
    match = { title = "^(Open File|Save File|Open Folder|Choose Files|Save As|Authentication Required)(.*)$" },
    float = true,
})

-- Blur behind the bar, launcher and notifications
for _, ns in ipairs({ "waybar", "launcher", "notifications" }) do
    hl.layer_rule({
        name  = "blur-" .. ns,
        match = { namespace = "^" .. ns .. "$" },
        blur  = true,
        ignore_alpha = 0.2,
    })
end
