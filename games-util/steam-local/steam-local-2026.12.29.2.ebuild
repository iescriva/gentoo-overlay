# Copyright 2026 Iván Vicente Escrivá Aparisi
# Distributed under the terms of the GNU General Public License v3

EAPI=8

DESCRIPTION="Run Steam with a private /tmp, so several users can play at once"
HOMEPAGE="https://github.com/iescriva/gentoo-overlay"
S="${WORKDIR}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64"

# steam itself is not listed: it comes from another overlay
RDEPEND="
	app-shells/bash
	net-misc/iputils
	sys-apps/bubblewrap
	sys-apps/dbus
	sys-process/procps
	x11-apps/xdpyinfo
"

src_install() {
	dobin "${FILESDIR}/steam-local"
	insinto /etc
	doins "${FILESDIR}/steam-local.conf"
}
