-- Evolución de "juanjo": huecos alineados con la barra, borde con degradado del fondo y desenfoque
-- detrás de la terminal (al 70 % y con vídeo debajo, sin él el texto compite con el fondo).
hl.config({
    general = {
        gaps_in = 5, gaps_out = 10, border_size = 2,
        col = {
            active_border = { colors = { COLOR.primary, COLOR.tertiary or COLOR.secondary }, angle = 45 },
            inactive_border = COLOR.outline,
        },
    },
    decoration = {
        rounding = 14, rounding_power = 2,
        active_opacity = 1.0, inactive_opacity = 1.0, fullscreen_opacity = 1.0,
        dim_inactive = true, dim_strength = 0.08,
        shadow = { enabled = true, range = 16, render_power = 3, color = "rgba(00000055)" },
        blur = { enabled = true, size = 6, passes = 2, vibrancy = 0.17 },
    },
})
hl.curve("salida", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 2.5, bezier = "salida", style = "popin 85%" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "salida" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "salida", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.5, bezier = "salida", style = "slidevert" })
