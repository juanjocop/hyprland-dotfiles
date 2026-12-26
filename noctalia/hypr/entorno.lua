-- Lo general (cursor, Qt, Electron, $BROWSER) ya lo pone uwsm desde ~/.config/uwsm/.
-- Aquí solo el perfil propio de Noctalia, para no pisar ~/.config/noctalia.
local HOME = os.getenv("HOME")
hl.env("NOCTALIA_CONFIG_HOME", HOME .. "/.config/noctalia-juanjo")
hl.env("NOCTALIA_STATE_HOME", HOME .. "/.local/state/noctalia-juanjo")
-- La terminal con su propia carpeta: ~/.config/kitty es un symlink al árbol de ML4W.
hl.env("KITTY_CONFIG_DIRECTORY", HOME .. "/.config/hypr-noctalia/kitty")
hl.env("PATH", HOME .. "/.local/bin:" .. HOME .. "/.cargo/bin:" .. os.getenv("PATH"))
