-- Lo que lanza una terminal se abre en el escritorio donde esté ella ahora, y sin quitar el foco: así una
-- sesión de Claude no llena de ventanas el escritorio donde trabajas. Sigue a la terminal si la mueves.
hl.config({ misc = { initial_workspace_tracking = 2 } })

-- Zen y Nautilus usan un solo proceso para todas sus ventanas, y Hyprland las mandaría siempre al
-- escritorio de quien abrió la primera, también las que pidas tú. Así que eso vale solo para las del
-- arranque: pasados unos segundos, las nuevas salen donde estés.
local MARGEN = 5000 -- ms
for _, clase in ipairs(UN_SOLO_PROCESO or { "app.zen_browser.zen", "org.gnome.Nautilus" }) do
    local function abiertas(menos)
        local n = 0
        for _, w in ipairs(hl.get_windows()) do
            if w.class == clase and w.address ~= menos then n = n + 1 end
        end
        return n
    end
    local aqui = hl.window_rule({
        name = "donde-estes-" .. clase,
        match = { class = "^(" .. clase:gsub("%.", "\\.") .. ")$" },
        workspace = "unset",
    })
    aqui:set_enabled(abiertas() > 0)
    hl.on("window.open", function(w)
        if w.class ~= clase then return end
        if aqui:is_enabled() then
            -- "unset" anula el escritorio pero no el modo silencioso: sin esto saldría sin el foco.
            hl.dispatch(hl.dsp.focus({ window = "address:" .. w.address }))
            return
        end
        hl.timer(function() aqui:set_enabled(abiertas() > 0) end, { timeout = MARGEN, type = "oneshot" })
    end)
    hl.on("window.close", function(w)
        if w.class == clase and abiertas(w.address) == 0 then aqui:set_enabled(false) end
    end)
end
