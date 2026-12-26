---
name: cerrar-sesion
description: Cierre de una sesión de trabajo en este overlay de ML4W/Hyprland. Comprueba que lo que corre en el equipo es lo que dice el repo (nada editado a mano en el vivo), que lo que se sube al repo público no lleva datos privados, y consolida todo en `main` y en `origin`. Deja dicho qué le falta al otro equipo (portátil o sobremesa), actualiza README/CLAUDE.md si se aprendió algo, lleva los pendientes a issues y limpia ramas y procesos de prueba. Usar siempre que se dé por terminada la sesión, aunque no se pida explícitamente nada de esto — "vamos a cerrar sesión", "lo dejamos por hoy", "ya está por hoy", "me voy", "terminamos", "cerramos". No confundir con cerrar la sesión de Hyprland (logout) para que un cambio surta efecto.
---

# Cerrar sesión

> Adaptada de la skill homónima de otros repos propios. Aquí no hay CI, despliegue ni ADR; lo
> propio es que **hay tres sitios que se mueven por separado: el repo, el vivo de este equipo y el
> vivo del otro**.

**La conversación no es un sitio donde guardar cosas.** Al cerrar el terminal desaparece. Cada cosa
viva acaba donde se la vuelva a encontrar (un commit, una issue, el README) o deja de existir.

Cerrar es escribir y ordenar, no la última oportunidad de tocar el sistema: no se empiezan arreglos
nuevos aquí.

## 1. ¿El vivo es lo que dice el repo?

```bash
cat /etc/hostname        # cachyos-equipaso = sobremesa · cachyos-x8664 = portátil
./check.sh
```

`check.sh` es de solo lectura. Lo que diga se interpreta, no se resuelve con un `aplicar.sh` a ciegas:

- **`overlay ≠ vivo`** tiene dos causas opuestas. Mira el `diff` antes de decidir:
  - el overlay es más nuevo → falta desplegar;
  - **alguien editó el vivo a mano** → ese cambio solo existe ahí y `aplicar.sh` lo borraría. Pásalo
    antes a `overlay/`.
- **`ML4W cambió …`** → hubo un update. Si no se resuelve hoy, va a una issue.
  `capturar-baseline.sh` se corre **antes** de `aplicar.sh`, nunca después.
- **`ℹ`** no es un fallo, pero va al resumen (inactividad desactivada, `$BROWSER` sin refrescar).

Lo que `check.sh` **no ve**: cambios de la sesión en ficheros que no están en el overlay
(`monitors.lua`, `~/.config/uwsm/env`, `/etc`, paquetes, `systemctl enable`). Repasa qué se tocó
fuera del repo. Cada cosa pasa al overlay, o se documenta como hecha a mano y en qué equipo.

`aplicar.sh` relanza waybar y puede cortar un instante el audio o la pantalla compartida. Si falta
desplegar algo que el usuario no ha pedido desplegar, pregunta.

**Desplegado no es verificado.** Di cuál de los dos es. Muchas cosas de aquí solo se prueban
suspendiendo, dejando apagarse las pantallas o volviendo a iniciar sesión.

## 2. Este repo es público: mirar antes de subir

Va antes del push porque después ya no tiene arreglo: el dato queda en el historial.

```bash
git add <ficheros de la sesión>      # por nombre, no `git add -A`
git status --short
NUEVO() { { git diff --cached -U0; git log -p -U0 --format=%B origin/main..HEAD; } | grep '^[^-]'; }
NUEVO | grep -nF "$(git config user.email)"
NUEVO | grep -nE '\b(10|192\.168|172\.(1[6-9]|2[0-9]|3[01]))(\.[0-9]{1,3}){2,3}\b'
NUEVO | grep -niE '(token|passw|secret|api[_-]?key|bearer)[^ ]*[ ]*[=:]|BEGIN [A-Z ]*PRIVATE KEY'
```

Revisa cada resultado a ojo; que no salga nada no lo demuestra todo. Mira también a mano los logs
pegados en docs (títulos de ventana, redes, números de serie de monitores) y las imágenes nuevas.
Lo propio de una máquina va en `~/.config/ml4w-juanjo/local.env`, que no se versiona.

Si algo privado ya está **subido**, no reescribas el historial por tu cuenta: dilo y pregunta.

## 3. Consolidar en `main` y en `origin`

El otro equipo solo recibe lo que está en `origin/main`. Un commit sin subir, o en una rama, para él
no existe.

```bash
bash -n aplicar.sh && bash -n check.sh      # y cada .sh tocado
git fetch --prune && git status -sb         # ¿por delante? ¿por detrás? el otro equipo también sube
git branch --no-merged origin/main
gh pr list --state open
git push origin main
```

- Aquí se trabaja directo en `main` o con PR; las dos valen. No inventes un PR para cerrar, pero si
  la sesión abrió uno, se mergea o se dice por qué no.
- Si `origin` va por delante, `git pull --rebase`. Nunca `push --force`.
- Commits: `feat:` / `fix:` / `docs:` en español, enunciando **el síntoma o el hallazgo**
  (`fix: la DP-1 volvía a 1080p al despertar`). En el cuerpo, la causa, lo medido y **lo que no se
  ha podido probar**.
- `Closes #N` cierra la issue sola al llegar a `main`: solo si ya está decidido.

**Una sesión con trabajo sin subir no está cerrada**, y se dice con esas palabras. Si está a medias
de verdad, va a una rama subida, con su estado en una issue.

## 4. ¿Qué le falta al otro equipo?

El overlay es el mismo en los dos, pero cada uno solo cambia cuando alguien ejecuta `aplicar.sh` en
él. Por cada cambio de la sesión:

- **Solo hay que desplegarlo** → al resumen: `git pull`, `./check.sh`, `./aplicar.sh`, `./check.sh`,
  y si hace falta volver a iniciar sesión.
- **Depende del hardware o de los servicios** (sensores, monitores, audio, llavero) y solo se probó
  aquí → **issue**, con el equipo en el título y la comprobación exacta: qué ejecutar y qué debe
  salir. No lo des por bueno en el equipo donde no se ha ejecutado.

La memoria de Claude (`~/.claude/projects/…/memory/`) es **local de cada equipo**: apuntar ahí algo
pendiente del otro es no apuntarlo.

## 5. ¿Dicen la verdad los documentos?

- **`README.md`** — estado actual. Personalización nueva → fila en *Qué incluye* y línea en
  *Estructura del repo*. Diferencia entre equipos → tabla de *Un solo overlay para varios equipos*.
  Avería resuelta → sección con síntoma, causa, arreglo y cómo se comprueba.
- **`CLAUDE.md`** — solo lo que evita volver a investigar algo: la trampa, su huella y dónde está el
  detalle. Se carga en cada sesión, así que el relato va al README.
- **`00-contexto-y-hardware.md`** — datos verificados de cada máquina. Los otros numerados son
  historia de diseño: no se actualizan por rutina.
- **`check.sh`** — también es memoria: si hoy se arregló algo que puede volver a romperse solo, ¿lo
  detectaría?
- **Memoria de Claude** — preferencias y contexto que no se deducen del repo. Corrige la que hoy
  haya resultado falsa.

Si hoy se desmintió algo escrito, se corrige en su sitio, no con una nota al pie. Si la sesión fue
rutinaria, no se toca nada y se dice. Estos cambios también necesitan los pasos 2 y 3.

Si la skill `/wiki` está disponible y algo trasciende este repo, `/wiki close`.

## 6. Pendientes y hallazgos → issues

```bash
gh issue list
gh issue view <n> --json title,body,comments --jq '.title, .body, (.comments[] | .body)'
```

- Comenta el estado en las que tocó la sesión: commit, en qué equipo se probó y qué falta.
- Un hallazgo que no era el tema de hoy lleva **issue propia**, escrita para quien no estuvo:
  síntoma, equipo, cómo reproducirlo, extracto del log, versiones implicadas. Las issues también son
  públicas: les vale el paso 2.
- Los **parches temporales** (algo que se quita cuando lo arregle ML4W, Hyprland o hypridle) llevan
  issue de retirada con el enlace upstream y la condición para quitarlo. Modelo: #3.
- Fallos intermitentes: que hoy no haya pasado no es que esté arreglado. No se cierran sin la prueba
  que la propia issue pida.
- Usa las etiquetas que hay (`bug`, `enhancement`, `documentation`); no crees otras en un cierre.
- Si una issue queda completa, dilo y **pregunta** si se cierra.

## 7. Limpieza

Al final, porque borrar es lo único sin deshacer. Primero se demuestra que está a salvo; luego se
enseña la lista y se borra con el visto bueno del usuario.

- **Ramas:** `git branch --merged origin/main` y `git branch -d` (nunca `-D` sin preguntar).
- **Worktree:** solo el que creó esta sesión, y limpio. Los demás ni se proponen.
- **Pruebas en el vivo:** lo que la sesión arrancó o puso a mano: procesos de prueba, reglas de
  `hyprctl eval` (se van con `hyprctl reload`), unidades `systemd-run`, inhibidores, ficheros `.bak`.
  Solo lo que consta que es de esta sesión. No toques el `hypridle` de la sesión ni el vigilante de
  `idle-guard.sh`: parecen restos y no lo son.

## El resumen del cierre

Corto y que se entienda solo:

- **Repo:** commits en `origin/main`, y lo que no llegó y por qué.
- **Este equipo** (cuál): qué quedó desplegado, qué verificado y cómo, qué se hizo fuera del overlay.
- **El otro equipo:** qué tiene que ejecutar y qué comprobar.
- **Lo que tiene que hacer el usuario:** volver a iniciar sesión, reiniciar, probar algo.
- **Documentos e issues** tocados, y las que están listas para cerrar.
- **Lo borrado**, y el siguiente paso con su número de issue.
