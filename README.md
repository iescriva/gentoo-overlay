# iescriva gentoo-overlay

Personal Gentoo overlay.

| Package | Description |
|---|---|
| `app-admin/sysadmin-tools` | Personal sysadmin shell utilities ([repo](https://github.com/iescriva/sysadmin-tools)) |
| `app-misc/llm-sessions` | List, resume and delete the sessions of LLM command-line clients ([repo](https://github.com/iescriva/llm-sessions)) |
| `games-util/steam-local` | Run several Steam clients, one per user, in the same X11 or Wayland session. Each gets its own `/tmp` and IPC port. Settings in `/etc/steam-local.conf` |

## Add the overlay

```sh
emerge -n app-eselect/eselect-repository dev-vcs/git
eselect repository add iescriva git https://github.com/iescriva/gentoo-overlay.git
emaint sync -r iescriva
emerge app-admin/sysadmin-tools
```

Releases use dated versions (`YYYY.M.D`, plus `.N` for extra releases on the same day) and are stable on amd64, so a normal `emerge -uDN @world` picks them up. The `-9999` live ebuild follows `main` and needs `package.accept_keywords` (`app-admin/sysadmin-tools **`).

Maintainer notes: [docs/release.md](docs/release.md).

## License

GPL-3.0. See [LICENSE](LICENSE).
