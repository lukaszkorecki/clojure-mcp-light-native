#!/usr/bin/env bash
set -euo pipefail

readonly BINARIES=(clj-nrepl-eval clj-paren-repair)
readonly PROJECT="clojure-mcp-light-native"

# Version tracks the upstream submodule tag.
if ! TAG="$(git -C clojure-mcp-light describe --tags --exact-match HEAD 2>/dev/null)"; then
    echo "Error: submodule clojure-mcp-light is not on a tagged commit" >&2
    echo "       checkout an upstream tag (e.g. git -C clojure-mcp-light checkout v0.2.2) first" >&2
    exit 1
fi
readonly TAG
readonly VERSION="${TAG#v}"

case "$(uname -s)-$(uname -m)" in
    Darwin-arm64)  PLATFORM="macos-arm64" ;;
    Darwin-x86_64) PLATFORM="macos-x86_64" ;;
    *) echo "Error: unsupported platform $(uname -sm) (only macOS is supported)" >&2; exit 1 ;;
esac
readonly PLATFORM

echo "Preparing release ${TAG} for ${PLATFORM}..."

for bin in "${BINARIES[@]}"; do
    if [[ ! -f "./bin/${bin}" ]]; then
        echo "Error: ./bin/${bin} not found. Run 'mise run build:all' first." >&2
        exit 1
    fi
done

# Stage platform-suffixed copies so asset filenames on GitHub carry the arch.
readonly STAGE="./bin/release-${PLATFORM}"
rm -rf "$STAGE"
mkdir -p "$STAGE"
for bin in "${BINARIES[@]}"; do
    cp "./bin/${bin}" "${STAGE}/${bin}-${PLATFORM}"
done

readonly TARBALL="${STAGE}/${PROJECT}-${VERSION}-${PLATFORM}.tar.gz"
echo "Creating tarball ${TARBALL}..."
tar -czf "$TARBALL" -C bin "${BINARIES[@]}"

ASSETS=("$TARBALL")
for bin in "${BINARIES[@]}"; do
    ASSETS+=("${STAGE}/${bin}-${PLATFORM}")
done

if gh release view "$TAG" &>/dev/null; then
    echo "Release ${TAG} already exists — uploading ${PLATFORM} assets."
    gh release upload "$TAG" --clobber "${ASSETS[@]}"
else
    gh release create "$TAG" \
        --title "${PROJECT} ${TAG}" \
        --notes "Native binaries for clojure-mcp-light ${TAG}." \
        "${ASSETS[@]}"
fi

echo "Release ${TAG} ready: $(gh release view "$TAG" --json url -q .url)"
