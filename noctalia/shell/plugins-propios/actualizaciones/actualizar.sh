#!/usr/bin/env bash
# Enseña lo pendiente y actualiza. A diferencia del de ML4W, sin --noconfirm: paru pregunta y se ve
# qué va a cambiar antes de aceptar.
source "$(dirname "$0")/pacman-pendientes.sh"
echo -e "\e[1;34m── Pacman ──\e[0m"; pendientes ventana; (($? == 1)) && echo "No se ha podido consultar."
echo -e "\n\e[1;34m── AUR ──\e[0m"; paru -Qua || true
echo -e "\n\e[1;34m── Flatpak ──\e[0m"; flatpak remote-ls --updates --columns=application,version || true
echo
read -rp "¿Actualizar ahora? [s/N] " r
if [[ "$r" =~ ^[sS]$ ]]; then
    paru -Syu && "$(dirname "$0")/sin-parpadeo.py" flatpak update
    echo
    [[ -d "/usr/lib/modules/$(uname -r)" ]] || echo -e "\e[1;33mSe ha actualizado el kernel: conviene reiniciar.\e[0m"
    read -rp "Terminado. Pulsa Intro para cerrar."
fi
noctalia msg plugin juanjocop/actualizaciones:barra all recontar >/dev/null 2>&1 || true
