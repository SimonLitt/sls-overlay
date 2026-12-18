# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit acct-user

DESCRIPTION="User for llama-swap service"
ACCT_USER_ID=-1
ACCT_USER_HOME=/var/lib/llama-swap
ACCT_USER_HOME_PERMS=0750
ACCT_USER_GROUPS=( llama-swap video )

acct-user_add_deps
