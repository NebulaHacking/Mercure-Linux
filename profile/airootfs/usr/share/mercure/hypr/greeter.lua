-- Écran de connexion : Hyprland au minimum, aucun raccourci
dofile("/usr/share/mercure/hypr/machine.lua")

hl.config({
    animations = { enabled = false },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true, disable_splash_rendering = true, background_color = 0xff14191a },
    input = { touchpad = { natural_scroll = true } },
})

hl.on("hyprland.start", function()
    -- Hyprland s'arrête avec l'écran de connexion, et greetd ouvre alors la session
    hl.exec_cmd("sh -c 'qs -p /etc/xdg/quickshell/mercure/greeter.qml; hyprctl dispatch \"hl.dsp.exit()\"'")
end)
