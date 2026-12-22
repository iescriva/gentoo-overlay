# Copyright 2026 Iván Vicente Escrivá Aparisi
# Distributed under the terms of the GNU General Public License v3

EAPI=8

DESCRIPTION="Personal sysadmin shell utilities (kernel build, boot, etc.)"
HOMEPAGE="https://github.com/iescriva/sysadmin-tools"
SRC_URI="https://github.com/iescriva/sysadmin-tools/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64"

# po/<lang>.po for each L10N value
MY_L10N=( es )
IUSE="+nls ${MY_L10N[*]/#/l10n_}"

RDEPEND="
	app-shells/bash
	sys-kernel/dracut
	nls? ( sys-devel/gettext )
"
BDEPEND="nls? ( sys-devel/gettext )"

src_prepare() {
	default
	# keep only the translations of the enabled L10N flags (none without nls)
	local l
	for l in "${MY_L10N[@]}"; do
		if ! use nls || ! use "l10n_${l}"; then
			rm "po/${l}.po" || die
		fi
	done
}

src_compile() {
	emake LINGUAS=
}

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" GENTOO=1 LINGUAS= install
	# local settings go here; Portage drops empty dirs otherwise
	keepdir /etc/sysadmin-tools.conf.d
	einstalldocs
}
