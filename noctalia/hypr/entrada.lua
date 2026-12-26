hl.config({
    input = {
        kb_layout = "es",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = true },
    },
})

hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "scroll_move", scale = 0.9 })
hl.gesture({ fingers = 4, direction = "pinchout", action = function()
    hl.dispatch(hl.dsp.window.fullscreen({ action = "set" }))
end })
hl.gesture({ fingers = 4, direction = "pinchin", action = function()
    hl.dispatch(hl.dsp.window.fullscreen({ action = "unset" }))
end })
