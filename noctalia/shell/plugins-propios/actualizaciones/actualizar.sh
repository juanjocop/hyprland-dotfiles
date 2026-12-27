#!/usr/bin/env bash
# Enseña lo pendiente, actualiza y ofrece limpiar. A diferencia del de ML4W, sin --noconfirm: paru
# pregunta y se ve qué va a cambiar antes de aceptar.
dir="$(dirname "$0")"
source "$dir/pacman-pendientes.sh"
echo -e "\e[1;34m── Pacman ──\e[0m"; pendientes ventana; (($? == 1)) && echo "No se ha podido consultar."
echo -e "\n\e[1;34m── AUR ──\e[0m"; paru -Qua || true
echo -e "\n\e[1;34m── Flatpak ──\e[0m"; flatpak remote-ls --updates --columns=application,version || true
echo
limpiar=1
read -rp "¿Actualizar ahora? [s/N] " r
if [[ "$r" =~ ^[sS]$ ]]; then
    if paru -Syu && "$dir/sin-parpadeo.py" flatpak update; then
        echo -e "\n\e[1;32mActualizado.\e[0m"
    else
        limpiar=0   # con una actualización a medias no se quita nada
        echo -e "\n\e[1;31mLa actualización no ha terminado bien. Se deja la limpieza para otro día.\e[0m"
    fi
    noctalia msg plugin juanjocop/actualizaciones:barra all recontar >/dev/null 2>&1 || true
fi
if ((limpiar)); then
    read -rp "¿Revisar qué se puede limpiar? [s/N] " r
    [[ "$r" =~ ^[sS]$ ]] && "$dir/limpiar.sh"
fi
[[ -d "/usr/lib/modules/$(uname -r)" ]] || echo -e "\n\e[1;33mSe ha actualizado el kernel: conviene reiniciar.\e[0m"
echo
read -rp "Terminado. Pulsa Intro para cerrar."
