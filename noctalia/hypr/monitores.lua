hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Lo de cada equipo va en monitores-local.lua (no versionado, opcional).
local ruta = os.getenv("HOME") .. "/.config/hypr-noctalia/monitores-local.lua"
local f = io.open(ruta, "r")
if f then
    f:close()
    dofile(ruta)
end
