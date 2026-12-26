#!/usr/bin/env bash
set -euo pipefail

BLOOD="${BLOOD:-blood}"

if ! command -v "$BLOOD" >/dev/null 2>&1; then
  echo "error: 'blood' compiler not found on PATH."
  echo "Install it on Ubuntu/WSL with:"
  echo "  curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh"
  echo "  export PATH=\"\$HOME/.blood/bin:\$PATH\""
  exit 1
fi

if ! command -v wasm-ld >/dev/null 2>&1; then
  echo "error: 'wasm-ld' not found on PATH (needed for wasm32 linking)."
  echo "Install it on Ubuntu/WSL with:"
  echo "  sudo apt-get update && sudo apt-get install -y lld"
  exit 1
fi

echo "==> Checking Blood package..."
"$BLOOD" check .

echo "==> Running native unit & property tests..."
"$BLOOD" test sand_tests.blood

echo "==> Building freestanding WebAssembly module (wasm32-unknown-unknown)..."
"$BLOOD" build sand --cdylib --target wasm32-unknown-unknown --release -o sand.wasm

RAW_BYTES=$(wc -c < sand.wasm | tr -d ' ')
GZIP_BYTES=$(gzip -9 -n -c sand.wasm | wc -c | tr -d ' ')

printf '{"rawBytes": %s, "gzipBytes": %s, "compiler": "%s"}\n' \
  "$RAW_BYTES" \
  "$GZIP_BYTES" \
  "$("$BLOOD" --version | head -n 1 | sed 's/"/\\"/g')" > wasm-meta.json

echo "==> Built sand.wasm"
echo "    Raw:  ${RAW_BYTES} bytes"
echo "    Gzip: ${GZIP_BYTES} bytes"
echo "    Meta: wasm-meta.json"
