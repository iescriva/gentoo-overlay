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
# po/<lang>.po for each L10N value (zh-CN is po/zh_CN.po)
MY_L10N=( es et hi ja ko pt ru si ta zh-CN )
IUSE="+nls static ${MY_L10N[*]/#/l10n_}"

LIB_DEPEND="
	dev-db/sqlite:3[static-libs(+)]
	dev-libs/jansson:=[static-libs(+)]
	sys-libs/ncurses:=[static-libs(+)]
"
RDEPEND="
	!static? ( ${LIB_DEPEND//\[static-libs(+)]} )
	nls? ( virtual/libintl )
"
DEPEND="
	${RDEPEND}
	static? ( ${LIB_DEPEND} )
"
BDEPEND="
	virtual/pkgconfig
	nls? ( sys-devel/gettext )
"

src_prepare() {
	default
	# keep only the translations of the enabled L10N flags (none without nls)
	local l
	for l in "${MY_L10N[@]}"; do
		if ! use nls || ! use "l10n_${l}"; then
			rm "po/${l/-/_}.po" || die
		fi
	done
}

src_compile() {
	tc-export CC PKG_CONFIG
	# LINGUAS= : the Makefile would otherwise filter again by Portage's LINGUAS
	local args=( PREFIX="${EPREFIX}/usr" VERSION="${PV}" LINGUAS= )
	if use static; then
		# glibc static: the binary still reads locale data and terminfo from the system
		args+=( LDFLAGS="${LDFLAGS} -static" PKG_CONFIG="${PKG_CONFIG} --static" CPPFLAGS="${CPPFLAGS} -DSTATIC_BUILD" )
	fi
	emake "${args[@]}"
}

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" LINGUAS= install
	einstalldocs
}
