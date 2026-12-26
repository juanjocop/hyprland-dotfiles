#!/usr/bin/env bash
# llavero.sh — dice qué llavero usa ESTE equipo: `kwallet`, `gnome-keyring` o nada si no se sabe.
# Lo comparten aplicar.sh y check.sh para elegir el mismo hyprland-portals.<llavero>.conf.
# Mira quién sirve de verdad org.freedesktop.secrets, no qué hay instalado ni qué procesos corren:
# los dos llaveros pueden estar instalados a la vez, y ksecretd arrancar sin ser el que manda.
case "$(busctl --user status org.freedesktop.secrets 2>/dev/null | sed -n 's/^Comm=//p')" in
  gnome-keyring*)     echo gnome-keyring ;;   # el kernel trunca el nombre: "gnome-keyring-d"
  ksecretd|kwalletd*) echo kwallet ;;
esac
