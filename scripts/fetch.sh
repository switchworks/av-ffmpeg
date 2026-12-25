#!/bin/bash
# ソース tarball を取得し、固定した SHA-256 で検証して展開する。
# SHA-256 は取得した原本の値（FFmpeg は 2026-12-25、dav1d は 2026-11-18。FFmpeg は公式署名 FCF986EA15E6E293A5644F10B4322F04D67658D8 で、
# dav1d は配布元の .sha256 で検証済み）。
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${OUT:-$ROOT/out}
mkdir -p "$OUT/dl" "$OUT/src"

fetch() { # url sha256
  local url=$1 sum=$2 f
  f=$OUT/dl/$(basename "$url")
  [ -f "$f" ] || curl -sfL -o "$f" "$url"
  echo "$sum  $f" | sha256sum -c --quiet - || { echo "ERROR: sha256 mismatch: $f" >&2; exit 1; }
  rm -rf "$OUT/src/$(basename "$f" .tar.xz)"
  tar -C "$OUT/src" -xf "$f"
  echo "ok $(basename "$f")"
}

fetch https://ffmpeg.org/releases/ffmpeg-9.0.3.tar.xz \
      ca9648b3add91f598ae8fecdddc18d8e58adc210efff22fd14a3ed39664aa7da
fetch https://downloads.videolan.org/pub/videolan/dav1d/1.5.5/dav1d-1.5.5.tar.xz \
      ca96b1d0ba3f01f55de7231d775892b64994ba061aaeeaaa4f662a390b3abf9e
