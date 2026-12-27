#!/usr/bin/env bash
# Limpieza tras actualizar: huérfanos, restos de Flatpak y caché de pacman. Pregunta en cada paso y no
# marca nada por defecto. Se puede lanzar suelto. Va aparte de cachy-update porque ese quita los
# huérfanos todos o ninguno, y entre ellos suele haber herramientas en uso (rust, cmake, clang).
set -uo pipefail
titulo() { printf '\n\e[1;34m── %s ──\e[0m\n' "$1"; }
si() { local r; read -rp "$1 [s/N] " r; [[ "$r" =~ ^[sS]$ ]]; }

huerfanos() {
    local todos lista elegidos=() resto=() p
    mapfile -t todos < <(pacman -Qtdq)
    ((${#todos[@]})) || return 0
    titulo "Huérfanos: ${#todos[@]}"
    echo "Se instalaron como dependencia y ya no los pide ningún paquete. Pacman no sabe si los usas tú"
    echo "(compiladores, juegos): marca solo los que reconozcas como sobrantes."
    lista=$(LC_ALL=C pacman -Qi "${todos[@]}" | awk -F' *: ' '
        /^Name /{n=$2} /^Description /{d=$2} /^Installed Size/{printf "%-22s %11s  %s\n", n, $2, substr(d,1,55)}')
    if ! command -v gum >/dev/null; then
        printf '%s\n' "$lista" "" "Para quitar alguno: sudo pacman -Rns <nombre>"
        return 0
    fi
    # Intro sin marcar nada = no quitar ninguno. En gum 2 Espacio no marca (comprobado).
    mapfile -t elegidos < <(gum choose --no-limit --height 20 \
        --header "Tab o x marca · Ctrl+A todos · Intro confirma · Esc salta" <<<"$lista" | awk '{print $1}')
    if ((${#elegidos[@]})); then
        sudo pacman -Rns "${elegidos[@]}" || return 0
    else
        echo "No se quita ninguno."
    fi
    mapfile -t resto < <(pacman -Qtdq | grep -vxFf <(printf '%s\n' "${elegidos[@]}"))
    # Solo los que ya estaban en la lista: quitar unos puede dejar huérfanos nuevos que no se han visto.
    mapfile -t resto < <(printf '%s\n' "${resto[@]}" | grep -xFf <(printf '%s\n' "${todos[@]}"))
    ((${#resto[@]})) || return 0
    if si "¿Conservar los otros ${#resto[@]} y no volver a preguntar por ellos?"; then
        sudo pacman -D --asexplicit "${resto[@]}"
    fi
}

flatpaks() {
    command -v flatpak >/dev/null || return 0
    titulo "Flatpak: componentes sin uso"
    flatpak uninstall --unused   # si no sobra nada lo dice; si sobra, pregunta
}

cache() {
    local viejos sueltos
    viejos=$(paccache -dk2 2>/dev/null | sed -nE 's/.* ([0-9]+) candidates \(disk space saved: (.*)\)/\1 ficheros, \2/p')
    sueltos=$(paccache -duk0 2>/dev/null | sed -nE 's/.* ([0-9]+) candidates \(disk space saved: (.*)\)/\1 ficheros, \2/p')
    [[ -n "$viejos$sueltos" ]] || return 0
    titulo "Caché de paquetes descargados"
    [[ -n "$viejos" ]] && echo "Versiones viejas (se guardan las 2 últimas): $viejos"
    [[ -n "$sueltos" ]] && echo "De paquetes ya desinstalados: $sueltos"
    si "¿Borrarlos?" || return 0
    [[ -z "$viejos" ]] || sudo paccache -rk2
    [[ -z "$sueltos" ]] || sudo paccache -ruk0
}

pacnew() {
    local f
    f=$(pacdiff -o 2>/dev/null)
    [[ -n "$f" ]] || return 0
    titulo "Configuraciones nuevas por revisar (.pacnew)"
    printf '%s\n' "$f"
    echo "Aquí no se tocan. Para compararlas con las tuyas: sudo DIFFPROG='diff -u' pacdiff"
}

huerfanos
flatpaks
cache
pacnew
