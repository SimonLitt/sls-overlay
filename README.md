# sls-overlay

Gentoo ebuild repository maintained by Simon Litt. 

This repository focuses on:
* **Missing packages:** Software not yet available in the main Gentoo tree or other public overlays (along with their direct dependencies to keep the repository self-contained).
* **Hotfixes:** Temporary fixes for broken packages until issues are resolved upstream or in the official Gentoo repository.
* **Customizations & Version bumps:** Significantly reworked ebuilds or newer versions not yet available elsewhere.

## Available Packages

| Category / Package | Description |
| :--- | :--- |
| [`acct-group/llama-swap`](acct-group/llama-swap/) | System group: llama-swap |
| [`acct-user/llama-swap`](acct-user/llama-swap/) | User for llama-swap service |
| [`app-misc/freeplane-bin`](app-misc/freeplane-bin/) | Java application for Mind Mapping, Knowledge and Project Management |
| [`dev-python/pydub`](dev-python/pydub/) | Manipulate audio with a simple and easy high level interface |
| [`dev-util/bats-file`](dev-util/bats-file/) | Common filesystem assertions for Bats |
| [`dev-util/bats-support`](dev-util/bats-support/) | Supporting library for Bats test helpers |
| [`kde-apps/kate-ai`](kde-apps/kate-ai/) | AI code assist and agent plugin for Kate editor |
| [`media-gfx/orcaslicer-bin`](media-gfx/orcaslicer-bin/) | G-code generator for 3D printers (Bambu, Prusa, Voron, Creality) |
| [`media-sound/mp3splt-gtk`](media-sound/mp3splt-gtk/) | GTK+ based utility to split mp3/ogg without decoding [local C23 hotfix] |
| [`net-dns/dnsmasq`](net-dns/dnsmasq/) | Small forwarding DNS server |
| [`sci-ml/jan-bin`](sci-ml/jan-bin/) | Open-source offline alternative to ChatGPT running local LLMs |
| [`sci-ml/llama-swap`](sci-ml/llama-swap/) | Reliable LLM model swapping proxy for llama.cpp / vllm / etc. |
| [`sci-ml/newelle`](sci-ml/newelle/) | Ultimate Virtual Assistant for Linux built with GTK4 and Libadwaita |

## Installation

### Using `eselect-repository` (Recommended)

Enable the repository from the official Gentoo repositories list:

```bash
eselect repository enable sls-overlay
emaint sync -r sls-overlay
```

Alternatively, add it directly via Git URL (useful if your local `eselect-repository` cache hasn't updated yet):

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
