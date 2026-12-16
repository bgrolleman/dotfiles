-- Hyprland 0.56+ Lua config. API stubs: /usr/share/hypr/stubs/hl.meta.lua
-- Wiki: https://wiki.hypr.land/Configuring/Start/

------------------
---- MONITORS ----
------------------

-- Same layout as kanshi/config: ultrawide on top, HDMI below it
hl.monitor({ output = "DP-1",     mode = "5120x1440@59.98", position = "0x0",       scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60",    position = "1600x1440", scale = 1 })
hl.monitor({ output = "",         mode = "preferred",       position = "auto",      scale = "auto" })

-- Workspaces 1-5 on the ultrawide, 6 on HDMI (otherwise ws1 lands on HDMI)
for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1", default = i == 1, persistent = true, layout = "master" })
end
hl.workspace_rule({ workspace = "6", monitor = "HDMI-A-1", default = true })

-- Ultrawide (DP-1) connected: main centered at 50% with 25% columns left/right, lone window
-- centered at ~60% width (3072/1440), roomy gaps.
-- Laptop only: main on the right at 65%, rest stacked in the left 35%, lone window full screen, tight gaps.
local function fit_to_screens()
    local ultrawide = false
    for _, m in ipairs(hl.get_monitors()) do
        if m.name == "DP-1" then ultrawide = true end
    end
    hl.config({
        general = { gaps_out = ultrawide and 20 or 5 },
        master  = ultrawide and { orientation = "center", mfact = 0.5 } or { orientation = "right", mfact = 0.65 },
        layout  = { single_window_aspect_ratio = ultrawide and { 32, 15 } or { 0, 0 } },
    })
end
fit_to_screens()
hl.on("monitor.added", fit_to_screens)
hl.on("monitor.removed", fit_to_screens)


-------------------
---- AUTOSTART ----
-------------------

local terminal    = "alacritty"
local fileManager = "nautilus"
local menu        = "noctalia msg panel-toggle launcher"
local webapp      = "/usr/bin/chromium --profile-directory=Default --app-id="

hl.on("hyprland.start", function ()
    -- ponytail: "splash" is a compositor notification, shown until noctalia's wallpaper is up
    hl.notification.create({ text = "Loading desktop…", timeout = 8000, font_size = 28 })
    hl.exec_cmd("noctalia")
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")

    -- Workspace 1: work (placed by the window rules below)
    hl.exec_cmd(webapp .. "dlgohinmglaoopaiplliaecdpmnepmga") -- Todoist
    hl.exec_cmd(webapp .. "fmgjjmmmlfnkbppncabfkddbjimcfncm") -- Gmail
    hl.exec_cmd(webapp .. "kjbdgfilnfhdoflbpgamdcdgpehopbep") -- Google Calendar
    hl.exec_cmd("chromium --new-window", { workspace = "1 silent" })

    -- Workspace 2: chat
    hl.exec_cmd(webapp .. "hnpfjngllnobngcgfapefoaidbinmjnm") -- WhatsApp
    hl.exec_cmd(webapp .. "nigookeodlehlnjcpdfifmophdcbjoma") -- Telegram
    hl.exec_cmd("discord")

    hl.dispatch(hl.dsp.focus({ workspace = 1 }))
end)

-- Web apps share one chromium process, so place them by class instead of exec rules
for class, ws in pairs({
    ["chrome-dlgohinmglaoopaiplliaecdpmnepmga-Default"] = 1, -- Todoist
    ["chrome-fmgjjmmmlfnkbppncabfkddbjimcfncm-Default"] = 1, -- Gmail
    ["chrome-kjbdgfilnfhdoflbpgamdcdgpehopbep-Default"] = 1, -- Google Calendar
    ["chrome-hnpfjngllnobngcgfapefoaidbinmjnm-Default"] = 2, -- WhatsApp
    ["chrome-nigookeodlehlnjcpdfifmophdcbjoma-Default"] = 2, -- Telegram
    discord = 2,
}) do
    hl.window_rule({ name = "ws-" .. class, match = { class = "^" .. class .. "$" }, workspace = ws .. " silent" })
end


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 5,
        border_size = 2,
        col = {
            active_border   = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
        shadow   = { range = 4, color = 0xee1a1a1a },
        blur     = { size = 3, passes = 1 },
    },
    dwindle = { preserve_split = true },
    master  = {
        new_status = "slave", -- new windows go to the side(s), main stays put
        slave_count_for_center_master = 2,
    },
    misc = { force_default_wallpaper = -1 },
})


---------------
---- INPUT ----
---------------

hl.config({ input = { kb_layout = "us", follow_mouse = 1 } })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))         -- dwindle only (HDMI)
hl.bind(mainMod .. " + Return", hl.dsp.layout("swapwithmaster")) -- master only: make focused window the main one

-- Ported from niri
hl.bind("ALT + Return",            hl.dsp.exec_cmd(terminal))
hl.bind("ALT + Space",             hl.dsp.exec_cmd(menu))
hl.bind("ALT + SHIFT + Space",     hl.dsp.exec_cmd("noctalia msg window-switcher"))
hl.bind(mainMod .. " + L",         hl.dsp.exec_cmd("noctalia msg session lock"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("noctalia msg panel-toggle session"))

-- Focus / move with ALT [+ SHIFT] + hjkl
for key, dir in pairs({ H = "left", L = "right", K = "up", J = "down" }) do
    hl.bind("ALT + " .. key,         hl.dsp.focus({ direction = dir }))
    hl.bind("ALT + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end
-- Resize with ALT + CTRL + hjkl (hold to repeat)
hl.bind("ALT + CTRL + H", hl.dsp.window.resize({ x = -175, y = 0,    relative = true }), { repeating = true })
hl.bind("ALT + CTRL + L", hl.dsp.window.resize({ x = 175,  y = 0,    relative = true }), { repeating = true })
hl.bind("ALT + CTRL + K", hl.dsp.window.resize({ x = 0,    y = -175, relative = true }), { repeating = true })
hl.bind("ALT + CTRL + J", hl.dsp.window.resize({ x = 0,    y = 175,  relative = true }), { repeating = true })
hl.bind("ALT + F", hl.dsp.window.fullscreen())

-- Tabbed stacks: ALT+G groups windows, ALT+Tab cycles through the group
hl.bind("ALT + G",   hl.dsp.group.toggle())
hl.bind("ALT + Tab", hl.dsp.group.next())

-- ALT + [1-9] switches workspace, ALT + SHIFT + [1-9] moves the window there
for i = 1, 9 do
    hl.bind("ALT + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind("ALT + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces, drag/resize windows with the mouse
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-- Media keys (volume/brightness repeat when held)
for key, cmd in pairs({
    XF86AudioRaiseVolume = "volume-up",     XF86AudioLowerVolume  = "volume-down",
    XF86MonBrightnessUp  = "brightness-up", XF86MonBrightnessDown = "brightness-down",
}) do
    hl.bind(key, hl.dsp.exec_cmd("noctalia msg " .. cmd), { locked = true, repeating = true })
end
for key, cmd in pairs({
    XF86AudioMute  = "volume-mute",  XF86AudioMicMute = "mic-mute",
    XF86AudioNext  = "media next",   XF86AudioPrev    = "media previous",
    XF86AudioPause = "media toggle", XF86AudioPlay    = "media toggle",
}) do
    hl.bind(key, hl.dsp.exec_cmd("noctalia msg " .. cmd), { locked = true })
end


----------------------
---- WINDOW RULES ----
----------------------

-- Ignore maximize requests from all apps
hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

hl.window_rule({ name = "move-hyprland-run", match = { class = "hyprland-run" }, move = "20 monitor_h-120", float = true })
