#!/bin/sh
set -eu

REPO="Scythe-Technology/zune"
GITHUB="https://github.com"
TAG="${1:-}"

if [ -z "${HOME:-}" ] || [ ! -d "$HOME" ]; then
  echo "error: HOME is not set or does not exist" >&2
  exit 1
fi

command -v curl  >/dev/null || { echo "error: curl is required"  >&2; exit 1; }
command -v unzip >/dev/null || { echo "error: unzip is required" >&2; exit 1; }

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

case "$ARCH" in
  x86_64|amd64) ARCH="x86_64" ;;
  aarch64|arm64) ARCH="aarch64" ;;
  *) echo "error: unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

case "$OS" in
  linux)
    if [ -e "/lib/ld-musl-$ARCH.so.1" ]; then
      PLATFORM="linux-$ARCH-musl"
    else
      PLATFORM="linux-$ARCH-gnu"
    fi
    ;;
  darwin) PLATFORM="macos-$ARCH-none" ;;
  freebsd) PLATFORM="freebsd-$ARCH-none" ;;
  openbsd) PLATFORM="openbsd-$ARCH-none" ;;
  netbsd) PLATFORM="netbsd-$ARCH-none" ;;
  *) echo "error: unsupported OS: $OS" >&2; exit 1 ;;
esac

ASSET_NAME="zune-$PLATFORM.zip"

if [ -n "$TAG" ]; then
  DOWNLOAD_URL="$GITHUB/$REPO/releases/download/$TAG/$ASSET_NAME"
  VERSION="$TAG"
else
  DOWNLOAD_URL=$(curl -fsS -o /dev/null -w '%{redirect_url}' \
    "$GITHUB/$REPO/releases/latest/download/$ASSET_NAME")
  VERSION=${DOWNLOAD_URL##*/download/}
  VERSION=${VERSION%%/*}
  if [ -z "$DOWNLOAD_URL" ] || [ -z "$VERSION" ] || [ "$VERSION" = "$DOWNLOAD_URL" ]; then
    echo "error: no release asset found for $PLATFORM" >&2
    exit 1
  fi
fi

ZUNE_DIR="$HOME/.zune"
RUNTIME_DIR="$ZUNE_DIR/runtime"
mkdir -p "$ZUNE_DIR"

TMPZIP=$(mktemp) || exit 1
TMPDIR=$(mktemp -d "$ZUNE_DIR/.runtime.XXXXXX") || exit 1
trap 'rm -rf "$TMPZIP" "$TMPDIR"' EXIT

echo "installing zune $VERSION ($PLATFORM)..."
curl -fsSL -o "$TMPZIP" "$DOWNLOAD_URL"
unzip -q -o "$TMPZIP" -d "$TMPDIR"

if [ ! -f "$TMPDIR/zune" ]; then
  echo "error: binary not found inside zip" >&2
  exit 1
fi

chmod +x "$TMPDIR/zune"
rm -rf "$RUNTIME_DIR"
mv "$TMPDIR" "$RUNTIME_DIR"

echo "installed zune $VERSION ($PLATFORM)"
echo "  path: $RUNTIME_DIR/zune"

LOCAL_BIN="$HOME/.local/bin"
PATH_DIR="$RUNTIME_DIR"
if [ -d "$LOCAL_BIN" ]; then
  ln -sfn "$RUNTIME_DIR/zune" "$LOCAL_BIN/zune"
  echo "  link: $LOCAL_BIN/zune"
  PATH_DIR="$LOCAL_BIN"
fi

case ":$PATH:" in
  *:"$PATH_DIR":*) ;;
  *)
    echo
    echo "add zune to your PATH:"
    case "$(basename "${SHELL:-}")" in
      fish)
        echo "  fish_add_path $PATH_DIR"
        ;;
      *)
        echo "  export PATH=\"\$PATH:$PATH_DIR\""
        ;;
    esac
    ;;
esac
