#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

RELEASE_FLAG=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --release)
      RELEASE_FLAG="--release=safe"
      # RELEASE_FLAG="--release=small"
      shift
      ;;
    *)
      echo "Unknown parameter passed: $1"
      exit 1
      ;;
  esac
done

# translate-c still pins arocc to codeberg.org, which drops CI connections
# (HTTP/2 resets, 504s). Seed that one package from its GitHub mirror at the
# same commit; Zig looks packages up by hash in zig-pkg/ and will not fetch it.
ARO_PKG="aro-0.0.0-JSD1QtuBNwCASyBtNF3pqTl_W3oAJQGEVyFAtrBSE_Pa"
if [ ! -d "zig-pkg/$ARO_PKG" ]; then
  tmp_dir=$(mktemp -d)
  trap 'rm -rf "$tmp_dir"' EXIT
  curl -fsSL "https://github.com/Vexu/arocc/archive/d0c8c4d9c55daa7ef6e40cf0f630a5b5e900989b.tar.gz" \
    | tar -xz --strip-components=1 -C "$tmp_dir"
  mkdir -p zig-pkg
  mv "$tmp_dir" "zig-pkg/$ARO_PKG"
  trap - EXIT
fi

zig build compress-wasm -Dtarget=x86_64-linux-gnu $RELEASE_FLAG
mkdir -p dist/
cp zig-out/bin/pokebin dist/
cp zig-out/bin/wasm.wasm.br dist/
cp zig-out/bin/web_wasm.wasm.br dist/
pushd web
pnpm i 
pnpm run build
popd
