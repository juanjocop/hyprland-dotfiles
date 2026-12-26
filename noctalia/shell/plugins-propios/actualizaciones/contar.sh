#!/usr/bin/env bash
# Imprime "<pacman> <aur> <flatpak>". Sale con 1 si no se ha podido consultar pacman (sin red).
# checkupdates usa su propia copia de la base de datos: no toca la del sistema ni pide permisos.
set -uo pipefail
pac=$(checkupdates 2>/dev/null); rc=$?
((rc == 0 || rc == 2)) || exit 1            # 2 = no hay nada pendiente
aur=$(paru -Qua 2>/dev/null | grep -v '\[ignored\]')
fla=$(flatpak remote-ls --updates --columns=ref 2>/dev/null)
lineas() { [[ -z "$1" ]] && echo 0 || wc -l <<<"$1"; }
echo "$(lineas "$pac") $(lineas "$aur") $(lineas "$fla")"
