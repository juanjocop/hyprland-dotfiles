-- Sobremesa: ASUS MG278 (DP-2, izquierda) y Gigabyte MO27Q2A (DP-1, derecha, QD-OLED).
hl.monitor({ output = "DP-2", mode = "2560x1440@143.86", position = "0x0", scale = 1 })

-- La Gigabyte anuncia 60 Hz como modo preferido: sin pedir 280 se queda ahí. A 280 Hz por DP 1.4
-- necesita DSC, que debe estar activado en su menú (System > Other Settings).
-- Escritorio en SDR a propósito: el HDR entra solo a pantalla completa (render:cm_auto_hdr = 1).
-- vrr = 2 (solo a pantalla completa): los OLED parpadean con refresco variable.
hl.monitor({
    output = "DP-1",
    mode = "2560x1440@280",
    position = "2560x0",
    scale = 1,
    bitdepth = 10,
    cm = "srgb",
    vrr = 2,
})

-- Pantalla de cada escritorio (del 1 al 4 la Gigabyte, del 5 al 8 la ASUS); los usa comun.lua.
-- Del 9 en adelante salen donde esté el foco.
ESCRITORIOS = { "DP-1", "DP-1", "DP-1", "DP-1", "DP-2", "DP-2", "DP-2", "DP-2" }
