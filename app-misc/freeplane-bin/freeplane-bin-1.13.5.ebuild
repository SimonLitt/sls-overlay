# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg-utils

APP_NAME="freeplane"

DESCRIPTION="Java application for Mind Mapping, Knowledge and Project Management"
HOMEPAGE="https://www.freeplane.org/"
SRC_URI="https://github.com/freeplane/freeplane/releases/download/release-${PV}/freeplane_bin-${PV}.zip"

S="${WORKDIR}/${APP_NAME}-${PV}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"

# Freeplane 1.13.5 uses SecurityManager, which has been removed in Java 24+.
# The upper limit is Java 21 (with the -Djava.security.manager=allow flag).
RDEPEND="
	|| (
		virtual/jre:21
		virtual/jre:17
		virtual/jre:11
	)
"

BDEPEND="app-arch/unzip"

src_install() {
	# Adjust the path to /opt in the original launcher
	sed -e "/freepath=/s:=.*:=${EPREFIX}/opt/${APP_NAME}:" \
		-i freeplane.sh || die "sed freeplane.sh failed"

	# The original script under a separate name
	newbin freeplane.sh "${PN}.launcher"

	# Wrapper:
	#    - Automatically selects a compatible JVM (8/11/17/21) if the user
	#      has not set FREEPLANE_JAVA_HOME
	#    - Adds -Djava.security.manager=allow via JAVA_TOOL_OPTIONS
	#      (automatically read by the JVM, regardless of how it is launched)
	cat > "${T}/${PN}" <<-'EOF' || die "writing wrapper failed"
	#!/bin/sh
	if [ -z "${FREEPLANE_JAVA_HOME}" ]; then
	    for _jvm in /usr/lib/jvm/*; do
	        [ -x "${_jvm}/bin/java" ] || continue
	        _maj=$("${_jvm}/bin/java" -version 2>&1 \
	            | sed -n 's/.*version "\([0-9]*\).*/\1/p' | head -n1)
	        case "${_maj}" in
	            8|11|17|21)
	                export FREEPLANE_JAVA_HOME="${_jvm}"
	                break
	                ;;
	        esac
	    done
	fi

	case ":${JAVA_TOOL_OPTIONS}:" in
	    *java.security.manager=allow*) ;;
	    *) export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:+$JAVA_TOOL_OPTIONS }-Djava.security.manager=allow" ;;
	esac

	exec /usr/bin/@@LAUNCHER@@ "$@"
	EOF
	sed -i "s|@@LAUNCHER@@|${PN}.launcher|g" "${T}/${PN}" \
		|| die "sed wrapper failed"
	newbin "${T}/${PN}" "${PN}"

	# Icon and .desktop file
	newicon freeplane.png "${APP_NAME}.png"
	make_desktop_entry "${PN}" "Freeplane" "${APP_NAME}" \
		"Office;" "MimeType=application/x-freemind;"

	# Application files in /opt
	insinto "/opt/${APP_NAME}"
	doins framework.jar freeplanelauncher.jar \
		freeplane.policy props.xargs init.xargs *.l4j.ini
	doins -r core doc plugins resources
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
