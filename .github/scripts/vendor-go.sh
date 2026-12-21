#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

# Usage:
#   ./scripts/vendor-go.sh <category/package> <version> [output_dir]
# Examples:
#   ./scripts/vendor-go.sh sci-ml/llama-swap 285
#   ./scripts/vendor-go.sh sci-ml/llama-swap 285 /var/cache/distfiles

if [[ $# -lt 2 ]]; then
	echo "Usage: $0 <category/package> <version> [output_dir]" >&2
	exit 1
fi

ATOM="$1"
PV="$2"
PN="${ATOM##*/}"
P="${PN}-${PV}"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
EBUILD="${REPO_ROOT}/${ATOM}/${P}.ebuild"

if [[ ! -f "${EBUILD}" ]]; then
	echo "Error: ebuild not found: ${EBUILD}" >&2
	exit 1
fi

# Determine output directory: $3 -> /var/cache/distfiles -> portageq distdir -> current dir
if [[ -n "${3:-}" ]]; then
	OUT_DIR="$3"
elif [[ -d "/var/cache/distfiles" && -w "/var/cache/distfiles" ]]; then
	OUT_DIR="/var/cache/distfiles"
elif command -v portageq >/dev/null 2>&1; then
	DISTDIR="$(portageq distdir 2>/dev/null | tail -n1)"
	if [[ -n "${DISTDIR}" && -w "${DISTDIR}" ]]; then
		OUT_DIR="${DISTDIR}"
	else
		OUT_DIR="${PWD}"
	fi
else
	OUT_DIR="${PWD}"
fi

mkdir -p "${OUT_DIR}"
OUT_DIR_ABS="$(realpath "${OUT_DIR}")"
OUT_FILE="${OUT_DIR_ABS}/${P}-vendor.tar.xz"

# Extract the first upstream URL (and optional '-> filename') from SRC_URI
read -r RAW_URL RAW_DISTFILE < <(awk '
	/^SRC_URI="/ { in_uri=1; next }
	in_uri && /^"/ { in_uri=0; exit }
	in_uri && $1 ~ /^https?:\/\// {
		if ($2 == "->" && $3 != "") {
			print $1, $3
		} else {
			print $1, ""
		}
		exit
	}
' "${EBUILD}")

if [[ -z "${RAW_URL:-}" ]]; then
	echo "Error: failed to extract upstream URL from ${EBUILD}" >&2
	exit 1
fi

expand_vars() {
	local val="$1"
	val="${val//\$\{PN\}/${PN}}"
	val="${val//\$\{PV\}/${PV}}"
	val="${val//\$\{P\}/${P}}"
	printf '%s' "${val}"
}

SRC_URL="$(expand_vars "${RAW_URL}")"
if [[ -n "${RAW_DISTFILE:-}" ]]; then
	SRC_DISTFILE="$(expand_vars "${RAW_DISTFILE}")"
else
	SRC_DISTFILE="$(basename "${SRC_URL}")"
fi

CACHED_SRC="${OUT_DIR_ABS}/${SRC_DISTFILE}"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "${WORKDIR}"' EXIT

if [[ -s "${CACHED_SRC}" ]]; then
	echo ">>> Using cached upstream sources: ${CACHED_SRC}"
else
	echo ">>> Fetching upstream sources: ${SRC_URL}"
	curl -fL --retry 3 -o "${WORKDIR}/${SRC_DISTFILE}.part" "${SRC_URL}"
	mv -f "${WORKDIR}/${SRC_DISTFILE}.part" "${CACHED_SRC}"
	echo ">>> Cached upstream sources to: ${CACHED_SRC}"
fi

echo ">>> Unpacking sources..."
mkdir -p "${WORKDIR}/src"
tar -xf "${CACHED_SRC}" -C "${WORKDIR}/src" --strip-components=1

cd "${WORKDIR}/src"

if [[ ! -f "go.mod" ]]; then
	echo "Error: go.mod not found in the root of unpacked sources" >&2
	exit 1
fi

echo ">>> Generating vendor directory (go mod vendor)..."
export GOTOOLCHAIN=local
go mod vendor

if [[ ! -d "vendor" ]]; then
	echo "Error: vendor/ directory was not created" >&2
	exit 1
fi

echo ">>> Creating deterministic archive: ${OUT_FILE}"
# Deterministic tar flags + multi-threaded xz with fixed block-size for reproducible checksums
tar --sort=name \
	--mtime='UTC 2020-01-01' \
	--owner=0 --group=0 --numeric-owner \
	--pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime \
	-cf - vendor \
	| xz -6 -T0 --block-size=16MiB > "${OUT_FILE}"

echo ">>> Done: ${OUT_FILE}"
sha512sum "${OUT_FILE}"
