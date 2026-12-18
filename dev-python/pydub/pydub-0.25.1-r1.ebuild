# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 optfeature

DESCRIPTION="Manipulate audio with a simple and easy high level interface"
HOMEPAGE="https://github.com/jiaaro/pydub http://pydub.com/"
SRC_URI="https://github.com/jiaaro/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"

# https://github.com/jiaaro/pydub/issues/842
RDEPEND="
	$(python_gen_cond_dep '
		dev-python/audioop-lts[${PYTHON_USEDEP}]
	' python3_{13..14})
"

BDEPEND="
	test? (
		media-video/ffmpeg[lame,vorbis]
	)
"

distutils_enable_tests unittest

src_prepare() {
	if use test; then
		sed -i -e "s/Equals/Equal/" "test/test.py" || die
	fi
	eapply_user
}

pkg_postinst() {
	optfeature "opening and saving non-wav files - like mp3" media-video/ffmpeg
	optfeature "playing audio" dev-python/pyaudio
}
