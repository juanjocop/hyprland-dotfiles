#!/usr/bin/env bash
# Lo lanza [idle.behavior.suspend] (10-base.toml) a los 30 min: suspende, salvo que el botón lo impida.
# La marca la pone widget.luau. Vive en tmpfs para que no sobreviva a un reinicio.
if [[ -e "${XDG_RUNTIME_DIR:-/run/user/$UID}/noctalia-sin-suspension" ]]; then
    logger -t noctalia-suspension "omitida: desactivada desde la barra"
    exit 0
fi
logger -t noctalia-suspension "suspendiendo por inactividad"
exec noctalia msg session lock-and-suspend
