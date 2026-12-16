# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit edo

DESCRIPTION="Common filesystem assertions for Bats"
HOMEPAGE="https://github.com/bats-core/bats-file"
SRC_URI="https://github.com{PV}.tar.gz -> ${P}.tar.gz"

LICENSE="CC0-1.0"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~x86"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="
	dev-util/bats
	dev-util/bats-support
"
BDEPEND="
	test? (
		${RDEPEND}
	)
"

DOCS=( CHANGELOG.md README.md )

src_prepare() {
	default
}

src_test() {
	edo bats test
}

src_install() {
	insinto "/usr/lib/bats/${PN}"
	doins load.bash
	doins -r src

	einstalldocs
}
