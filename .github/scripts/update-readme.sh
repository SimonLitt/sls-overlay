#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
README="${REPO_ROOT}/README.md"

[[ -f "${README}" ]] || { echo "README.md not found" >&2; exit 1; }

generate_table() {
	echo "| Category / Package | Description |"
	echo "| :--- | :--- |"

	local pkg_dir category pkg latest_ebuild desc
	while IFS= read -r pkg_dir; do
		pkg_dir="${pkg_dir#"${REPO_ROOT}"/}"
		category="${pkg_dir%%/*}"
		pkg="${pkg_dir#*/}"

		# Take the ebuild with the latest version in the directory
		latest_ebuild="$(find "${REPO_ROOT}/${pkg_dir}" -maxdepth 1 -name '*.ebuild' | sort -V | tail -n1)"
		[[ -n "${latest_ebuild}" ]] || continue

		# Extract the DESCRIPTION="..." value without executing the ebuild code
		desc="$(sed -nE 's/^DESCRIPTION="([^"]*)".*/\1/p' "${latest_ebuild}" | head -n1)"
		if [[ -z "${desc}" ]]; then
			case "${category}" in
				acct-group) desc="System group: ${pkg}" ;;
				acct-user)  desc="System user: ${pkg}" ;;
				*)          desc="No description" ;;
			esac
		fi

		printf '| [`%s/%s`](%s/%s/) | %s |\n' "${category}" "${pkg}" "${category}" "${pkg}" "${desc}"
	done < <(find "${REPO_ROOT}" -mindepth 2 -maxdepth 2 -type d ! -path '*/.*' ! -path "${REPO_ROOT}/metadata/*" ! -path "${REPO_ROOT}/profiles/*" | LC_ALL=C sort)
}

NEW_TABLE="$(generate_table)"

# Replace the content between "## Available Packages" and the next heading "## "
awk -v table="${NEW_TABLE}" '
	/^## Available Packages$/ {
		print
		print ""
		print table
		print ""
		in_section = 1
		next
	}
	in_section && /^## / {
		in_section = 0
	}
	!in_section {
		print
	}
' "${README}" > "${README}.tmp"

mv "${README}.tmp" "${README}"
echo "README.md successfully updated."
