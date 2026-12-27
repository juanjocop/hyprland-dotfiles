#!/usr/bin/env python3
"""sin-parpadeo.py <orden...>: ejecuta la orden en un pty y hace que la terminal pinte cada tabla de golpe.

flatpak, en cada giro de la ruedecita, borra la tabla entera (ESC[0J) y la reescribe. kitty puede
pintar entre medias y la tabla parpadea. Aquí ese tramo va entre las marcas de "salida sincronizada"
(modo 2026), que flatpak no manda. El tramo acaba en ESC[6n: flatpak espera esa respuesta, así que la
marca de fin tiene que ir ANTES o se quedaría bloqueado."""
import fcntl, os, pty, re, select, signal, sys, termios

BORRA = re.compile(rb"(?:\x1b\[\d+;\d+H)?\x1b\[0?J")
FIN = re.compile(rb"\x1b\[6n|\x1b\[\?25h")
INICIO_SYNC, FIN_SYNC = b"\x1b[?2026h", b"\x1b[?2026l"
A_MEDIAS = re.compile(rb"\x1b(?:\[[\d;?]*)?$")   # secuencia cortada al final de una lectura
dentro = False


def filtrar(datos):
    global dentro
    out = b""
    while datos:
        m = (FIN if dentro else BORRA).search(datos)
        if not m:
            return out + datos
        out += datos[:m.start()] + (FIN_SYNC if dentro else INICIO_SYNC) + m.group()
        datos = datos[m.end():]
        dentro = not dentro
    return out


def tamano(*_):
    try:
        fcntl.ioctl(maestro, termios.TIOCSWINSZ, fcntl.ioctl(0, termios.TIOCGWINSZ, b"\0" * 8))
    except OSError:
        pass


def leer(fd):
    global maestro
    if maestro is None:
        maestro = fd
        tamano()
        signal.signal(signal.SIGWINCH, tamano)
    datos = os.read(fd, 65536)
    if not datos:
        return datos
    # Si la lectura acaba a mitad de una secuencia, se espera el resto un instante. Con select y no
    # con otro os.read a secas: pty pone fd en no bloqueante, y ese error lo toma por "ha terminado"
    # y cortaría la actualización a medias.
    while A_MEDIAS.search(datos) and select.select([fd], [], [], 0.05)[0]:
        try:
            mas = os.read(fd, 65536)
        except OSError:   # el programa acaba de cerrar; pty lo verá en la siguiente lectura
            break
        if not mas:
            break
        datos += mas
    return filtrar(datos)

maestro = None
# El tamaño se fija también antes de arrancar la orden: flatpak lo mira nada más empezar.
filas_cols = os.get_terminal_size(0) if os.isatty(0) else os.terminal_size((80, 24))
orden = ["sh", "-c", f'stty rows {filas_cols.lines} cols {filas_cols.columns}; exec "$@"', "sh", *sys.argv[1:]]
estado = pty.spawn(orden, leer)
os.write(1, FIN_SYNC)
sys.exit(os.waitstatus_to_exitcode(estado))
