-- Propuesta: más sitio para las ventanas y foco evidente sin bajar la opacidad del texto.
--   * huecos 4/8 en vez de 10/20: en 1080p se recuperan 24 px de ancho y de alto
--   * inactivas opacas y atenuadas un 8 %: se lee igual de bien y se ve cuál tiene el foco
--   * animaciones cortas (150-200 ms): se entiende el movimiento sin esperar por él
hl.config({
    general = {
        gaps_in = 4, gaps_out = 8, border_size = 2,
        col = { active_border = COLOR.primary, inactive_border = COLOR.outline },
    },
    decoration = {
        rounding = 12, rounding_power = 2,
        active_opacity = 1.0, inactive_opacity = 1.0, fullscreen_opacity = 1.0,
        dim_inactive = true, dim_strength = 0.08,
        shadow = { enabled = true, range = 12, render_power = 3, color = "rgba(00000055)" },
        blur = { enabled = true, size = 6, passes = 2, vibrancy = 0.17 },
    },
})
hl.curve("salida", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 2, bezier = "salida", style = "popin 90%" })
hl.animation({ leaf = "fade", enabled = true, speed = 1.5, bezier = "salida" })
hl.animation({ leaf = "border", enabled = true, speed = 2, bezier = "salida" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "salida", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2, bezier = "salida", style = "slidevert" })
