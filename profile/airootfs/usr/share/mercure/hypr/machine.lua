-- Réglages communs au bureau et à l'écran de connexion

-- VirtualBox : sa 3D virtuelle fait planter les applications, qui passent donc en
-- rendu logiciel. Sans effet sur un vrai PC.
local dmi = io.open("/sys/class/dmi/id/product_name")
local virtualbox = dmi ~= nil and dmi:read("l") == "VirtualBox"
if dmi then dmi:close() end

if virtualbox then
    hl.env("LIBGL_ALWAYS_SOFTWARE", "1")
    hl.env("XWAYLAND_NO_GLAMOR", "1")   -- sans quoi le pont X11 plante (Krita, LibreOffice, Steam)
    hl.env("QT_QUICK_BACKEND", "software")   -- 190 Mo au lieu de 580 pour le shell
    hl.monitor({ output = "", mode = "1920x1080", position = "auto", scale = 1 })
else
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
end

-- Clavier choisi à l'installation. Sans choix : suisse romand.
local function clavier()
    local f = io.open("/etc/X11/xorg.conf.d/00-keyboard.conf")
    local t = f and f:read("a") or ""
    if f then f:close() end
    local layout = t:match('"XkbLayout"%s+"([%w,_%-]+)"')
    if not layout then return "ch", "fr" end
    return layout, t:match('"XkbVariant"%s+"([%w,_%-]*)"') or ""
end
local layout, variant = clavier()
hl.config({ input = { kb_layout = layout, kb_variant = variant } })

hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
