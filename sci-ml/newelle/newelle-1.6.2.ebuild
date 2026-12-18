# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )

inherit gnome2-utils meson python-single-r1 xdg

MY_PN="Newelle"

DESCRIPTION="Ultimate Virtual Assistant for Linux built with GTK4 and Libadwaita"
HOMEPAGE="https://qsk.me https://github.com/qwersyk/Newelle"
SRC_URI="https://github.com/qwersyk/${MY_PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${MY_PN}-${PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

COMMON_DEPEND="
	${PYTHON_DEPS}
	dev-libs/glib:2
	dev-libs/gobject-introspection
	gui-libs/gtk:4[introspection]
	gui-libs/gtksourceview:5[introspection]
	gui-libs/libadwaita:1[introspection]
	gui-libs/vte:2.91-gtk4[introspection]
	net-libs/webkit-gtk:6[introspection]
"

DEPEND="${COMMON_DEPEND}"

RDEPEND="${COMMON_DEPEND}
	media-video/ffmpeg
	$(python_gen_cond_dep '
		dev-python/beautifulsoup4[${PYTHON_USEDEP}]
		dev-python/lxml[${PYTHON_USEDEP}]
		dev-python/markdown[${PYTHON_USEDEP}]
		dev-python/numpy[${PYTHON_USEDEP}]
		dev-python/pillow[${PYTHON_USEDEP}]
		dev-python/pip[${PYTHON_USEDEP}]
		dev-python/pyaudio[${PYTHON_USEDEP}]
		dev-python/pydub[${PYTHON_USEDEP}]
		dev-python/pygobject:3[${PYTHON_USEDEP}]
		dev-python/pylatexenc[${PYTHON_USEDEP}]
		dev-python/requests[${PYTHON_USEDEP}]
	')
"

BDEPEND="
	dev-libs/appstream
	dev-util/blueprint-compiler
	dev-util/desktop-file-utils
	sys-devel/gettext
"

src_install() {
	meson_src_install
	python_optimize
	python_fix_shebang "${ED}/usr/bin/newelle"
	fperms +x /usr/bin/newelle
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
