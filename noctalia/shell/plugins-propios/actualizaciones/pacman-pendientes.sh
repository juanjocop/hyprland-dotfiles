# Se carga con `source`. pendientes <base>: lista lo pendiente de pacman; 0 = hay, 2 = no hay, 1 = error.
# Reintenta porque los repos de CachyOS dan a ratos "signature ... is invalid" al sincronizar (medido
# el 2026-12-27: 1 de cada 5, también en serie) y checkupdates solo dice "Cannot fetch updates".
# Cada uso lleva su base: checkupdates borra al salir el db.lck de la suya, aunque sea de otro.
pendientes() {
    local salida rc i
    for i in 1 2 3 4; do
        salida=$(CHECKUPDATES_DB="${XDG_RUNTIME_DIR:-/tmp}/actualizaciones-$1" checkupdates 2>/dev/null)
        rc=$?
        ((rc == 1)) || break
        sleep 2
    done
    [[ -z "$salida" ]] || printf '%s\n' "$salida"
    return "$rc"
}
