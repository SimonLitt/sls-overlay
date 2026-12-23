# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit ecm

DESCRIPTION="AI code assist and agent plugin for Kate editor"
HOMEPAGE="https://github.com/ObiWindu/KateAI"
SRC_URI="https://github.com/ObiWindu/KateAI/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/KateAI-${PV}"

LICENSE="LGPL-2.1+"
SLOT="6"
KEYWORDS="~amd64"

DEPEND="
	dev-db/sqlite:3
	dev-qt/qtbase:6[gui,network,sql,sqlite,widgets]
	kde-apps/kate:6
	kde-frameworks/kconfig:6
	kde-frameworks/kconfigwidgets:6
	kde-frameworks/kcoreaddons:6
	kde-frameworks/ki18n:6
	kde-frameworks/ktexteditor:6
	kde-frameworks/kwidgetsaddons:6
	kde-frameworks/kxmlgui:6
"
RDEPEND="
	${DEPEND}
	sys-apps/bubblewrap
"
