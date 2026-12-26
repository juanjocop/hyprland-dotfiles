-- Portadas de overlay/hypr/custom.lua; allí está el porqué de cada una.
hl.window_rule({ name = "code-oss-opacity", match = { class = "code-oss" }, opacity = "0.95 override 0.88 override" })
hl.window_rule({ name = "unreal-secundarias", match = { class = "^UnrealEditor$" }, float = true })
hl.window_rule({
    name = "unreal-principal",
    match = { class = "^UnrealEditor$", title = "^.* - Unreal Editor.*$" },
    tile = true,
})

hl.window_rule({
    name = "noctalia-ajustes",
    match = { class = "^(dev\\.)?noctalia\\.Noctalia(\\.Settings)?$" },
    float = true,
    size = { "monitor_w*0.60", "monitor_h*0.80" },
})
hl.window_rule({
    name = "utilidades",
    match = { class = "^(org\\.pulseaudio\\.pavucontrol|blueman-manager|nm-connection-editor|qt6ct|nwg-look)$" },
    float = true, center = true,
})
hl.window_rule({
    name = "actualizar-sistema",
    match = { class = "^actualizar-sistema$" },
    float = true, center = true, size = { "monitor_w*0.50", "monitor_h*0.60" },
})
hl.window_rule({
    name = "pip",
    match = { title = "^[Pp]icture.?[Ii]n.?[Pp]icture.*$" },
    float = true, pin = true, keep_aspect_ratio = true,
})
hl.window_rule({ name = "sin-maximizar", match = { class = ".*" }, suppress_event = "maximize" })
