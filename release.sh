#!/bin/bash
# Release a dated version (YYYY.M.D[.N]) of a package: tag the code repo and add the ebuild here.
# Usage: ./release.sh <category/package> <code-repo-dir> [--no-push] [--keep N]

set -euo pipefail

usage() { echo "Usage: $0 <category/package> <code-repo-dir> [--no-push] [--keep N]" >&2; exit 1; }

[ $# -ge 2 ] || usage
CATPKG="$1"; CODE_DIR="$2"; shift 2
PUSH=1; KEEP=2
while [ $# -gt 0 ]; do
  case "$1" in
    --no-push) PUSH=0 ;;
    --keep) KEEP="${2:?}"; shift ;;
    *) usage ;;
  esac
  shift
done

OVERLAY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="${OVERLAY_DIR}/${CATPKG}"
PN="${CATPKG#*/}"
[ -d "${PKG_DIR}" ] || { echo "No package dir ${PKG_DIR}" >&2; exit 1; }
[ -d "${CODE_DIR}/.git" ] || { echo "${CODE_DIR} is not a git repo" >&2; exit 1; }

# Both repos must be clean so the tag and the ebuild match what is committed
for repo in "${CODE_DIR}" "${OVERLAY_DIR}"; do
  [ -z "$(git -C "${repo}" status --porcelain)" ] || { echo "Uncommitted changes in ${repo}" >&2; exit 1; }
done

# Next free version for today: YYYY.M.D, then YYYY.M.D.1, .2 ...
BASE="$(date '+%Y.%-m.%-d')"
VER="${BASE}"; N=0
while git -C "${CODE_DIR}" rev-parse -q --verify "refs/tags/v${VER}" >/dev/null \
   || [ -e "${PKG_DIR}/${PN}-${VER}.ebuild" ]; do
  N=$((N + 1)); VER="${BASE}.${N}"
done
NEW_EBUILD="${PKG_DIR}/${PN}-${VER}.ebuild"

# Dated versions present in the overlay, oldest first (sorted without the .ebuild suffix)
dated_versions() {
  find "${PKG_DIR}" -maxdepth 1 -name "${PN}-[0-9]*.ebuild" ! -name '*-9999.ebuild' -printf '%f\n' \
    | sed "s/^${PN}-//; s/\.ebuild\$//" | sort -V
}

# Seed from the newest dated ebuild, or from templates/ on the first release
LAST="$(dated_versions | tail -n1)"
SEED="${OVERLAY_DIR}/templates/${CATPKG}.ebuild"
[ -n "${LAST}" ] && SEED="${PKG_DIR}/${PN}-${LAST}.ebuild"
[ -f "${SEED}" ] || { echo "No seed ebuild (${SEED})" >&2; exit 1; }

echo "[-] Releasing ${CATPKG}-${VER} (seed: ${SEED#"${OVERLAY_DIR}"/})"

git -C "${CODE_DIR}" tag -a "v${VER}" -m "Release ${VER}"
if [ "${PUSH}" = 1 ]; then git -C "${CODE_DIR}" push origin "v${VER}"; fi

cp "${SEED}" "${NEW_EBUILD}"

# Manifest needs the tarball, so it only works once the tag is pushed
if [ "${PUSH}" = 0 ]; then
  echo "[!] --no-push: tag and ebuild created, overlay not committed. Next:"
  echo "    git -C ${CODE_DIR} push origin v${VER}"
  echo "    ebuild ${NEW_EBUILD} manifest && git -C ${OVERLAY_DIR} add -A && git -C ${OVERLAY_DIR} commit -m '${CATPKG}: add ${VER}'"
  exit 0
fi

# Drop old dated ebuilds beyond KEEP, before the Manifest so it has no stale DIST lines
dated_versions | head -n -"${KEEP}" | while read -r old; do
  git -C "${OVERLAY_DIR}" rm -q "${PKG_DIR}/${PN}-${old}.ebuild" 2>/dev/null || rm -f "${PKG_DIR}/${PN}-${old}.ebuild"
done
ebuild "${NEW_EBUILD}" manifest

git -C "${OVERLAY_DIR}" add "${PKG_DIR}"
git -C "${OVERLAY_DIR}" commit -q -m "${CATPKG}: add ${VER}"
git -C "${OVERLAY_DIR}" push origin HEAD

echo "[-] Done: ${CATPKG}-${VER}"
