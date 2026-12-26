#!/usr/bin/env bash
# aplicar.sh — despliega nuestro theme propio ml4w-glass-juanjo sobre el árbol de ML4W,
# lo fija como theme activo y relanza waybar. Ejecutar tras cada update de ML4W (por si el
# updater podó carpetas desconocidas) o tras editar el overlay. NUNCA se edita el vivo a mano.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.config"
THEME="ml4w-glass-juanjo"

# 1. Copiar nuestro theme (carpeta autocontenida) al árbol de waybar.
#    ~/.config/waybar es un symlink al árbol de ML4W → rsync escribe ahí (es lo que queremos).
rsync -a --delete "$ROOT/overlay/waybar/themes/$THEME/" \
                  "$DEST/waybar/themes/$THEME/"

# 2. Asegurar permiso de ejecución de nuestros scripts del theme en destino.
chmod +x "$DEST/waybar/themes/$THEME/scripts/"*.sh

# 3. Fijar nuestro theme como activo (formato /CARPETA;/CARPETA/VARIACIÓN).
echo "/$THEME;/$THEME/default" > "$DEST/ml4w/settings/waybar-theme.sh"

# 4. Relanzar waybar leyendo el theme activo (launch.sh) — no vale SIGUSR2 porque cambiamos
#    de theme, no solo de contenido.
"$DEST/waybar/launch.sh" >/dev/null 2>&1 &

# 5. Luz nocturna (hyprsunset): desplegar config con horario y arrancar el daemon vía systemd
#    (unit empaquetada, persistente en cada login). No es archivo de ML4W → cero deriva.
mkdir -p "$DEST/hypr"
cp -f "$ROOT/overlay/hypr/hyprsunset.conf" "$DEST/hypr/hyprsunset.conf"
systemctl --user enable hyprsunset.service >/dev/null 2>&1 || true
pkill -x hyprsunset 2>/dev/null || true          # matar instancia manual/antigua si la hay
systemctl --user restart hyprsunset.service       # recargar con el nuevo config

# 5b. Sustituir el toggle de ML4W (fichero suyo → se repone en cada update) por un shim que
#     delega en nuestro nightlight.sh. El original mataba el daemon con pkill, dejaba el
#     service muerto y de día no calentaba nada. Cubre el botón del cajón "tools" y SUPER+SHIFT+H.
cp -f "$ROOT/overlay/ml4w/scripts/ml4w-toggle-hyprsunset" "$DEST/ml4w/scripts/ml4w-toggle-hyprsunset"
chmod +x "$DEST/ml4w/scripts/ml4w-toggle-hyprsunset"

# 5c. Otro fichero de ML4W que sustituimos: ml4w-wallpaper. Su run_matugen decidía claro/oscuro
#     con una comparación NUMÉRICA contra el flag de gtk-3.0/settings.ini, y kde-gtk-config
#     (Plasma, viene con CachyOS) reescribe ese fichero dejando `true` en vez de `1` → el test
#     petaba y matugen regeneraba la paleta entera en CLARO. Nuestra copia acepta 1 y true.
cp -f "$ROOT/overlay/ml4w/scripts/ml4w-wallpaper" "$DEST/ml4w/scripts/ml4w-wallpaper"
chmod +x "$DEST/ml4w/scripts/ml4w-wallpaper"

# 5d. Icon theme de GTK. Los iconos de BANDEJA (nm-applet, blueman) no los pinta el CSS de
#     waybar: los sirve el icon theme de GTK. kde-gtk-config lo revierte a `breeze`, la variante
#     CLARA (trazos #232629) → iconos negros sobre la barra oscura. `breeze-dark` usa #fcfcfc.
#     No overlayeamos settings.ini entero porque lleva valores POR MÁQUINA (gtk-xft-dpi, cursor),
#     así que fijamos solo la clave. Waybar 0.15 no tiene `icon-theme` en el módulo tray, por eso
#     el arreglo es global y no acotado a la barra.
ICON_THEME="breeze-dark"
for gtkver in 3.0 4.0; do
  ini="$DEST/gtk-$gtkver/settings.ini"
  [[ -f "$ini" ]] || continue
  if grep -q '^gtk-icon-theme-name=' "$ini"; then
    sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=$ICON_THEME/" "$ini"
  else
    sed -i "/^\[Settings\]/a gtk-icon-theme-name=$ICON_THEME" "$ini"
  fi
done
gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME" 2>/dev/null || true

# 6. Fastfetch: logo rotativo. Desplegar nuestro config (fichero de ML4W → symlink al árbol,
#    se re-aplica tras cada update) y sincronizar las imágenes a un namespace propio fuera de
#    ML4W (~/.config/ml4w-juanjo/), que el updater nunca poda. fastfetch elige un PNG al azar
#    en cada arranque gracias al glob de logo.source.
cp -f "$ROOT/overlay/fastfetch/config.jsonc" "$DEST/fastfetch/config.jsonc"
mkdir -p "$DEST/ml4w-juanjo/fastfetch-logos"
rsync -a --delete "$ROOT/overlay/fastfetch/logos/" "$DEST/ml4w-juanjo/fastfetch-logos/"

# 7. Variante(s) de decoración propia(s). Fichero(s) nuevo(s) que ML4W no trae → se re-siembran
#    tras cada update. Aparecen solos en Appearance por su cabecera `-- name:`. El usuario las
#    selecciona desde la GUI (no forzamos conf/decoration.lua para no pelear con el picker).
mkdir -p "$DEST/hypr/conf/decorations"
cp -f "$ROOT"/overlay/hypr/conf/decorations/*.lua "$DEST/hypr/conf/decorations/"

# 8. Visualizador de audio (cava), en dos modos excluyentes: ventana (SUPER+SHIFT+C) y fondo
#    (SUPER+ALT+C). Piezas:
#    - config de cava del tile → ~/.config/cava/ (namespace propio, fuera de ML4W → cero deriva).
#    - config raw + widget Quickshell del fondo → ~/.config/ml4w-juanjo/ (namespace propio, ídem).
#    - script del toggle (ambos modos) → ~/.config/ml4w-juanjo/scripts/ (ídem).
#    - enlazador de audio → ídem. Sin él cava solo oye la salida predeterminada del arranque.
#    - custom.lua → hook oficial de ML4W (lo carga el último). Este SÍ cae dentro del árbol
#      de ML4W porque ~/.config/hypr es symlink → check.sh lo vigila por si un update lo poda.
mkdir -p "$DEST/cava" "$DEST/ml4w-juanjo/scripts" "$DEST/ml4w-juanjo/cava-bg" \
         "$DEST/ml4w-juanjo/quickshell/cavabg"
cp -f "$ROOT/overlay/cava/config" "$DEST/cava/config"
cp -f "$ROOT/overlay/ml4w-juanjo/cava-bg/cava-raw.conf" "$DEST/ml4w-juanjo/cava-bg/cava-raw.conf"
rsync -a --delete "$ROOT/overlay/ml4w-juanjo/quickshell/cavabg/" \
                  "$DEST/ml4w-juanjo/quickshell/cavabg/"
cp -f "$ROOT/overlay/ml4w-juanjo/scripts/cava-toggle.sh" "$DEST/ml4w-juanjo/scripts/cava-toggle.sh"
chmod +x "$DEST/ml4w-juanjo/scripts/cava-toggle.sh"
cp -f "$ROOT/overlay/ml4w-juanjo/scripts/cava-enlazar-audio.sh" \
      "$DEST/ml4w-juanjo/scripts/cava-enlazar-audio.sh"
chmod +x "$DEST/ml4w-juanjo/scripts/cava-enlazar-audio.sh"
cp -f "$ROOT/overlay/hypr/custom.lua" "$DEST/hypr/custom.lua"

# 8b. Todo lo que cuelga de hypridle. Cuatro piezas:
#     - despertar-pantallas.sh: encendido robusto al reanudar. La línea de serie disparaba
#       `dpms enable` una sola vez y a ciegas, y dejaba la pantalla en negro (issue #1).
#     - idle-guard.sh: guardián de la inactividad. Los on-timeout de bloqueo, apagado de
#       pantallas y suspensión pasan por él, para poder desactivarlos por separado desde el botón
#       de la barra sin tocar el config ni reiniciar el daemon. Ver cabecera del script.
#     - hypridle-vuelta.conf: config del DETECTOR DE VUELTA, un segundo hypridle que idle-guard.sh
#       lanza solo mientras las pantallas están apagadas, porque el on-resume del de la sesión se
#       pierde (hypridle#208). Va a nuestro namespace, como los scripts.
#     - hypridle.conf, que SÍ es fichero de ML4W (~/.config/hypr es symlink a su árbol) → se
#       repone en cada update, por eso check.sh lo vigila a 3 estados.
#     Los dos scripts van a nuestro namespace (~/.config/ml4w-juanjo/) → el updater nunca los
#     poda. El guardián NO va con los scripts del theme a propósito: hypridle depende de él y no
#     debe romperse si algún día se cambia de theme de waybar.
#     Con `mv` y NO con `cp` encima: el vigilante de idle-guard.sh es un bash que puede llevar horas
#     ejecutándose, y bash lee su script A TROZOS. Sobrescribir el fichero en el sitio (mismo
#     inodo) haría que al terminar siguiera leyendo el script NUEVO desde una posición del viejo, y
#     ejecutara un fragmento cualquiera. Con mv el proceso vivo conserva su inodo intacto.
for s in despertar-pantallas.sh idle-guard.sh; do
  cp -f "$ROOT/overlay/ml4w-juanjo/scripts/$s" "$DEST/ml4w-juanjo/scripts/.$s.nuevo"
  chmod +x "$DEST/ml4w-juanjo/scripts/.$s.nuevo"
  mv -f "$DEST/ml4w-juanjo/scripts/.$s.nuevo" "$DEST/ml4w-juanjo/scripts/$s"
done
cp -f "$ROOT/overlay/ml4w-juanjo/hypridle-vuelta.conf" "$DEST/ml4w-juanjo/hypridle-vuelta.conf"
cp -f "$ROOT/overlay/hypr/hypridle.conf" "$DEST/hypr/hypridle.conf"
# Relanzar hypridle para que lea el config nuevo, pero SOLO si ya estaba corriendo: aplicar.sh
# también debe poder ejecutarse desde un TTY sin sesión, y ahí no queremos dejar uno suelto.
# `-fx hypridle` y no `-x`: casa la línea de órdenes EXACTA, así que no toca al detector de vuelta
# (`hypridle -c …/hypridle-vuelta.conf`) si hay un apagado en curso.
if pgrep -fx hypridle >/dev/null; then
  pkill -fx hypridle || true
  sleep 1
  setsid hypridle >/dev/null 2>&1 < /dev/null &
fi

# 8c. Salida de audio HDMI: fijarla al monitor CON altavoces (ASUS MG278 = DP-2). La tarjeta de
#     la NVIDIA pone cada conector en un perfil distinto y el del DP-1 (sin altavoces) tiene MÁS
#     prioridad, así que WirePlumber caía ahí solo cada vez que el ASUS no estaba disponible al
#     elegir. La regla vive en el namespace de wireplumber (nada que ver con ML4W → cero deriva) y
#     casa por nombre de producto, así que en el portátil es un no-op. Detalle largo en el fichero.
mkdir -p "$DEST/wireplumber/wireplumber.conf.d"
wp_conf="wireplumber/wireplumber.conf.d/51-salida-hdmi-dp2.conf"
if ! cmp -s "$ROOT/overlay/$wp_conf" "$DEST/$wp_conf"; then
  cp -f "$ROOT/overlay/$wp_conf" "$DEST/$wp_conf"
  # Solo reiniciamos si el config cambió DE VERDAD: un restart corta el audio un instante y
  # aplicar.sh se ejecuta a menudo. Y solo si el servicio está vivo (aplicar.sh corre en TTY).
  if systemctl --user is-active --quiet wireplumber; then
    systemctl --user restart wireplumber || true
    # Red de seguridad. Los .conf de wireplumber.conf.d/ se fusionan en la config global: si a la
    # versión de WirePlumber de ESTE equipo no le gustara el fichero, el daemon no arranca y el
    # equipo se queda SIN AUDIO NINGUNO. Antes que eso, retirarlo y volver al estado anterior.
    if ! systemctl --user is-active --quiet wireplumber; then
      rm -f "$DEST/$wp_conf"
      systemctl --user restart wireplumber || true
      echo "⚠  WirePlumber no arrancó con $(basename "$wp_conf") → retirado y daemon restaurado."
      echo "   La salida HDMI no queda fijada; revisar 'journalctl --user -u wireplumber -n 30'."
    fi
  fi
fi

# 8d. Llavero para las apps Electron (Claude Desktop, VS Code, Chrome...). Dos piezas:
#     primero el portal Secret, que en Hyprland no lo mapeaba nadie; con él Chromium cifra las
#     cookies con clave real del llavero en vez de la ofuscación `v10` de clave fija. Detalle
#     largo en el propio fichero. Namespace ajeno a ML4W (~/.config/xdg-desktop-portal/) → cero
#     deriva. El llavero NO es el mismo en los dos equipos (sobremesa: KWallet; portátil:
#     gnome-keyring), así que hay un fichero por llavero y llavero.sh dice cuál toca.
xdp_conf="xdg-desktop-portal/hyprland-portals.conf"
llavero="$("$ROOT/llavero.sh")"
xdp_over="$ROOT/overlay/xdg-desktop-portal/hyprland-portals.$llavero.conf"
if [[ -z "$llavero" ]]; then
  # Sin sesión gráfica (TTY) puede no haber llavero vivo: mejor no tocar que apuntar al que no es.
  echo "ℹ  no detecto el llavero de este equipo  → portal Secret sin tocar"
elif ! cmp -s "$xdp_over" "$DEST/$xdp_conf"; then
  mkdir -p "$DEST/xdg-desktop-portal"
  cp -f "$xdp_over" "$DEST/$xdp_conf"
  # Solo si el servicio está vivo: aplicar.sh también debe poder correrse desde un TTY.
  # Reiniciar el frontend corta cualquier compartición de pantalla en curso, por eso se hace
  # únicamente cuando el config ha cambiado de verdad.
  if systemctl --user is-active --quiet xdg-desktop-portal; then
    systemctl --user restart xdg-desktop-portal || true
  fi
fi

#     ESTO es lo que arregla el login de Claude Desktop; el portal de arriba NO basta (probado:
#     con el portal puesto y sin este flag la app seguía en basic_text). El safeStorage de
#     Electron va por el os_crypt síncrono, que ignora el portal y elige backend a partir de
#     $XDG_CURRENT_DESKTOP (KDE→kwallet, GNOME→libsecret, cualquier otra cosa→basic_text).
#     "Hyprland" cae en "cualquier otra cosa" → basic_text → Electron devuelve
#     isEncryptionAvailable=false y la app NO guarda el token: login en CADA arranque.
#     Hay que decirle el backend a mano. Usamos gnome-libsecret (org.freedesktop.secrets →
#     ksecretd, ya desbloqueado en el login por PAM) y no kwallet6, porque el wallet de kwalletd6
#     arranca CERRADO y pediría contraseña.
#     El lanzador se REGENERA desde el del paquete en cada pase en vez de versionar una copia:
#     así un update de claude-desktop no nos deja un .desktop viejo. ~/.local/share gana sobre
#     /usr/share, de modo que el override sobrevive a las actualizaciones.
sys_desktop="/usr/share/applications/com.anthropic.Claude.desktop"
usr_desktop="$HOME/.local/share/applications/com.anthropic.Claude.desktop"
if [[ -f "$sys_desktop" ]]; then
  mkdir -p "$(dirname "$usr_desktop")"
  tmp_desktop=$(mktemp)
  sed -E 's|^Exec=claude-desktop\b|Exec=claude-desktop --password-store=gnome-libsecret|' \
      "$sys_desktop" > "$tmp_desktop"
  if ! cmp -s "$tmp_desktop" "$usr_desktop"; then
    mv -f "$tmp_desktop" "$usr_desktop"
    update-desktop-database "$(dirname "$usr_desktop")" >/dev/null 2>&1 || true
  else
    rm -f "$tmp_desktop"
  fi
fi

# 8e. Navegador por defecto: Zen (Flatpak), instalándolo si falta. El navegador se decide en TRES
#     sitios independientes y hay que alinearlos todos, o los enlaces se abren en uno u otro según
#     la app: las asociaciones XDG, $BROWSER (uwsm) y el ajuste de ML4W (SUPER+B y waybar).
#     Nada de esto es fatal: sin red o sin permisos se avisa y el resto del overlay sigue.
ZEN="app.zen_browser.zen"
if ! flatpak info --system "$ZEN" >/dev/null 2>&1; then
  if command -v flatpak >/dev/null; then
    echo "→  Instalando Zen desde Flathub (puede pedir contraseña)..."
    { flatpak remote-add --system --if-not-exists flathub \
        https://dl.flathub.org/repo/flathub.flatpakrepo \
      && flatpak install --system -y flathub "$ZEN"; } \
      || echo "⚠  no se pudo instalar Zen  → flatpak install flathub $ZEN y repetir ./aplicar.sh"
  else
    echo "⚠  flatpak NO instalado  → sudo pacman -S flatpak y repetir ./aplicar.sh (instalará Zen)"
  fi
fi
mkdir -p "$DEST/uwsm/env.d"
if ! cmp -s "$ROOT/overlay/uwsm/env.d/50-navegador" "$DEST/uwsm/env.d/50-navegador"; then
  cp -f "$ROOT/overlay/uwsm/env.d/50-navegador" "$DEST/uwsm/env.d/50-navegador"
  echo "ℹ  \$BROWSER cambia al iniciar sesión  → cerrar sesión y volver a entrar"
fi
# Solo si Zen está de verdad: no dejar los enlaces apuntando a un navegador inexistente.
if flatpak info --system "$ZEN" >/dev/null 2>&1; then
  # xdg-mime y no `xdg-settings set`, que puede negarse a cambiarlo si $BROWSER está definida.
  xdg-mime default "$ZEN.desktop" x-scheme-handler/http x-scheme-handler/https \
                                  text/html application/xhtml+xml || true
  echo "$ZEN" > "$DEST/ml4w/settings/browser.sh"
fi

# 9. Recargar Hyprland para que entren custom.lua (los binds de cava) y las variantes de
#    decoración. Imprescindible en un equipo NUEVO: allí custom.lua no existía, y ML4W solo hace
#    require("custom") si el fichero está — sin recarga los binds no se registran (verificado).
#    `|| true`: aplicar.sh también debe poder correrse sin sesión de Hyprland viva (p. ej. TTY).
hyprctl reload >/dev/null 2>&1 || true

echo "✔  Overlay aplicado (theme $THEME activo; hyprsunset con horario 21:00→07:00 + botón manual; fastfetch con logo aleatorio; variante decoración 'Juanjo' disponible en Appearance; cava en SUPER+SHIFT+C; control de inactividad en el botón 󰅶 de la barra)."
