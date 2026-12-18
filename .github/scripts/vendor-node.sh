#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

# Usage:
#   ./scripts/vendor-node.sh <category/package> <version> [output_dir]
# Examples:
#   ./scripts/vendor-node.sh sci-ml/llama-swap 284
#   ./scripts/vendor-node.sh sci-ml/llama-swap 284 /var/cache/distfiles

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
OUT_FILE="$(realpath "${OUT_DIR}")/${P}-node_modules.tar.xz"

# Extract the first upstream URL from SRC_URI (same logic as vendor-go.sh)
RAW_URL=$(awk '
	/^SRC_URI="/ { in_uri=1; next }
	in_uri && /^"/ { in_uri=0; exit }
	in_uri && /http/ { print $1; exit }
' "${EBUILD}")

if [[ -z "${RAW_URL}" ]]; then
	echo "Error: failed to extract upstream URL from ${EBUILD}" >&2
	exit 1
fi

SRC_URL="${RAW_URL//\$\{PN\}/${PN}}"
SRC_URL="${SRC_URL//\$\{PV\}/${PV}}"
SRC_URL="${SRC_URL//\$\{P\}/${P}}"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "${WORKDIR}"' EXIT

echo ">>> Fetching upstream sources: ${SRC_URL}"
curl -fL --retry 3 -o "${WORKDIR}/src.tar.gz" "${SRC_URL}"

echo ">>> Unpacking sources..."
mkdir -p "${WORKDIR}/src"
tar -xf "${WORKDIR}/src.tar.gz" -C "${WORKDIR}/src" --strip-components=1

cd "${WORKDIR}/src"

# Gracefully skip packages without a Node.js UI
if [[ ! -d "ui" || ! -f "ui/package.json" ]]; then
	echo ">>> Skipping: no ui/ directory or ui/package.json in upstream"
	exit 0
fi

if [[ ! -f "ui/package-lock.json" ]]; then
	echo "Error: ui/package-lock.json not found (needed for reproducible install)" >&2
	exit 1
fi

cd ui

echo ">>> Installing UI dependencies (npm ci)..."
export NPM_CONFIG_UPDATE_NOTIFIER=false
export NPM_CONFIG_AUDIT=false
export NPM_CONFIG_FUND=false
npm ci --no-audit --no-fund

# Newer npm blocks postinstall scripts by default (allowScripts).
# esbuild's install.js is required for the platform binary to work.
echo ">>> Rebuilding esbuild to run its postinstall..."
npm rebuild esbuild || true

if [[ ! -d "node_modules" ]]; then
	echo "Error: node_modules/ was not created" >&2
	exit 1
fi

echo ">>> Verifying esbuild binary is usable..."
if ! ./node_modules/.bin/esbuild --version >/dev/null 2>&1; then
	echo "Error: esbuild binary is not runnable; postinstall scripts were likely blocked" >&2
	echo "Hint: try 'npm rebuild esbuild' or approve esbuild in npm install-scripts" >&2
	exit 1
fi

echo ">>> Creating deterministic archive: ${OUT_FILE}"
tar --sort=name \
	--mtime='UTC 2020-01-01' \
	--owner=0 --group=0 --numeric-owner \
	--pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime \
	-cf - node_modules \
	| xz -6 -T1 > "${OUT_FILE}"

echo ">>> Done: ${OUT_FILE}"
sha512sum "${OUT_FILE}"
