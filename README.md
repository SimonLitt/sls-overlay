# sls-overlay

Gentoo ebuild repository maintained by Simon Litt. 

This repository focuses on:
* **Missing packages:** Software not yet available in the main Gentoo tree or other public overlays (along with their direct dependencies to keep the repository self-contained).
* **Hotfixes:** Temporary fixes for broken packages until issues are resolved upstream or in the official Gentoo repository.
* **Customizations & Version bumps:** Significantly reworked ebuilds or newer versions not yet available elsewhere.

## Available Packages

| Category / Package | Version | Description |
| :--- | :--- | :--- |
| [`app-misc/freeplane-bin`](app-misc/freeplane-bin/) | `1.13.5` | Java application for Mind Mapping, Knowledge and Project Management |
| [`dev-util/bats-file`](dev-util/bats-file/) | `0.4.0` | Common filesystem assertions and temporary directory helpers for Bats |
| [`dev-util/bats-support`](dev-util/bats-support/) | `0.3.0` | Supporting library for Bats test helpers |
| [`media-gfx/orcaslicer-bin`](media-gfx/orcaslicer-bin/) | `2.5.4` | G-code generator for 3D printers (Bambu, Prusa, Voron, Creality) |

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
sync-uri = https://github.com/SimonLitt/sls-overlay.git
priority = 50
auto-sync = yes
```

Then sync the repository:

```bash
emaint sync -r sls-overlay
```
## Maintenance Policy

Packages in this repository are maintained on a best-effort basis for personal use and may be updated or removed without notice if they are no longer needed or become superseded by the main Gentoo repository.

## License

The ebuilds and metadata in this repository are distributed under the terms of the **GNU General Public License v2** (`GPL-2`), unless stated otherwise in individual files.
