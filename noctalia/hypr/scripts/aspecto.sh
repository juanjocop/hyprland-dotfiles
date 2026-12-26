#!/usr/bin/env bash
# aspecto.sh [islas|juanjo|propuesta|noctalia|siguiente] — cambia el aspecto de Hyprland y de Noctalia a
# la vez y en caliente. Sin argumento, dice cuál está puesto.
set -euo pipefail
CONF="${NOCTALIA_CONFIG_HOME:-$HOME/.config/noctalia-juanjo}/noctalia"
ESTADO="$HOME/.local/state/noctalia-juanjo/aspecto"
TODOS=(islas juanjo propuesta noctalia)
actual="$(cat "$ESTADO" 2>/dev/null || echo noctalia)"
nuevo="${1:-}"
[[ -z "$nuevo" ]] && { echo "$actual"; exit 0; }
if [[ "$nuevo" == siguiente ]]; then
    nuevo="${TODOS[0]}"
    for i in "${!TODOS[@]}"; do
        [[ "${TODOS[$i]}" == "$actual" ]] && nuevo="${TODOS[$(((i + 1) % ${#TODOS[@]}))]}"
    done
fi
[[ -f "$CONF/aspectos/$nuevo.toml" ]] || { echo "no existe el aspecto '$nuevo' (hay: ${TODOS[*]})" >&2; exit 2; }
mkdir -p "$(dirname "$ESTADO")"
echo "$nuevo" >"$ESTADO"
cp -f "$CONF/aspectos/$nuevo.toml" "$CONF/20-aspecto.toml"   # Noctalia lo recarga solo
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then hyprctl reload >/dev/null || true; fi
echo "$nuevo"
