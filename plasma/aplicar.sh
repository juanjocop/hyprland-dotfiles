#!/usr/bin/env bash
# aplicar.sh       deja Plasma a punto para la Gigabyte MO27Q2A (DP-1, QD-OLED) del sobremesa
# aplicar.sh --ver enseña lo que haría, sin tocar nada (vale desde cualquier sesión)
# Se lanza UNA vez dentro de Plasma: KWin y Plasma lo guardan. No toca Hyprland ni Noctalia.
set -euo pipefail

VER=0; [[ "${1:-}" == --ver ]] && VER=1
hacer() { if ((VER)); then printf '  %q' "$@"; echo; else "$@"; fi; }

[[ "$(uname -n)" == cachyos-equipaso ]] || { echo "Solo para el sobremesa."; exit 1; }
grep -aq MO27Q2A /sys/class/drm/card*-DP-1/edid || { echo "En la DP-1 no está la MO27Q2A."; exit 1; }
if ((!VER)) && [[ "${XDG_CURRENT_DESKTOP:-}" != *KDE* ]]; then
    echo "Hay que lanzarlo dentro de Plasma (o con --ver para ensayarlo)."; exit 1
fi

COPIA="$HOME/.local/state/plasma-oled/$(date +%Y%m%d-%H%M%S)"
hacer mkdir -p "$COPIA"
for f in kwinoutputconfig.json powerdevilrc plasmashellrc plasma-org.kde.plasma.desktop-appletsrc; do
    if [[ -f "$HOME/.config/$f" ]]; then hacer cp -p "$HOME/.config/$f" "$COPIA/"; fi
done

# Pantallas. Sin pedir el modo, KWin usaría el preferido del monitor, que es 60 Hz.
# HDR apagado en el escritorio: más brillo fijo es más desgaste. Para jugar, se activa en Preferencias.
hacer kscreen-doctor \
    output.DP-2.mode.2560x1440@144 output.DP-2.position.0,0 \
    output.DP-1.mode.2560x1440@280 output.DP-1.position.2560,0 output.DP-1.scale.1 \
    output.DP-1.hdrAndWcg.disable output.DP-1.vrrpolicy.automatic output.DP-1.brightness.40

# Panel: se esconde solo si está en la DP-1 (la que empieza en x=2560). En la ASUS se queda fijo.
hacer qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
    'panels().forEach(p => { if (screenGeometry(p.screen).x === 2560) p.hiding = "autohide"; });'

# Pantallas apagadas a los 5 min, como en Noctalia. La suspensión no se toca.
hacer kwriteconfig6 --file powerdevilrc --group AC --group Display --key TurnOffDisplayWhenIdle true
hacer kwriteconfig6 --file powerdevilrc --group AC --group Display --key TurnOffDisplayIdleTimeoutSec 300
hacer qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement \
    org.kde.Solid.PowerManagement.reparseConfiguration || echo "ℹ  los 5 min valdrán al volver a entrar"

if ((VER)); then echo "(ensayo: no se ha tocado nada)"; else echo "✔  hecho; copia previa en $COPIA"; kscreen-doctor -o; fi
