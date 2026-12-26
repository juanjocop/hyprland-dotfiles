-- Lo que usamos hoy sobre ML4W: decoración "Juanjo", ventanas y animaciones por defecto de ML4W.
hl.config({
    general = {
        gaps_in = 10, gaps_out = 20, border_size = 2,
        col = {
            active_border = { colors = { COLOR.primary, COLOR.outline }, angle = 90 },
            inactive_border = COLOR.outline,
        },
    },
    decoration = {
        rounding = 10, rounding_power = 2,
        active_opacity = 1.0, inactive_opacity = 0.9, fullscreen_opacity = 1.0,
        shadow = { enabled = true, range = 20, render_power = 2, color = "rgba(00000040)" },
        blur = { enabled = false },
    },
})
hl.curve("md3_decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("md3_accel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "md3_decel", style = "popin 60%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "md3_accel", style = "popin 60%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "md3_decel" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "menu_decel", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "md3_decel", style = "slidevert" })
