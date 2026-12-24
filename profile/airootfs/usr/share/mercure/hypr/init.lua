-- Configuration Hyprland par défaut de Mercure Linux
local mod = "SUPER"
local function app(cmd) return hl.dsp.exec_cmd("uwsm app -- " .. cmd) end
local function shell(cmd) return hl.dsp.exec_cmd("qs -c mercure ipc call shell " .. cmd) end

dofile("/usr/share/mercure/hypr/machine.lua")   -- écran, curseur, cas de VirtualBox
hl.env("QT_QPA_PLATFORMTHEME", "xdgdesktopportal")

hl.on("hyprland.start", function()
    -- Les services et les applications lancées par D-Bus reçoivent les mêmes variables
    hl.exec_cmd("sh -c 'systemctl --user import-environment QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE LIBGL_ALWAYS_SOFTWARE QT_QUICK_BACKEND; systemctl --user start mercure-shell'")
end)

hl.config({
    general = {
        gaps_in = 5, gaps_out = 12, border_size = 1,
        col = { active_border = "rgba(9db9b2cc)", inactive_border = "rgba(ffffff1a)" },
        resize_on_border = true,
        layout = "dwindle",
    },
    decoration = {
        rounding = 14,
        shadow = { enabled = true, range = 24, render_power = 3, color = 0x66000000 },
        blur = { enabled = true, size = 6, passes = 3, vibrancy = 0.12 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true, disable_splash_rendering = true, allow_session_lock_restore = true, background_color = 0xff14191a },
    input = {
        follow_mouse = 1,
        touchpad = { natural_scroll = true },
    },
})

hl.curve("mercure", { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })
hl.animation({ leaf = "global",     enabled = true, speed = 3,   bezier = "mercure" })
hl.animation({ leaf = "windows",    enabled = true, speed = 3,   bezier = "mercure", style = "popin 92%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2,   bezier = "mercure" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "mercure", style = "slide" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Flou derrière les éléments du shell et du lanceur
-- (ignore_alpha : seul le verre est flouté, pas le vide autour)
hl.layer_rule({ name = "mercure-shell", match = { namespace = "^mercure-(bar|dock|launcher|panel|toasts|osd|auth)$" }, blur = true, ignore_alpha = 0.3, no_anim = true })

hl.window_rule({ name = "mercure-hub", match = { class = "^mercure-hub$" }, float = true, size = { 1080, 720 }, center = true })

hl.window_rule({ name = "mercure-installer", match = { class = "^(.*[Cc]alamares.*)$" }, float = true, size = { 1080, "min(900, monitor_h * 0.88)" }, center = true })

-- Applications
hl.bind(mod .. " + Return", app("kitty"))
hl.bind(mod .. " + space",  shell("launcher"))
hl.bind(mod .. " + N",      shell("panel"))
hl.bind(mod .. " + L",      shell("lock"))
hl.bind(mod .. " + E",      app("nautilus --new-window"))
hl.bind(mod .. " + B",      app("firefox"))
hl.bind(mod .. " + M",      app("mercure-hub"))
hl.bind("Print", hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | wl-copy'"))

-- Fenêtres
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", function()
    local w, m = hl.get_active_window(), hl.get_active_monitor()
    if not w or not m then return end
    local wasTiled = not w.floating
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    if wasTiled then   -- sinon la fenêtre garde la taille de l'écran
        hl.dispatch(hl.dsp.window.resize({ x = math.floor(m.width / m.scale * 0.6), y = math.floor(m.height / m.scale * 0.65), relative = false }))
        hl.dispatch(hl.dsp.window.center())
    end
end)
hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("uwsm stop"))
for _, d in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. d, hl.dsp.focus({ direction = d }))
end
for i = 1, 9 do
    hl.bind(mod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Touches multimédia
local media = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), media)
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), media)
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), media)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), media)
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"), { locked = true })
