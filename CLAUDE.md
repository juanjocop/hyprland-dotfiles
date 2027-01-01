# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repository is

The **overlay repository** customizing the **ML4W** Hyprland dotfiles on the user's CachyOS
laptop. It is a git repo, and the overlay is **built and in production**: `overlay/`,
`baseline/`, `aplicar.sh`, `check.sh` and `capturar-baseline.sh` all exist and work. The
numbered Markdown docs are now design history and verified reference, not a to-do.

**`README.md` is the source of truth for current state** — read it first. It lists what is
deployed and the three-command workflow (`check.sh` → `aplicar.sh` → `check.sh`).

Documentation is written in **Spanish**; match that language when editing these docs or
writing commit messages, unless the user asks otherwise.

## Read order

The numbered docs are meant to be read in sequence, and the data in them is already verified
against the real machine — do not re-discover it:

1. `README.md` — project state and decisions already made.
2. `00-contexto-y-hardware.md` — machine, ML4W paths, verified sensor commands/paths.
3. `01-estrategia-overlay.md` — the overlay repo structure + `aplicar.sh` design.
4. `02-tarea-temperaturas.md` — first concrete task: CPU + GPU temps in waybar.
5. `03-roadmap.md` — subsequent customization steps.

Execution order once building: **overlay strategy → temperatures → validate → roadmap**.

## Core architectural decision: the "overlay" strategy

ML4W's installer **overwrites its tree (`~/.mydotfiles/com.ml4w.dotfiles.stable`) on every
update, ignoring git.** Therefore:

- Do **not** fork ML4W upstream and do **not** `git init` over all of `~/.mydotfiles`.
- Instead this repo is a small **overlay**: it versions only the files we customize, plus a
  script that re-applies them onto the ML4W tree after each update.

Layout (exists — see `01-estrategia-overlay.md` for the design rationale):

- `overlay/` — our version of each customized file (source of truth).
- `baseline/` — a pristine copy of those same files as ML4W ships them (for 3-way diffing
  after upstream updates).
- `aplicar.sh` — deploys everything in `overlay/` onto the live tree and restarts what needs it.
- `capturar-baseline.sh` — snapshots the ML4W base files into `baseline/`.
- `check.sh` — **core tooling, not optional.** Two checks: (1) our files deployed (overlay ≠
  live → run `aplicar.sh`) and (2) base drift (baseline ≠ live → ML4W updated a base we copied
  from). Run before `aplicar.sh` after each ML4W update.

Prefer deploying into **namespaces ML4W doesn't own** (`~/.config/cava/`,
`~/.config/ml4w-juanjo/`) — the updater never prunes them, so there's zero drift. Files that
must land inside the ML4W tree (anything under `~/.config/hypr`, which is a symlink into it)
have to be listed in `check.sh`.

### Waybar customization = our own theme (key decision)

Do **not** patch ML4W's shared `modules.json` or an ML4W theme's `config`. Instead we ship a
self-contained custom theme **`ml4w-glass-juanjo`** (based on `ml4w-glass`) under
`overlay/waybar/themes/`. ML4W's theme switcher discovers themes by scanning the folder, so a
new theme folder auto-appears in the picker and — crucially — ML4W's updater never edits it,
so there's essentially no upstream drift on our work. A waybar theme is a self-contained
folder: `config` (bar layout: margins + `modules-left/center/right`, the reason switching
themes moves everything), `<variation>/style.css` (look), `<variation>/config.sh`
(`theme_name`). Our custom modules (`temperature`, `custom/gputemp`) live in the theme's own
`modules-custom.json`, included from its `config`. Full spec in `02-tarea-temperaturas.md`.

## Key facts about the target system

**This overlay runs on two machines** (the same overlay is applied on both — see the
`multi-equipo` commit). Hardware differs, so any hardware-specific detail below is tagged:

- **Portátil (laptop)** — **Optimus**: Intel UHD 630 iGPU + NVIDIA GTX 1060 Mobile dGPU
  (proprietary drivers). This is the machine most of the numbered docs were originally
  written against.
- **Sobremesa (desktop)**, hostname `cachyos-equipaso` — **AMD Ryzen 7 9800X3D** (has an
  integrated Radeon iGPU, `amdgpu`) + **NVIDIA RTX 5070 Ti** (Blackwell, open kernel module
  driver `620.x`). **DP-1 is a Gigabyte MO27Q2A (QD-OLED) since 2027-01-01**; it
  replaced the KTC H27E6 (returned under warranty), and everything below about DP-1 misbehaving
  describes the KTC. The **monitors hang off the NVIDIA** (card1: DP-1 **280Hz, must be requested**: its EDID prefers 60Hz, and it needs DSC; OLED care and details in `00-contexto-y-hardware.md` — + DP-2); the AMD
  iGPU has nothing plugged in, so `amdgpu ... Cannot find any crtc or sizes` in the journal
  is **benign noise**. The **black screen after the monitors slept is three distinct failures with
  the same symptom** — don't conflate them; `coredumpctl list` separates the first from the other
  two, and our own log separates those (full write-up in `README.md` and issue #1):
  - **Hyprland *dies*** → aquamarine 0.13.0 SIGSEGV in `SDRMConnector::releaseCommitBuffers`.
    Fixed upstream by `c0bd9ed`, shipped in **aquamarine 0.14.0** (installed 2026-07-29).
  - **Hyprland *survives*, screen still black** → the outputs stay disabled and nothing re-enables
    them. Fingerprint: the session log has `enabledState changed true -> false` and **no**
    `false -> true`. ML4W's stock `after_sleep_cmd` fires the dpms-enable once and blind, which
    loses it (session not yet active on resume), and these monitors **drop the DP link ~6 s after
    being turned off** and come back as a *new* monitor reporting `dpms=true` while the connector
    is still disabled — so a plain enable is a **no-op**. Ours waits for the session and *cycles*
    dpms with retries: `overlay/ml4w-juanjo/scripts/despertar-pantallas.sh`, wired in from our
    `overlay/hypr/hypridle.conf`. Leaves a log in `~/.cache/ml4w-juanjo/`.
  - **The enable *worked* and one monitor is still black** ("victoria falsa", seen 2026-09-09
    11:25). Same DP link drop, but landing **just after** the enable: DP-1 lit up, dropped the
    link and **vanished from the monitor list**. Fingerprint is in *our* log, not Hyprland's —
    `ciclo 1 → DP-2=1` where every good resume reads `ciclo 1 → DP-2=1 DP-1=1`. The old success
    test asked "are all the monitors I can *see* on?", which is **vacuously true** when one is
    gone; it then wrote the `$SELLO`, and the sello is what cancels the `on-resume` second
    chance. Fixed: success is measured against an explicit **expected-monitor list** (seeded from
    what's present plus the last good run, only ever grows, polls up to 8 s for a straggler), and
    the log now marks `DP-1=AUSENTE` / `DP-1=!1` (present but connector disabled).
  - **The screen comes back on, but at 1080p** (2026-10-07). Same DP link drop, on the
    *reconnect*: HPD fires before the EDID is readable, so aquamarine builds a generic monitor
    (`description: Nvidia 0x0000`, `model: 0x0000`, fallback modes 1920x1080@60 / 1280x720 /
    1024x768) and never re-reads the EDID until the next reconnect. `despertar-pantallas.sh`
    (`reparar_edid`) forces one: `hl.monitor({ output = "DP-1", disabled = true })` (link drops in
    ~4 s, EDID is re-read even while disabled), then `hyprctl reload` to re-enable. Verified:
    re-applying `hl.monitor` with the mode but **without** `disabled = false` leaves it disabled,
    and `reload` discards `eval`-added rules. Log marks it `DP-1=1(sin EDID)`.

  The **same DP link drop has a second consequence, on the way *out***: when DP-1 (the KTC H27E6)
  reasserts HPD, Hyprland treats it as a **new** monitor and **modesets** it — which lights the
  panel back up. So the idle screen-off didn't stick: DP-1 came back on ~8 s later and stayed on.
  Fixed by the **vigilante** in `idle-guard.sh` (re-applies the dpms off while the off period
  lasts). Since 2026-10-15 it is **uncapped while the return detector is alive**: the KTC now
  bounces forever (~8.5 s, any refresh rate), invisible at a 0.5 s poll, and the old 3-try cap
  gave up and turned everything on, so the screens never stayed off. Without a detector the cap
  of 3 + undo still applies. It **must** be killed by `despertar-pantallas.sh` before any wake-up,
  or it would undo the resume and reproduce issue #1. Full write-up in `README.md`.

  The **idle screen-off has a black screen of its own, unrelated to the DP link: hypridle *loses*
  the `on-resume`.** In hypridle 0.1.8 (same in `main`), when the inhibitor count (browser Wake
  Locks via DBus ScreenSaver, or logind `idle`) drops to 0 while idle, `onInhibit()` destroys and
  recreates its idle notifications, and Hyprland only sends `resumed` to a notification that had
  reached `idled` — so real input wakes nothing (hyprwm/hypridle#208, **reproduced 2026-09-13**).
  Fixed by the **detector de vuelta**: a second `hypridle -c ~/.config/ml4w-juanjo/hypridle-vuelta.conf`
  that ignores every inhibitor, owned by the vigilante for the duration of the off period.
  Fingerprint: the vigilante is still alive after you came back; with the fix, a return that logs
  only `encendido pedido por: detector` in `idle-guard.log` is the bug caught in the act.

  Moral: if a black screen returns, check `coredumpctl` **before** blaming the driver, and never
  trust `hyprctl monitors` alone — after a DP reconnect its dpms state can lie, the short form
  **hides disabled connectors** (use `hyprctl monitors all`), and a monitor that is *absent* is
  never a monitor that is *on*.

  **HDMI audio**: the NVIDIA card (`GB203`) puts **each connector in a different profile**, and the
  DP-1 one has the higher priority (5900 vs 5700), so WirePlumber drifted back to it on its own; that
  hurt because the KTC had **no speakers** (the Gigabyte does, so `check.sh`'s "no tiene altavoces"
  warning is outdated, and `pro-audio`, seen 2027-01-01, exposes both monitors: #17). The chosen one is `output:hdmi-stereo-extra1`
  (`hdmi-output-1` = DP-2 = ASUS MG278). Pinned with a `device.profile.priority.rules` rule in
  `overlay/wireplumber/wireplumber.conf.d/`, **not** via the state file — WirePlumber ignores the
  stored profile precisely when the monitor isn't `available`, which is the case that breaks. Full
  write-up in `README.md`.

  **The login screen (Plasma Login Manager, KWin) keeps its own monitor layout**: after changing a
  monitor, sync it with `kcmshell6 kcm_plasmalogin` → "Apply Plasma Settings…", or it may flicker until
  you click a field. Fingerprint and status in `00-contexto-y-hardware.md`.

Common to both:

- CachyOS (Arch-based), Hyprland WM, **fish** shell. ML4W with the newer **Lua-based**
  Hyprland config.
- **Hyprland 0.56 config is native Lua, and it breaks inherited intuition** — there is no
  `hyprland.conf`, and `hyprctl dispatch` evaluates its argument as Lua
  (`hyprctl dispatch closewindow class:foo` errors; use
  `hyprctl dispatch 'hl.dsp.workspace.toggle_special("cava")'`). Also: `hl.dsp.*` only *builds*
  a descriptor, so `hyprctl eval 'hl.dsp.window.close(anything)'` returns `ok` without
  validating or executing — **it is not a way to test dispatchers**. `hl.window_rule` *does*
  validate fields, so `hyprctl eval` is a reliable bench for those (use a fake class).
  `~/.config/hypr/custom.lua` is ML4W's official hook, loaded last.
  **Full verified details in `00-contexto-y-hardware.md` — don't re-derive them.**
- ML4W tree lives at `~/.mydotfiles/com.ml4w.dotfiles.stable/.config/...`, symlinked into
  `~/.config/...`. Editing `~/.config/waybar/...` edits the ML4W tree. `~/.mydotfiles` is
  **not** a git repo.
- Active waybar theme (as shipped): `ml4w-glass-center`. We replace it with our own
  `ml4w-glass-juanjo` (see the customization decision above). `modules.json` at the waybar
  root is **shared** by all themes via `include`; each theme's `config` decides which modules
  show and where.

### Verified sensor commands (don't re-derive)

`hwmonN` is **not** stable across boots, so use the stable device path. **The CPU sensor
differs per machine** (Intel `coretemp` vs AMD `k10temp`):

- CPU temp — **laptop (Intel)**: `hwmon-path-abs = /sys/devices/platform/coretemp.0/hwmon`,
  `input-filename = temp1_input`.
- CPU temp — **sobremesa (AMD Ryzen 9800X3D, `k10temp`)**: stable device path
  `/sys/devices/pci0000:00/0000:00:18.3/hwmon`, sensor label **Tctl** (`temp1_input`). There
  is no `coretemp.0` on this machine — a config hardcoding the Intel path shows nothing here.
- GPU temp (both): `nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits`.

### kde-gtk-config rewrites GTK settings behind your back (don't re-derive)

`kde-gtk-config` ships with CachyOS and fires whenever a KDE app starts — even though Plasma
isn't the session. It rewrites `~/.config/gtk-{3.0,4.0}/settings.ini` (and
`~/.config/xsettingsd/xsettingsd.conf`, same mtime to the second — that's how you fingerprint
it) into **KDE's own format**. Verified 2026-07-31; it caused two separate appearance bugs:

- `gtk-application-prefer-dark-theme`: `1` → `true`. ML4W's `run_matugen` compared it
  **numerically**, so the test aborted and matugen regenerated the whole palette in **light**.
  Fixed in `overlay/ml4w/scripts/ml4w-wallpaper` (accepts `1` and `true`, like ML4W's own
  `gtk-theme-switcher.sh` already did).
- `gtk-icon-theme-name`: `breeze-dark` → `breeze`. Tray icons (`nm-applet`) went near-black
  (`#232629` vs `#fcfcfc`) on the dark bar. Fixed in `aplicar.sh` §5d + `check.sh` §6d.

Two things worth knowing when debugging this class of bug:

- **Tray icons are NOT styled by waybar CSS** — they come from the GTK icon theme. Waybar 0.15
  has no `icon-theme` option on `tray` (only `hyprland-workspaces` and `wlr-taskbar` do), so
  the fix is necessarily global. Don't chase `#network { color: … }`.
- **Never overlay `settings.ini` whole**: it holds per-machine values (`gtk-xft-dpi`, cursor),
  so a byte-for-byte overlay breaks the multi-machine invariant. Set only the key you own.

`check.sh` §6c/§6d now detect both regressions, so the workflow catches a recurrence.

### Electron en Hyprland no encuentra el llavero (don't re-derive)

`safeStorage` de Electron elige backend por `$XDG_CURRENT_DESKTOP`; `Hyprland` no está en la
lista de Chromium → `basic_text` → `isEncryptionAvailable=false` → **la app no persiste
credenciales** (Claude Desktop pedía login en cada arranque). El arreglo es
`--password-store=gnome-libsecret` en el lanzador, que `aplicar.sh` §8d **regenera** desde el
`.desktop` del paquete. El portal Secret (`overlay/xdg-desktop-portal/`) es una pieza aparte:
**no** arregla `safeStorage` (verificado), solo el cifrado de cookies. Write-up completo en
`README.md`; `check.sh` §6i lo vigila.

**El llavero difiere por equipo**: sobremesa → KWallet (`ksecretd`), portátil → gnome-keyring.
`llavero.sh` mira quién sirve `org.freedesktop.secrets` y elige `hyprland-portals.<llavero>.conf`.
Que `ksecretd` esté corriendo no prueba nada: el portal lo activa aunque no sea el que manda.

### El navegador por defecto se decide en tres sitios (don't re-derive)

Asociaciones XDG, `$BROWSER` y `~/.config/ml4w/settings/browser.sh`; si no coinciden, los enlaces
se abren en uno u otro según la app. `aplicar.sh` §8e los alinea a Zen y `check.sh` §6j los vigila.
`xdg-settings get` **no** prueba que haya asociación: sin ninguna en `mimeapps.list` devuelve el
primero que encuentra. `$BROWSER` lo pone uwsm al iniciar sesión (`env.d/*` va después de `env`).

## Working rules

- **Never edit the live config by hand.** All customizations go into `overlay/`, then deploy
  with `aplicar.sh`. Live (`~/.config`) is a re-applyable destination, never the source.
- After deploying, relaunch waybar via `~/.config/waybar/launch.sh` (not `SIGUSR2 waybar` —
  we're switching theme, not just reloading content) and validate the bar against the raw
  `sensors` / `nvidia-smi` output (see `02-tarea-temperaturas.md`).
- **Polling the laptop's GPU does not keep it awake: it never sleeps.** The GTX 1060's driver reports
  `Runtime D3 status: Disabled by default` (`/proc/driver/nvidia/gpus/*/power`, measured 2026-12-27),
  so the polling interval is not a battery concern.
- **Two sessions coexist on both machines** (trial since 2026-12-26 laptop, 2026-12-29 desktop): ML4W and `Hyprland + Noctalia`
  (`noctalia/`, own `aplicar.sh`). Tell them apart with `$NOCTALIA_CONFIG_HOME` (set = Noctalia).
  Inside Noctalia, **never run the root `aplicar.sh`**: it would start waybar and hypridle on top;
  `check.sh` warning about hyprsunset/hypridle there is expected. Noctalia's GUI settings
  (`~/.local/state/noctalia-juanjo/noctalia/settings.toml`) override the repo. Traps in
  `noctalia/README.md`. Per-machine values go in `noctalia/equipos/<hostname>/`.
  Since 2027-01-01 Noctalia is the session in daily use on the desktop; ML4W stays installed.
  **Workspaces that swap screens are caused by a config reload, not by dpms**: persistent rules without a
  `monitor` all move to the focused one. Each machine assigns them in `ESCRITORIOS` (`monitores-local.lua`).

*(Resolved: the repo is public at `github.com/juanjocop/hyprland-dotfiles`, default branch
`main`.)*
