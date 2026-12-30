![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/mise-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/mise-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/mise-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/mise-debian)

<h1>
   <p align="center">
     <a href="https://mise.jdx.dev"><img src="https://github.com/dariogriffo/mise-debian/blob/main/mise-logo.svg" alt="mise Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/mise-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>mise for Debian
   </p>
</h1>
<p align="center">
 mise (mise-en-place) manages dev tool versions, environment variables and project tasks in one CLI.
</p>

# mise for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [mise](https://github.com/jdx/mise/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures (all distributions):
- amd64 (x86_64)
- arm64 (aarch64)
- armhf (ARMv7)

Upstream publishes no Linux builds for i386, armel, ppc64el, s390x or riscv64,
so those architectures are absent.

The binaries are upstream's own glibc release builds (the same files upstream
puts in its own `.deb`), repackaged unchanged and checked against upstream's
`SHASUMS256.txt`. Their glibc floor is 2.18 on every architecture, so they
run on every suite; they depend only on `libc6` and `libgcc-s1`.

### Same package as upstream's apt repository

Upstream runs its own apt repository (`mise.jdx.dev/deb`, amd64 and arm64)
with a package called `mise`. This package uses the same name and the same
paths: `/usr/bin/mise`, the man page, the completions, and
`/usr/lib/mise/mise-self-update-instructions.toml`. Its version
`<ver>-<build>~griffo` sorts above upstream's `<ver>` and below the next
release, so `apt upgrade` replaces upstream's package in place. The one path
that differs is zsh's: `_mise` goes in `/usr/share/zsh/vendor-completions`,
where Debian's and Ubuntu's zsh look for it (upstream's `.deb` puts it in
`/usr/share/zsh/site-functions`, which their zsh does not search).

### Updates come through apt

As in upstream's `.deb`, the file
`/usr/lib/mise/mise-self-update-instructions.toml` turns off
`mise self-update` (and `self_update.auto`): mise prints the apt command to
run instead.

### Network use

mise sends no analytics. `mise version` and `mise --version` fetch
`mise.jdx.dev/releases.tsv` at most once a day to tell you about a newer
mise; set `MISE_DISABLE_UPDATE_WARNING=true` (setting
`disable_update_warning`) to stop that. Tool version lists come from
mise-versions (`mise-versions.jdx.dev`) unless `MISE_USE_VERSIONS_HOST=false`;
`MISE_OFFLINE=true` blocks every HTTP request.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the mise source code, see
[mise](https://github.com/jdx/mise/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-mise-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-mise-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/mise-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y mise
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/mise-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <mise_version> <build_version> <architecture>
# Example: ./build.sh 2026.12.20 1 arm64
```

### Build for all architectures
```sh
./build.sh <mise_version> <build_version> all
# Example: ./build.sh 2026.12.20 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf)

## Disclaimer

- This repo is not open for issues related to mise. This repo is only for _unofficial_ Debian packaging.

