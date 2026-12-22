# Copyright 2026 Iván Vicente Escrivá Aparisi
# Distributed under the terms of the GNU General Public License v3

EAPI=8

inherit toolchain-funcs

DESCRIPTION="List, resume and delete the sessions of LLM command-line clients"
HOMEPAGE="https://github.com/iescriva/llm-sessions"
SRC_URI="https://github.com/iescriva/llm-sessions/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64"

DEPEND="
	dev-db/sqlite:3
	dev-libs/jansson:=
	sys-libs/ncurses:=
	virtual/libintl
"
RDEPEND="${DEPEND}"
BDEPEND="
	sys-devel/gettext
	virtual/pkgconfig
"

src_compile() {
	tc-export CC PKG_CONFIG
	emake PREFIX="${EPREFIX}/usr" VERSION="${PV}"
}

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" install
	einstalldocs
}
