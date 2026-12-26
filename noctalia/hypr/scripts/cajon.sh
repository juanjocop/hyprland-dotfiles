#!/usr/bin/env bash
# Mete la ventana activa en el cajón (special:magic) o la saca al espacio actual.
set -euo pipefail
if [[ "$(hyprctl activewindow -j | jq -r '.workspace.name')" == "special:magic" ]]; then
    ws=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .activeWorkspace.id')
    hyprctl dispatch "hl.dsp.window.move({ workspace = $ws })"
else
    hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:magic" })'
fi
