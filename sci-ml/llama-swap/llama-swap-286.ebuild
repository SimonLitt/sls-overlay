# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module optfeature systemd

DESCRIPTION="Reliable LLM model swapping proxy for llama.cpp / vllm / etc."
HOMEPAGE="https://github.com/mostlygeek/llama-swap"

SRC_URI="
	https://github.com/mostlygeek/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/SimonLitt/sls-overlay/releases/download/${P}/${P}-vendor.tar.xz
	ui? ( https://github.com/SimonLitt/sls-overlay/releases/download/${P}/${P}-node_modules.tar.xz )
"

LICENSE="MIT Apache-2.0 BSD BSD-2 ISC"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+openrc systemd ui abi_x86_x32"
REQUIRED_USE="ui? ( !abi_x86_x32 )"

DEPEND="
	acct-group/llama-swap
	acct-user/llama-swap
"
RDEPEND="
	${DEPEND}
"
BDEPEND="
	>=dev-lang/go-1.27.3
	ui? (
		!abi_x86_x32? ( >=net-libs/nodejs-20.19.0 )
	)
"

# The file is pre-stripped, as expected.
# Suppressing a QA warning about a pre-stripped binary
QA_PRESTRIPPED="usr/bin/llama-swap"

src_unpack() {
	unpack "${P}.tar.gz"

	cd "${S}" || die

	tar -xJf "${DISTDIR}/${P}-vendor.tar.xz" || die "Failed to unpack vendor tarball"

	# Ensure that Go uses vendor mode at all stages
	export GOFLAGS="-mod=vendor"
}

src_compile() {
	local mytags=( embed_src )

	# Подготовка исходников для embed_src (аналог цели `src` в Makefile)
	local src_dir="internal/mcptools/sourcecode/_src"
	mkdir -p "${src_dir}" || die
	find . -name node_modules -prune -o -path "./${src_dir}" -prune -o -type f \
		\( \( -name '*.go' ! -name '*_test.go' \) -o \( -path './ui/*' \
		\( \( -name '*.ts' ! -name '*.test.ts' \) -o -name '*.svelte' \) \) \) -print0 \
		| tar -cf - --null -T - | tar -xf - -C "${src_dir}" || die "Failed to vendor embedded sources"

	if use ui; then
		export VITE_CONFIG_NATIVE_IGNORE_WARNING=true
		pushd ui > /dev/null || die

		tar -xJf "${DISTDIR}/${P}-node_modules.tar.xz" \
			|| die "Failed to extract node_modules"

		# Run the build script from package.json without invoking npm,
		# so we do not depend on net-libs/nodejs[npm].
		local build_script
		build_script=$(node -p "require('./package.json').scripts.build" 2>/dev/null) \
			|| die "Failed to read scripts.build from ui/package.json"
		[[ -n "${build_script}" ]] || die "ui/package.json has no build script"

		export PATH="${PWD}/node_modules/.bin:${PATH}"
		sh -c "${build_script}" || die "UI build failed"

		popd > /dev/null || die

		[[ -d internal/server/ui_dist ]] ||
			die "ui_dist was not produced; vite's outDir may have moved"

		mytags+=( embed_ui )
	fi

	local tags_str
	IFS=, eval 'tags_str="${mytags[*]}"'

	ego build \
		-trimpath \
		-tags "${tags_str}" \
		-ldflags="-s -w -X main.version=${PV} -X main.commit=v${PV}" \
		-o "${PN}" . || die
}

src_install() {
	dobin "${PN}"

	diropts -m0750 -o root -g llama-swap
	dodir /etc/llama-swap

	insopts -m0640 -o root -g llama-swap
	insinto /etc/llama-swap
	doins docs/config.example.yaml

	if use openrc; then
		newinitd "${FILESDIR}/${PN}.initd" "${PN}"
		newconfd "${FILESDIR}/${PN}.confd" "${PN}"
	fi

	if use systemd; then
		systemd_dounit "${FILESDIR}/${PN}.service"
	fi

	einstalldocs
}

pkg_postinst() {
	elog "llama-swap ${PV} installed."
	elog "Copy /etc/llama-swap/config.example.yaml to /etc/llama-swap/llama-swap.yaml"
	elog "and configure your models before starting the service."
	elog ""
	if use openrc; then
		elog "OpenRC service:"
		elog "  1. Edit /etc/conf.d/${PN} (optional)"
		elog "  2. rc-service ${PN} start"
		elog "  3. rc-update add ${PN} default"
		elog ""
	fi
	if use systemd; then
		elog "systemd service:"
		elog "  1. Edit /etc/conf.d/${PN} (optional)"
		elog "  2. systemctl enable --now ${PN}.service"
		elog ""
	fi
	if ! use ui; then
		elog "Built with USE=-ui: Web UI is disabled; API works normally."
		elog ""
	fi

	#optfeature "running local GGUF models via llama.cpp" sci-ml/llama-cpp
	optfeature "running local models via Ollama" sci-ml/ollama
}
