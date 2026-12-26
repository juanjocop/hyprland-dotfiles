-- Comportamiento, igual en todos los aspectos.
hl.config({
    general = { layout = "dwindle", resize_on_border = true, allow_tearing = false },
    dwindle = { preserve_split = true },
    binds = { allow_workspace_cycles = true },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        initial_workspace_tracking = 1,
        on_focus_under_fullscreen = 1,
        -- Si el bloqueo de Noctalia muriera, deja que otro tome el relevo en vez de encerrarte.
        allow_session_lock_restore = true,
    },
})

-- Del 1 al 5 siempre a la vista en la barra, como en nuestra Waybar.
for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end
