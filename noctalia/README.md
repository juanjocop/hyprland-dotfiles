# Sesión de prueba: Hyprland + Noctalia

Hyprland con configuración propia y [Noctalia](https://docs.noctalia.dev) 5.8 como barra, lanzador,
notificaciones, bloqueo e inactividad. Convive con ML4W sin compartir ficheros: es una entrada más
en el login. En prueba en el **portátil** desde el 2026-12-26 y en el **sobremesa** desde el 2026-12-29.

## Uso

```bash
noctalia/aplicar.sh            # despliega en ~/.config/hypr-noctalia y ~/.config/noctalia-juanjo
noctalia/aplicar.sh --check    # compara repo ↔ vivo
noctalia/probar.sh             # la abre en una ventana, sin cerrar la sesión actual
```

Entrada de login (una vez, pide contraseña), desde la raíz del repo:

```bash
sudo install -Dm755 noctalia/sesion/hyprland-noctalia /usr/local/bin/hyprland-noctalia
sudo install -Dm644 noctalia/sesion/hyprland-noctalia.desktop /usr/local/share/wayland-sessions/hyprland-noctalia.desktop
```

> `probar.sh` no recibe teclado ni ratón si no lo miras, así que a los 30 min **suspendería el equipo
> de verdad**. Activa la cafeína dentro si lo vas a dejar abierto.

## Lo propio de cada equipo

`equipos/<hostname>/` (opcional) se despliega encima de lo común: `monitores-local.lua` con las pantallas y
`30-equipo.toml` con lo de Noctalia, que se lee el último. El portátil no tiene carpeta: lo común ya
lleva sus valores. En el sobremesa cambian las dos pantallas y su reparto de escritorios (1-4 en la
Gigabyte, 5-8 en la ASUS), las posiciones del bloqueo, la carpeta de vídeos y el cuidado del OLED (DP-1):
barra que se esconde y pantallas apagadas a los 5 min. Tras tocar `monitores-local.lua` y desplegar hay
que recargar con `SUPER+CTRL+R`: Hyprland no vigila ese fichero.

## Aspectos

`SUPER+CTRL+T` cambia de aspecto en caliente (Hyprland y Noctalia a la vez):

| Aspecto | Qué es |
|---|---|
| `islas` | Evolución de `juanjo`: cápsulas agrupadas por función, acento en los iconos y desenfoque |
| `noctalia` | Barra y paleta de serie, y los ajustes de Hyprland de su documentación |
| `juanjo` | Lo que usamos sobre ML4W: barra flotante en cápsulas, huecos 10/20, sin desenfoque |
| `propuesta` | Barra pegada al borde, huecos 4/8, desenfoque tras la terminal, inactivas atenuadas |

## Atajos

Los de ML4W, en `hypr/atajos.lua`; `SUPER+CTRL+K` los lista. Cambian respecto a ML4W:
`SUPER+SPACE` abre el lanzador, `SUPER+coma` los ajustes y `SUPER+ALT+W` el fondo de vídeo.

Sin equivalente por ahora: extraer texto (`SUPER+ALT+A`), modo juego (`SUPER+ALT+G`), quitar
animaciones (`SUPER+SHIFT+A`), flotar todo (`SUPER+SHIFT+T`) y cerrar todas las instancias
(`SUPER+SHIFT+Q`).

## Botón de actualizaciones

Widget propio (`shell/plugins-propios/actualizaciones`), equivalente al `custom/updates` de ML4W:
cuenta pacman, AUR y Flatpak cada 30 min, sale en ámbar con más de 25 y en rojo con más de 100, y
desaparece si no hay nada. Clic: abre una terminal que enseña lo pendiente y pregunta antes de
actualizar. Clic derecho: recontar. flatpak pasa por `sin-parpadeo.py`: en cada giro de la
ruedecita borra y reescribe su tabla, y kitty llegaba a pintarla vacía.

Al terminar ofrece **limpiar** (`limpiar.sh`, también se puede lanzar suelto): huérfanos a elegir uno a
uno, componentes de Flatpak sin uso, caché de pacman dejando las 2 últimas versiones, y aviso de
`.pacnew`. No se usa `cachy-update` porque quita los huérfanos todos o ninguno, y en el portátil
aparecían como tales `rust`, `cmake` y `clang21`. Se descartó el plugin `arch-updater` de la comunidad: 4.700
líneas, instala reglas de polkit en `/etc` y no cambia de color según la cantidad.

## Botón de suspensión

Widget propio (`shell/plugins-propios/suspension`), equivalente al interruptor 󰤄 de ML4W: desactiva
**solo la suspensión automática** de los 30 min, para dejar algo trabajando; el bloqueo y el apagado
de pantallas siguen igual. La cafeína, en cambio, lo para todo. En ámbar y tachado: desactivada.

La suspensión de `[idle]` no usa la acción de serie sino `suspender.sh`, que mira la marca
`$XDG_RUNTIME_DIR/noctalia-sin-suspension` que pone el botón. La marca se borra al cerrar sesión o
reiniciar, a propósito. No se usa `config-set` porque lo guardaría en `settings.toml` para siempre.
Suspender a mano sigue funcionando. Para saber si se suspendió o se omitió:
`journalctl -t noctalia-suspension`.

## Lo que no es evidente

- **Los Ajustes de Noctalia ganan al repo.** Se guardan en
  `~/.local/state/noctalia-juanjo/noctalia/settings.toml`. Si algo del repo no hace efecto, está ahí.
- **Con dos pantallas, cada escritorio lleva la suya asignada** (`ESCRITORIOS`, en
  `monitores-local.lua`). Sin eso, cada recarga de Hyprland (también la que lanza Noctalia al cambiar los
  colores) se los lleva todos a la pantalla con el foco y la otra se queda con uno nuevo.
  Parece cosa del apagado de pantallas, pero no lo es (reproducido el 2027-01-01, Hyprland 0.57.2).
- **Lo que lanza una terminal se abre en el escritorio de esa terminal**, sin quitar el foco
  (`hypr/mismo-escritorio.lua`). Solo cuenta en terminales abiertas con `SUPER+RETURN` después de activarlo.
  Zen y Nautilus usan un solo proceso: si ya están abiertos, sus ventanas nuevas salen donde estés,
  las pida quien las pida. Otra app así hay que añadirla a la lista de ese fichero.
  Chromium (el navegador de Claude) borra su entorno al arrancar y Hyprland no ve la marca: a esas ventanas
  se les busca la terminal por los procesos padre. Si el programa se queda sin su padre, sale donde estés.
- **Las plantillas de color van apagadas a propósito.** kitty, gtk y btop son symlinks al árbol de
  ML4W: activarlas cambiaría la otra sesión. Igual con `sync_color_scheme` (dconf es común).
- **La terminal tiene carpeta propia** (`KITTY_CONFIG_DIRECTORY` → `~/.config/hypr-noctalia/kitty`):
  hereda la de ML4W y solo cambia colores y opacidad. Afecta a las terminales que se abran nuevas.
  Para las ya abiertas, `pkill -USR1 -x kitty` recarga la configuración sin cerrarlas.
- **Las cápsulas de la barra no deben bajar del 50 % de opacidad:** la regla `noctalia-blur` de
  `aspecto.lua` lleva `ignore_alpha = 0.5`, y por debajo se quedan sin desenfoque.
- **En `islas` los paneles van flotantes a propósito:** enganchados a la barra se quedan sin fondo (la
  barra tiene opacidad 0) y el texto de detrás se mezcla con el suyo. El de fondos de vídeo sigue así:
  su plugin fija `placement = "attached"` y no da opción de cambiarlo.
- **La pantalla de bloqueo lleva las posiciones del portátil** (`shell/15-bloqueo.toml`, `eDP-1`).
  Las del sobremesa van en `equipos/`. Si sus cambios no hacen efecto, es que Noctalia guardó `lockscreen_widgets` en `settings.toml`:
  hay que quitar esas tablas de ahí **con Noctalia cerrado**: si está abierto, las vuelve a escribir.
- **`probar.sh` se lleva el vídeo de fondo de la sesión real:** el plugin mpvpaper guarda su control
  en `~/.local/state/noctalia`, común a todas las instancias. Se recupera con
  `noctalia msg plugins disable noctalia/mpvpaper` y luego `enable`.
- **`probar.sh` también ensucia `settings.toml`:** guarda ahí las posiciones del bloqueo con la ventana
  como si fuera una pantalla (`WAYLAND-1`), y a partir de entonces ganan a las del repo. Al cerrar la
  prueba, quitar sus tablas `lockscreen_widgets`.
- **La batería que sale en el sobremesa es la del ratón:** sin batería propia, el widget enseña la del
  periférico con menos carga.
- **`hyprsunset.service` se para al entrar**, no se deshabilita: al volver a ML4W arranca solo.
- **El cava de fondo usa la paleta de ML4W**, así que puede no casar con la de Noctalia.
- **Leer la temperatura de la GTX 1060 no la mantiene despierta: nunca se duerme.** El driver tiene
  el apagado en caliente desactivado (`Runtime D3 status: Disabled by default` en
  `/proc/driver/nvidia/gpus/*/power`, medido el 2026-12-27).

## Quitarlo

```bash
sudo rm /usr/local/bin/hyprland-noctalia /usr/local/share/wayland-sessions/hyprland-noctalia.desktop
rm -r ~/.config/hypr-noctalia ~/.config/noctalia-juanjo ~/.local/state/noctalia-juanjo
```
