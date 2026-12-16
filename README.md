# sls-overlay

Simon Litt's personal Gentoo overlay (ebuild repository).

## Available Packages

| Category / Package | Version | Description |
| :--- | :--- | :--- |
| `dev-util/bats-file` | `0.4.0` | Common filesystem assertions and temporary directory helpers for Bats |
| `dev-util/bats-support` | `0.3.0` | Supporting library for Bats test helpers |

## Installation

### Using `eselect-repository` (Recommended)

Add the repository directly via Git URL:

```bash
eselect repository add sls-overlay git https://github.com/SimonLitt/sls-overlay.git
emaint sync -r sls-overlay
```

### Manual configuration via `/etc/portage/repos.conf/`

Create `/etc/portage/repos.conf/sls-overlay.conf`:

```ini
[sls-overlay]
location = /var/db/repos/sls-overlay
sync-type = git
sync-uri = https://github.com/SimonLitt/sls-overlay
priority = 50
auto-sync = yes
```

Then sync the repository:

```bash
emaint sync -r sls-overlay
```

## License

The ebuilds and metadata in this repository are distributed under the terms of the **GNU General Public License v2** (`GPL-2`), unless stated otherwise in individual files.
