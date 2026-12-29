# Test coverage

`release.sh` was tested on scratch copies of both repos with local bare remotes, and the tag tarball pre-seeded in a temporary `DISTDIR`.

| Date | Scenario | Values tried | Result |
|---|---|---|---|
| 2026-10-12 | Refuses dirty repo | untracked file in code repo | OK, exit 1 |
| 2026-10-12 | Bad arguments | unknown package; no args | OK, exit 1 with message |
| 2026-10-12 | First release seeds from `templates/` | no dated ebuild | OK → `2026.10.12` |
| 2026-10-12 | Same-day increments | 4 releases in a row | `2026.10.12`, `.1`, `.2`, `.3` |
| 2026-10-12 | `--no-push` | twice | Tag + ebuild only, overlay untouched |
| 2026-10-12 | `--keep 2` pruning and Manifest | after 4 releases | Only `.2` and `.3` remain; Manifest without stale DIST (fixed: sort and order bugs) |
| 2026-10-12 | Push without upstream configured | fresh remote | OK (`push origin HEAD`, fixed) |
| 2026-10-12 | Version ordering (`sort -V`) | `2026.9.30`, `2026.9.30.1`, `2026.10.1`, `2026.10.12`, `2026.10.12.1` | Correct order |

| 2026-12-22 | `app-misc/llm-sessions` USE flags (`ebuild … install` as a user) | `L10N=es`; `L10N="es ko zh-CN"`; `L10N=es USE=-nls`; `L10N=` | installs es; es ko zh_CN; none; none |
| 2026-12-23 | `app-admin/sysadmin-tools-9999` USE flags (`ebuild … install` as a user, local repo override, `EGIT3_STORE_DIR` in a temp dir) | `L10N=es`; `L10N=es USE=-nls` | 5 scripts + es.mo; 5 scripts, no .mo |
| 2026-12-23 | `pkgcheck scan` on the whole overlay | after dropping `sysadmin-tools-2026.12.23` and adding `metadata/pkgcheck.conf` | no results |
| 2026-12-29 | `games-util/steam-local-2026.12.29`: `ebuild … install` as a user, then the installed script with a fake `steam` | Steam already running (real process); no conf; example conf; `CONTAINER_HOST=192.0.2.100` answering and not answering ping; with `-pipewire` and no args | refuses; starts; starts; refuses / starts. Private `/tmp` with only `.X11-unix`. Real Steam not tested |
| 2026-12-29 | `games-util/steam-local-2026.12.29.1`: `PIPEWIRE`, with a fake `steam` | `auto` with Wayland variables, with only `DISPLAY` (Xwayland), with neither, and with `-pipewire` already given; `no`; `yes` without Wayland; `no` for one user; example conf; `si` | adds it; adds it; no; not repeated; no; adds it; no; adds it; error |
| 2026-12-29 | `games-util/steam-local-2026.12.29.2`: session bus and `XDG_RUNTIME_DIR`, with Steam's real `steam-runtime-launcher-service` | both from another user (as after `su`: `/root`, bus socket owned by `sddm`); both unset; own session | private ones in `/tmp`, service connects; private ones; own ones kept. `.1` fails the first case ("Can't find session bus") |
| 2026-12-29 | `games-util/steam-local-2026.12.29.3`: `PIPEWIRE`, with a fake `steam` | `auto`: own Wayland session, only `WAYLAND_DISPLAY`, own X11 session, `XDG_RUNTIME_DIR=/root`, no session variables; `yes` with `/root`; `no` in own session | `-pipewire` added only in the own Wayland session or with `yes` |
| 2026-12-29 | `games-util/steam-local-2026.12.29.4`: IPC port, with real Steam (`steamrt64` client) and a Proton 8.0 game, while another user's Steam runs | no override; `-master_ipc_name_override` alone; with the variable exported too | the game reaches the other Steam in the first two, only its own in the last |
| 2026-12-29 | `games-util/steam-local-2026.12.29.4`: arguments and shutdown, with a fake `steam` | own session and `XDG_RUNTIME_DIR=/root`; Ctrl+C, closed terminal, `TERM` and `KILL` in both | port 21000 for UID 1000 in the option and the variable; no process left behind |

## Not tested yet



- Against the real GitHub remotes (manifest downloading the tarball).
- `emaint sync` + `emerge` from the published overlay on a second machine.
