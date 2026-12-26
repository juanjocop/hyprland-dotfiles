#!/usr/bin/env bash
# Arranca la sesión de prueba anidada en una ventana, sin cerrar la actual.
# Las variables evitan que el Hyprland anidado cambie el entorno de systemd/dbus de la sesión real.
exec env PRUEBA_ANIDADA=1 HYPRLAND_NO_SD_VARS=1 HYPRLAND_NO_SD_NOTIFY=1 HYPRLAND_NO_SD_TARGET=1 \
    Hyprland -c "$HOME/.config/hypr-noctalia/hyprland.lua"
