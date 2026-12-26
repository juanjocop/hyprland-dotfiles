#!/usr/bin/env bash
# Imprime "<pacman> <aur> <flatpak>". Sale con 1 si no se ha podido consultar pacman (sin red).
set -uo pipefail
source "$(dirname "$0")/pacman-pendientes.sh"
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/actualizaciones.lock"
flock -w 60 9 || exit 1
pac=$(pendientes contar); rc=$?
((rc == 0 || rc == 2)) || exit 1
aur=$(paru -Qua 2>/dev/null | grep -v '\[ignored\]')
fla=$(flatpak remote-ls --updates --columns=ref 2>/dev/null)
lineas() { [[ -z "$1" ]] && echo 0 || wc -l <<<"$1"; }
echo "$(lineas "$pac") $(lineas "$aur") $(lineas "$fla")"
