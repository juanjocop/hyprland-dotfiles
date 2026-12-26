-- Lo general (cursor, Qt, Electron, $BROWSER) ya lo pone uwsm desde ~/.config/uwsm/.
-- Aquí solo el perfil propio de Noctalia, para no pisar ~/.config/noctalia.
local HOME = os.getenv("HOME")
hl.env("NOCTALIA_CONFIG_HOME", HOME .. "/.config/noctalia-juanjo")
hl.env("NOCTALIA_STATE_HOME", HOME .. "/.local/state/noctalia-juanjo")
hl.env("PATH", HOME .. "/.local/bin:" .. HOME .. "/.cargo/bin:" .. os.getenv("PATH"))
