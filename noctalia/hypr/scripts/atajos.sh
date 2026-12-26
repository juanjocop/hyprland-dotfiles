#!/usr/bin/env bash
# Lista de atajos con buscador. Solo consulta: elegir una línea no ejecuta nada.
set -euo pipefail
hyprctl binds -j | jq -r '
  def mods: . as $m | [
    (if ($m/64|floor)%2==1 then "SUPER" else empty end),
    (if ($m/4|floor)%2==1 then "CTRL" else empty end),
    (if ($m/8|floor)%2==1 then "ALT" else empty end),
    (if $m%2==1 then "SHIFT" else empty end)];
  .[] | select(.description != "") | "\((.modmask|mods)+[.key]|join(" + "))  →  \(.description)"' |
    noctalia dmenu >/dev/null || true
