# Copyright 2026 Iván Vicente Escrivá Aparisi
# Distributed under the terms of the GNU General Public License v3

EAPI=8

DESCRIPTION="Personal sysadmin shell utilities (kernel build, boot, etc.)"
HOMEPAGE="https://github.com/iescriva/sysadmin-tools"
SRC_URI="https://github.com/iescriva/sysadmin-tools/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64"

RDEPEND="
	app-shells/bash
	sys-kernel/dracut
"

src_compile() { :; }

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" GENTOO=1 install
	einstalldocs
}
