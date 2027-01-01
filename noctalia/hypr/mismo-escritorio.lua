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

-- Hyprland busca la marca en /proc/<pid>/environ, y Chromium (el navegador de Claude) borra el suyo al
-- arrancar. Para esas ventanas se busca la terminal subiendo por los procesos padre: kitty mete cada
-- shell en un scope que lleva su pid en el nombre.
local function leer(ruta)
    local f = io.open(ruta, "rb")
    if not f then return "" end
    local texto = f:read("a")
    f:close()
    return texto or ""
end
local function terminal_de(pid)
    while pid and pid > 1 do
        local kitty = leer("/proc/" .. pid .. "/cgroup"):match("/kitty%-(%d+)%-%d+%.scope")
        if kitty then return tonumber(kitty) end
        pid = tonumber(leer("/proc/" .. pid .. "/status"):match("PPid:%s*(%d+)"))
    end
end
-- En window.open la nueva ya es la activa: la de antes hay que apuntarla en window.open_early.
local previa
hl.on("window.open_early", function() previa = hl.get_active_window() end)
hl.on("window.open", function(w)
    if leer("/proc/" .. w.pid .. "/environ"):find("HL_INITIAL_WORKSPACE_TOKEN=", 1, true) then return end
    -- Si estás en otra ventana del mismo programa, la nueva (un diálogo, Ctrl+N) es cosa tuya.
    if previa and previa.pid == w.pid then return end
    local kitty = terminal_de(w.pid)
    if not kitty then return end
    for _, t in ipairs(hl.get_windows()) do
        if t.pid == kitty then
            if t.workspace.name == w.workspace.name then return end
            local esta = "address:" .. w.address
            -- El foco se vuelve a repartir justo después de este evento: sin esto te llevaría a la ventana.
            hl.dispatch(hl.dsp.window.set_prop({ window = esta, prop = "no_focus", value = "1" }))
            hl.dispatch(hl.dsp.window.move({ window = esta, workspace = t.workspace.name, follow = false }))
            if previa then hl.dispatch(hl.dsp.focus({ window = "address:" .. previa.address })) end
            hl.timer(function()
                hl.dispatch(hl.dsp.window.set_prop({ window = esta, prop = "no_focus", value = "unset" }))
            end, { timeout = 100, type = "oneshot" })
            return
        end
    end
end)
