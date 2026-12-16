# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit edo

DESCRIPTION="Supporting library for Bats test helpers"
HOMEPAGE="https://github.com/bats-core/bats-support"
SRC_URI="https://github.com{PV}.tar.gz -> ${P}.tar.gz"

LICENSE="0BSD"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~x86"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="dev-util/bats"
BDEPEND="test? ( ${RDEPEND} )"

DOCS=( CHANGELOG.md README.md )

src_test() {
	edo bats test
}

src_install() {
	insinto "/usr/lib/bats/${PN}"
	doins load.bash
	doins -r src

	einstalldocs
}
