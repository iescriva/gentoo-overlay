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
# one flag per client: tool-<id>, src/tools/<id>.c
MY_TOOLS=( agy claude codex copilot gemini opencode )
IUSE="+nls ${MY_TOOLS[*]/#/+tool-} ${MY_L10N[*]/#/l10n_}"
REQUIRED_USE="|| ( ${MY_TOOLS[*]/#/tool-} )"

RDEPEND="
	dev-libs/jansson:=
	sys-libs/ncurses:=
	nls? ( virtual/libintl )
	tool-agy? ( dev-db/sqlite:3 )
	tool-copilot? ( dev-db/sqlite:3 )
	tool-opencode? ( dev-db/sqlite:3 )
"
DEPEND="${RDEPEND}"
BDEPEND="
	virtual/pkgconfig
	nls? ( sys-devel/gettext )
"

src_prepare() {
	# removed rather than chosen, so that a client added by a user patch is built too
	local t
	for t in "${MY_TOOLS[@]}"; do
		use "tool-${t}" || rm "src/tools/${t}.c" || die
	done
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
	emake "${args[@]}"
}

src_install() {
	# the same VERSION, or it is compiled again
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" VERSION="${PV}" LINGUAS= install
	einstalldocs
}
