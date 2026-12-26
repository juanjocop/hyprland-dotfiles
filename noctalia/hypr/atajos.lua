-- Las mismas teclas que en ML4W (conf/keybindings/default.lua), con Noctalia detrás.
-- La lista con descripciones sale con SUPER+CTRL+K.
local M = "SUPER"
local HOME = os.getenv("HOME")
local S = HOME .. "/.config/hypr-noctalia/scripts/"

local function cmd(teclas, orden, desc, extra)
    local o = extra or {}
    o.description = desc
    hl.bind(teclas, hl.dsp.exec_cmd(orden), o)
end
local function noct(teclas, orden, desc, extra) cmd(teclas, "noctalia msg " .. orden, desc, extra) end
local function app(teclas, orden, desc) cmd(teclas, "uwsm app -- " .. orden, desc) end
local function act(teclas, accion, desc, extra)
    local o = extra or {}
    o.description = desc
    hl.bind(teclas, accion, o)
end

-- Aplicaciones
app(M .. " + RETURN", "kitty", "Terminal")
app(M .. " + B", "app.zen_browser.zen", "Navegador")
app(M .. " + E", "nautilus --new-window", "Archivos")

-- Ventanas
act(M .. " + Q", hl.dsp.window.close(), "Cerrar ventana")
act(M .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), "Pantalla completa")
act(M .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), "Maximizar")
act(M .. " + T", hl.dsp.window.float({ action = "toggle" }), "Flotar ventana")
act(M .. " + ALT + T", function()
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    hl.dispatch(hl.dsp.window.pin())
end, "Flotar y fijar")
act(M .. " + J", hl.dsp.layout("togglesplit"), "Cambiar división")
act(M .. " + K", hl.dsp.layout("swapsplit"), "Intercambiar división")
act(M .. " + G", hl.dsp.group.toggle(), "Agrupar ventanas")
act(M .. " + mouse:272", hl.dsp.window.drag(), "Mover con el ratón", { mouse = true })
act(M .. " + mouse:273", hl.dsp.window.resize(), "Redimensionar con el ratón", { mouse = true })

local dirs = {
    { "left", "l", -100, 0, "izquierda" }, { "right", "r", 100, 0, "derecha" },
    { "up", "u", 0, -100, "arriba" }, { "down", "d", 0, 100, "abajo" },
}
for _, d in ipairs(dirs) do
    act(M .. " + " .. d[1], hl.dsp.focus({ direction = d[1] }), "Foco " .. d[5])
    act(M .. " + ALT + " .. d[1], hl.dsp.window.swap({ direction = d[2] }), "Intercambiar " .. d[5])
    act(M .. " + SHIFT + " .. d[1], hl.dsp.window.resize({ x = d[3], y = d[4], relative = true }),
        "Redimensionar " .. d[5], { repeating = true })
end

-- Espacios de trabajo
for i = 1, 10 do
    local k = tostring(i % 10)
    act(M .. " + " .. k, hl.dsp.focus({ workspace = i }), "Ir al espacio " .. i)
    act(M .. " + SHIFT + " .. k, hl.dsp.window.move({ workspace = i }), "Mover al espacio " .. i)
end
act(M .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Espacio siguiente")
act(M .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Espacio anterior")
act(M .. " + S", hl.dsp.workspace.toggle_special("magic"), "Mostrar el cajón")
cmd(M .. " + SHIFT + S", S .. "cajon.sh", "Meter o sacar del cajón")

-- Noctalia
noct(M .. " + SPACE", "panel-toggle launcher", "Lanzador")
noct(M .. " + CTRL + RETURN", "panel-toggle launcher", "Lanzador")
noct(M .. " + Tab", "window-switcher hold", "Selector de ventanas (soltar SUPER elige)")
noct(M .. " + V", "panel-toggle clipboard", "Portapapeles")
noct(M .. " + CTRL + E", "panel-toggle launcher /emo", "Emojis")
noct(M .. " + CTRL + S", "panel-toggle control-center", "Centro de control")
noct(M .. " + CTRL + C", "panel-toggle control-center calendar", "Calendario")
noct(M .. " + comma", "settings-toggle", "Ajustes de Noctalia")
noct(M .. " + CTRL + P", "panel-toggle session", "Apagar, reiniciar, salir")
noct(M .. " + CTRL + L", "session lock", "Bloquear")
noct(M .. " + CTRL + B", "bar-toggle", "Mostrar u ocultar la barra")
noct(M .. " + CTRL + W", "panel-toggle wallpaper", "Elegir fondo")
noct(M .. " + SHIFT + W", "wallpaper-random", "Fondo al azar")
noct(M .. " + ALT + W", "panel-toggle noctalia/mpvpaper:picker", "Fondo de vídeo")
noct(M .. " + SHIFT + H", "nightlight-force-toggle", "Luz nocturna a mano")
noct(M .. " + SHIFT + M", "theme-mode-toggle", "Claro u oscuro")
noct(M .. " + PRINT", "screenshot-region", "Captura de una zona")
noct(M .. " + ALT + S", "screenshot-region", "Captura de una zona")
noct(M .. " + ALT + F", "screenshot-fullscreen", "Captura de pantalla entera")
noct(M .. " + SHIFT + D", "dpms-on", "Encender pantallas (rescate)", { locked = true })
cmd(M .. " + CTRL + T", S .. "aspecto.sh siguiente", "Cambiar de aspecto")
cmd(M .. " + CTRL + K", S .. "atajos.sh", "Ver atajos")
cmd(M .. " + CTRL + R", "hyprctl reload", "Recargar Hyprland")

-- Cava: los mismos scripts del overlay
cmd(M .. " + SHIFT + C", HOME .. "/.config/ml4w-juanjo/scripts/cava-toggle.sh tile", "Cava en ventana")
cmd(M .. " + ALT + C", HOME .. "/.config/ml4w-juanjo/scripts/cava-toggle.sh bg", "Cava de fondo")

-- Teclas multimedia
local rep = function() return { locked = true, repeating = true } end
noct("XF86AudioRaiseVolume", "volume-up", "Subir volumen", rep())
noct("XF86AudioLowerVolume", "volume-down", "Bajar volumen", rep())
noct("XF86MonBrightnessUp", "brightness-up", "Subir brillo", rep())
noct("XF86MonBrightnessDown", "brightness-down", "Bajar brillo", rep())
noct("XF86AudioMute", "volume-mute", "Silenciar", { locked = true })
noct("XF86AudioMicMute", "mic-mute", "Silenciar micrófono", { locked = true })
noct("XF86AudioPlay", "media toggle", "Reproducir o pausar", { locked = true })
noct("XF86AudioPause", "media toggle", "Reproducir o pausar", { locked = true })
noct("XF86AudioNext", "media next", "Pista siguiente", { locked = true })
noct("XF86AudioPrev", "media previous", "Pista anterior", { locked = true })
