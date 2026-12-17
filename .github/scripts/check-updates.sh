#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
GH_REPO="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is not set}"

get_latest_upstream() {
	local upstream_repo="$1"
	local tag=""

	# First, try /releases/latest (ignores pre-release and nightly)
	tag="$(gh api "repos/${upstream_repo}/releases/latest" --jq '.tag_name' 2>/dev/null || true)"

	# If no releases exist (tags are used instead, e.g. in bats-*), take the first tag
	if [[ -z "${tag}" || "${tag}" == "null" ]]; then
		tag="$(gh api "repos/${upstream_repo}/tags" --jq '.[0].name' 2>/dev/null || true)"
	fi

	# Strip version prefixes (v2.5.4 -> 2.5.4, release-1.13.5 -> 1.13.5)
	echo "${tag}" | sed -E 's/^(v|release[-_]?)//i'
}

while IFS= read -r pkg_dir; do
	rel_dir="${pkg_dir#"${REPO_ROOT}"/}"
	metadata="${pkg_dir}/metadata.xml"
	[[ -f "${metadata}" ]] || continue

	# Extract owner/repo from <remote-id type="github">...</remote-id>
	upstream_repo="$(sed -nE 's/.*<remote-id type="github">([^<]+)<\/remote-id>.*/\1/p' "${metadata}" | head -n1)"
	[[ -n "${upstream_repo}" ]] || continue

	# Find the highest local version based on .ebuild filenames
	local_ver="$(find "${pkg_dir}" -maxdepth 1 -name '*.ebuild' -printf '%f\n' \
		| sed -E 's/^.*-([0-9][0-9a-zA-Z._-]*)\.ebuild$/\1/; s/-r[0-9]+$//' \
		| sort -V | tail -n1)"
	[[ -n "${local_ver}" ]] || continue

	upstream_ver="$(get_latest_upstream "${upstream_repo}")"
	[[ -n "${upstream_ver}" && "${upstream_ver}" != "null" ]] || continue

	# Check that upstream_ver is strictly newer than local_ver
	if [[ "${upstream_ver}" != "${local_ver}" ]] && \
	   [[ "$(printf '%s\n%s\n' "${local_ver}" "${upstream_ver}" | sort -V | tail -n1)" == "${upstream_ver}" ]]; then

		issue_title="${rel_dir}: update to ${upstream_ver}"

		# Check if an open issue with this title already exists
		existing="$(gh issue list --repo "${GH_REPO}" --state open --search "\"${issue_title}\" in:title" --json title --jq 'length')"
		if [[ "${existing}" -eq 0 ]]; then
			gh issue create \
				--repo "${GH_REPO}" \
				--title "${issue_title}" \
				--body "New upstream version **${upstream_ver}** is available for \`${rel_dir}\` (current in overlay: \`${local_ver}\`).

Upstream: https://github.com/${upstream_repo}/releases"
		fi
	fi
done < <(find "${REPO_ROOT}" -mindepth 2 -maxdepth 2 -type d ! -path '*/.*' ! -path "${REPO_ROOT}/metadata/*" ! -path "${REPO_ROOT}/profiles/*" | LC_ALL=C sort)
