# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit unpacker xdg

MY_PN="Jan"

DESCRIPTION="Open-source offline alternative to ChatGPT running local LLMs"
HOMEPAGE="https://jan.ai https://github.com"
SRC_URI="https://github.com/janhq/jan/releases/download/v${PV}/${MY_PN}_${PV}_amd64.deb -> ${P}_amd64.deb"

S="${WORKDIR}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="cuda"
RESTRICT="mirror strip test"

QA_PREBUILT="
	usr/bin/Jan-Desktop
	usr/lib/Jan/resources/bin/*
"

RDEPEND="
	dev-libs/glib:2
	dev-libs/openssl:0/3
	dev-libs/wayland
	media-libs/vulkan-loader
	net-libs/libsoup:3.0
	net-libs/webkit-gtk:4.1
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	cuda? ( x11-drivers/nvidia-drivers )
"

src_unpack() {
	unpack_deb "${DISTDIR}/${P}_amd64.deb"
}

src_install() {
	cp -a usr "${ED}/" || die
	rm -rf "${ED}/usr/share/doc" || die

	if grep -q '^Categories=' "${ED}/usr/share/applications/Jan.desktop"; then
		sed -i -E 's|^Categories=.*|Categories=Education;Science;ArtificialIntelligence;|' \
			"${ED}/usr/share/applications/Jan.desktop" || die
	else
		echo 'Categories=Education;Science;ArtificialIntelligence;' \
			>> "${ED}/usr/share/applications/Jan.desktop" || die
	fi

	# Remove CUDA libraries when -cuda is used (frees up ~1.2 GB and eliminates a QA Notice)
	if ! use cuda; then
		rm -f "${ED}"/usr/lib/Jan/resources/bin/{libggml-cuda.so,libcublas*.so*,libcudart*.so*} || die
	fi

	# Isolate the bundled uv and bun to prevent conflicts with system packages in /usr/bin
	mv "${ED}/usr/bin/uv" "${ED}/usr/bin/bun" "${ED}/usr/lib/Jan/resources/bin/" || die
	mv "${ED}/usr/bin/Jan-Desktop" "${ED}/usr/lib/Jan/Jan-Desktop" || die

	# Create a wrapper in /usr/bin with access to isolated uv/bun instances
	cat <<-EOF > "${ED}/usr/bin/Jan-Desktop" || die
		#!/bin/sh
		export PATH="/usr/lib/Jan/resources/bin:\${PATH}"
		exec /usr/lib/Jan/Jan-Desktop "\$@"
	EOF
	fperms +x /usr/bin/Jan-Desktop
	dosym Jan-Desktop /usr/bin/jan
}
