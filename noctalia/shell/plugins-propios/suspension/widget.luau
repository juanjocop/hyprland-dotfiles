--!nonstrict
-- El botón de suspensión del idle-guard de ML4W. La cafeína lo para todo; este solo la suspensión,
-- que es la que congela los procesos. Quien obedece la marca es suspender.sh.
local MARCA = (noctalia.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/noctalia-sin-suspension"

local function pintar()
    local desactivada = noctalia.fileExists(MARCA)
    barWidget.setGlyph(desactivada and "zzz-off" or "zzz")
    -- Destaca cuando está desactivada, que es lo que conviene no olvidarse. Mismo ámbar que actualizaciones.
    barWidget.setGlyphColor(desactivada and "#e8c07a" or "on_surface_variant")
    barWidget.setTooltip({
        { key = "Suspensión", value = desactivada and "DESACTIVADA" or "a los 30 min" },
        { key = "", value = desactivada and "Clic: reactivarla" or "Clic: desactivarla y dejar algo trabajando" },
    })
end

local function poner(desactivada)
    local ok, err
    if desactivada then
        ok, err = noctalia.writeFile(MARCA, "")
    elseif noctalia.fileExists(MARCA) then
        ok, err = noctalia.removeFile(MARCA)
    else
        ok = true
    end
    if not ok then
        noctalia.notifyError("Suspensión", "No se ha podido cambiar: " .. tostring(err))
    end
    -- Hay un botón por pantalla: que se enteren los demás.
    noctalia.state.set("desactivada", noctalia.fileExists(MARCA))
    pintar()
end

noctalia.state.watch("desactivada", pintar)

function onClick()
    poner(not noctalia.fileExists(MARCA))
end

-- Idempotente a propósito: con destino "all" llega una vez por pantalla.
function onIpc(evento)
    if evento == "desactivar" then
        poner(true)
    elseif evento == "activar" then
        poner(false)
    end
end

pintar()
