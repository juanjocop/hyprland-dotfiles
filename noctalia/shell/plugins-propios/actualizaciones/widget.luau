--!nonstrict
-- Sustituye al custom/updates de ML4W, con sus mismos umbrales: más de 25 pendientes, aviso; más
-- de 100, crítico. Sin nada pendiente, no ocupa sitio. Izquierdo: actualizar. Derecho: recontar.
local AVISO, CRITICO = 25, 100
local CADA_MS = 30 * 60 * 1000
local REINTENTO_MS = 60 * 1000

local dir = noctalia.pluginDir()
local n = nil -- { pacman, aur, flatpak } de la última cuenta buena
local contando = false

local function pintar()
    if n == nil then
        barWidget.setVisible(false)
        return
    end
    local total = n[1] + n[2] + n[3]
    local color = "primary"
    if total > CRITICO then
        color = "error"
    elseif total > AVISO then
        color = "#e8c07a" -- ámbar fijo: los tonos de la paleta apenas se distinguen del normal
    end
    barWidget.setGlyph("package")
    barWidget.setGlyphColor(color)
    barWidget.setColor(total > AVISO and color or "on_surface")
    barWidget.setText(tostring(total))
    barWidget.setTooltip({
        { key = "Pacman", value = tostring(n[1]) },
        { key = "AUR", value = tostring(n[2]) },
        { key = "Flatpak", value = tostring(n[3]) },
        { key = "", value = "Clic: actualizar · Derecho: recontar" },
    })
    barWidget.setVisible(total > 0)
end

local function contar()
    if contando then
        return
    end
    contando = noctalia.runAsync({ "bash", dir .. "/contar.sh" }, function(r)
        contando = false
        local a, b, c = string.match(r.stdout or "", "^(%d+) (%d+) (%d+)")
        if r.exitCode == 0 and a ~= nil then
            n = { tonumber(a), tonumber(b), tonumber(c) }
            noctalia.setUpdateInterval(CADA_MS)
        else
            -- Sin red (típico al encender): se conserva la cuenta anterior y se reintenta pronto.
            noctalia.setUpdateInterval(REINTENTO_MS)
        end
        pintar()
    end, 90000)
end

function update()
    contar()
end

function onClick()
    noctalia.runAsync({ "kitty", "--class", "actualizar-sistema", "bash", dir .. "/actualizar.sh" })
end

function onRightClick()
    contar()
end

-- actualizar.sh avisa al terminar.
function onIpc(evento)
    if evento == "recontar" then
        contar()
    end
end

pintar()
noctalia.setUpdateInterval(CADA_MS)
contar()
