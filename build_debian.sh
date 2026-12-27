#!/bin/bash
mise_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$mise_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <mise_version> <build_version> [architecture]"
    echo "Example: $0 2026.12.20 1 arm64"
    echo "Example: $0 2026.12.20 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, armhf, all"
    exit 1
fi

# Upstream tags carry a v prefix (v2026.12.20).
UPSTREAM_URL="https://github.com/jdx/mise/releases/download/v${mise_VERSION}"
RAW_URL="https://raw.githubusercontent.com/jdx/mise/v${mise_VERSION}"

# Map a Debian architecture to upstream's asset name. These are the glibc
# builds, the same binaries upstream puts in its own .deb (mise.jdx.dev/deb).
# Upstream publishes nothing else for Linux besides musl twins of these.
get_mise_release() {
    case "$1" in
        "amd64") echo "mise-v${mise_VERSION}-linux-x64" ;;
        "arm64") echo "mise-v${mise_VERSION}-linux-arm64" ;;
        "armhf") echo "mise-v${mise_VERSION}-linux-armv7" ;;
        *)       echo "" ;;
    esac
}

# glibc floor, measured on every arch with
# readelf --dyn-syms -W mise | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -1
# is 2.18 (below every suite's glibc). NEEDED: libc, libm, libdl, librt,
# libpthread (all libc6) and libgcc_s.
MISE_DEPENDS="libc6 (>= 2.18), libgcc-s1"

# Download upstream's checksum list once.
download_shasums() {
    rm -f SHASUMS256.txt
    if ! wget -q "${UPSTREAM_URL}/SHASUMS256.txt"; then
        echo "❌ Failed to download SHASUMS256.txt"
        return 1
    fi
}

# Download a release tarball, check it against upstream's SHASUMS256.txt and
# extract it. Every tarball holds mise/bin/mise and mise/man/man1/mise.1, so
# each one is extracted into a directory named after the asset.
download_release() {
    local release=$1

    rm -rf "$release" "${release}.tar.gz" || true

    if ! wget -q "${UPSTREAM_URL}/${release}.tar.gz"; then
        echo "❌ Failed to download ${release}.tar.gz"
        return 1
    fi

    if ! grep -E "  (\./)?${release}\.tar\.gz$" SHASUMS256.txt | sed 's#  \./#  #' | sha256sum -c --quiet -; then
        echo "❌ ${release}.tar.gz does not match upstream's SHASUMS256.txt"
        return 1
    fi

    mkdir -p "$release"
    if ! tar -xzf "${release}.tar.gz" -C "$release"; then
        echo "❌ Failed to extract ${release}.tar.gz"
        return 1
    fi
    rm -f "${release}.tar.gz"

    if [ ! -f "$release/mise/bin/mise" ] || [ ! -f "$release/mise/man/man1/mise.1" ]; then
        echo "❌ Unexpected tarball layout for $release (missing mise/bin/mise or mise/man/man1/mise.1)"
        return 1
    fi
    chmod +x "$release/mise/bin/mise"
}

# Shell completions are committed in upstream's tree (completions/) and are
# the files upstream's own .deb ships. The source package takes them from the
# orig tarball; here they come from the same tag.
download_completions() {
    rm -rf completions
    mkdir -p completions
    for f in mise.bash _mise mise.fish; do
        if ! wget -q "${RAW_URL}/completions/${f}" -O "completions/${f}"; then
            echo "❌ Failed to download completions/${f}"
            return 1
        fi
    done
    # Fail loudly if a file is not what we expect.
    grep -q '_usage_complete_mise' completions/mise.bash || return 1
    grep -q '^#compdef mise' completions/_mise || return 1
    grep -q "^complete -c 'mise'" completions/mise.fish || return 1
}

build_architecture() {
    local build_arch=$1
    local mise_release

    mise_release=$(get_mise_release "$build_arch")
    if [ -z "$mise_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $mise_release"

    if ! download_release "$mise_release"; then
        echo "❌ Failed to prepare mise binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture.
    # The fixed ~griffo keeps it below a distro's own build of the same version.
    FULL_VERSION="$mise_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "mise-$build_arch" \
        --build-arg mise_VERSION="$mise_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg MISE_RELEASE="$mise_release" \
        --build-arg MISE_DEPENDS="$MISE_DEPENDS"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "mise-$build_arch")"
    if ! docker cp "$id:/mise_$FULL_VERSION.deb" - > "./mise_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./mise_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    rm -rf "$mise_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! download_shasums || ! download_completions; then
    exit 1
fi

if [ "$ARCH" = "all" ]; then
    echo "🚀 Building mise $mise_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    ARCHITECTURES=("amd64" "arm64" "armhf")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la mise_*.deb
else
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions SHASUMS256.txt
