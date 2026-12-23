# Releasing a package

Versions are dates without leading zeros: `2026.9.30`, then `2026.9.30.1`, `2026.9.30.2`... for extra releases on the same day. Portage orders them correctly (`2026.9.30 < 2026.9.30.1 < 2026.10.1`). Never switch to another scheme: a lower-looking version would stop upgrades.

```sh
./release.sh app-admin/sysadmin-tools ../sysadmin-tools
```

It will:

1. Refuse to run if either repo has uncommitted changes.
2. Pick the next free version for today.
3. Create and push the annotated tag `v<version>` in the code repo.
4. Copy the newest dated ebuild (or `templates/<cat>/<pkg>.ebuild` on the first release) to the new version.
5. Run `ebuild … manifest`, which downloads the tag tarball (requires write access to `DISTDIR`, e.g. the `portage` group).
6. Remove dated ebuilds beyond the last `--keep N` (default 1: pkgcheck flags older versions with the same keywords as RedundantVersion), commit and push the overlay.

`--no-push` only tags locally and copies the ebuild, then prints the remaining commands.

If a release changes the ebuild itself (new dependency, install step), edit the newest dated ebuild **and** the template before running the script, and commit both.

## Adding a new package

1. Create `<cat>/<pkg>/metadata.xml` and, optionally, a `-9999` live ebuild.
2. Add `templates/<cat>/<pkg>.ebuild` using `SRC_URI=".../archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"`.
3. Add it to the table in `README.md`.
