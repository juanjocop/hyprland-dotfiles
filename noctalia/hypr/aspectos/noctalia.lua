-- Lo que recomienda la documentación de Noctalia para Hyprland, sin retoques nuestros.
hl.config({
    general = {
        gaps_in = 5, gaps_out = 10, border_size = 2,
        col = { active_border = COLOR.primary, inactive_border = COLOR.outline },
    },
    decoration = {
        rounding = 20, rounding_power = 2,
        shadow = { enabled = true, range = 4, render_power = 3, color = 0xee1a1a1a },
        blur = { enabled = true, xray = true, size = 3, passes = 2, vibrancy = 0.1696 },
    },
})
