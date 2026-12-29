#!/usr/bin/env bash
# aplicar.sh          despliega la sesión de prueba Hyprland + Noctalia en ~/.config
# aplicar.sh --check  solo compara repo ↔ vivo (sale con 1 si difieren)
# No toca nada de ML4W. La entrada de login va aparte porque pide root: ver README.md.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
HYPR="$HOME/.config/hypr-noctalia"
SHELL_DIR="$HOME/.config/noctalia-juanjo/noctalia"
# Lo propio de este equipo (pantallas, bloqueo, carpetas). Opcional: sin carpeta no se toca nada.
EQUIPO="$ROOT/equipos/$(uname -n)"
DE_EQUIPO=("monitores-local.lua:$HYPR" "30-equipo.toml:$SHELL_DIR")
# Generados o propios de cada equipo: ni se copian, ni se borran, ni cuentan como diferencia.
EXC=(--exclude=colores.lua --exclude=colores.conf --exclude=monitores-local.lua --exclude=20-aspecto.toml --exclude=palettes)
# La plantilla se llama igual que el fichero generado; en shell/ sí hay que copiarla.
EXC_SHELL=(--exclude=20-aspecto.toml --exclude=30-equipo.toml --exclude=palettes)

if [[ "${1:-}" == --check ]]; then
    malo=0
    d=$(rsync -rlcni --delete "${EXC[@]}" "$ROOT/hypr/" "$HYPR/" 2>&1) || malo=1
    s=$(rsync -rlcni --delete "${EXC_SHELL[@]}" "$ROOT/shell/" "$SHELL_DIR/" 2>&1) || malo=1
    [[ -n "$d$s" ]] && { printf '✘  repo ≠ vivo:\n%s\n%s\n' "$d" "$s"; malo=1; }
    for par in "${DE_EQUIPO[@]}"; do
        f="${par%%:*}"
        [[ -f "$EQUIPO/$f" ]] || continue
        cmp -s "$EQUIPO/$f" "${par#*:}/$f" || { echo "✘  repo ≠ vivo: $f (de este equipo)"; malo=1; }
    done
    for f in "bin/hyprland-noctalia" "share/wayland-sessions/hyprland-noctalia.desktop"; do
        cmp -s "$ROOT/sesion/$(basename "$f")" "/usr/local/$f" || echo "ℹ  /usr/local/$f sin instalar o distinto"
    done
    ((malo)) || echo "✔  repo y vivo iguales"
    exit "$malo"
fi

mkdir -p "$HYPR" "$SHELL_DIR" "$HOME/.local/state/noctalia-juanjo"
rsync -a --delete "${EXC[@]}" "$ROOT/hypr/" "$HYPR/"
rsync -a --delete "${EXC_SHELL[@]}" "$ROOT/shell/" "$SHELL_DIR/"
for par in "${DE_EQUIPO[@]}"; do
    f="${par%%:*}"
    if [[ -f "$EQUIPO/$f" ]]; then cp -f "$EQUIPO/$f" "${par#*:}/$f"; fi
done
# Reponer el aspecto elegido, por si su .toml ha cambiado. Sin firma de Hyprland: no recarga ML4W.
env -u HYPRLAND_INSTANCE_SIGNATURE NOCTALIA_CONFIG_HOME="$HOME/.config/noctalia-juanjo" \
    "$HYPR/scripts/aspecto.sh" "$("$HYPR/scripts/aspecto.sh")" >/dev/null
echo "✔  desplegado (aspecto: $("$HYPR/scripts/aspecto.sh"))"
