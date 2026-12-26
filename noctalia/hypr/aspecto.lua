-- Carga el aspecto elegido con scripts/aspecto.sh. Los colores los genera Noctalia en colores.lua;
-- hasta la primera vez que arranca se usan estos.
local HOME = os.getenv("HOME")

COLOR = { primary = "rgba(a9c7ffff)", secondary = "rgba(bec6dcff)", outline = "rgba(44474eff)" }
local c = io.open(HOME .. "/.config/hypr-noctalia/colores.lua", "r")
if c then
    c:close()
    dofile(HOME .. "/.config/hypr-noctalia/colores.lua")
end

local nombre = "noctalia"
local f = io.open(HOME .. "/.local/state/noctalia-juanjo/aspecto", "r")
if f then
    nombre = f:read("l") or nombre
    f:close()
end
local existe = io.open(HOME .. "/.config/hypr-noctalia/aspectos/" .. nombre .. ".lua", "r")
if existe then existe:close() else nombre = "noctalia" end
require("aspectos." .. nombre)

-- Noctalia ya anima sus superficies: las animaciones de capa de Hyprland encima dan tirones.
local capas = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$"
hl.layer_rule({ name = "noctalia-sin-anim", match = { namespace = capas }, no_anim = true })
hl.layer_rule({
    name = "noctalia-blur",
    match = { namespace = capas },
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})
