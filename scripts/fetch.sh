#!/bin/bash
# ソース tarball を取得し、固定した SHA-256 で検証して展開する。
# SHA-256 は 2026-11-18 に取得した原本の値（FFmpeg は公式署名 FCF986EA15E6E293A5644F10B4322F04D67658D8 で、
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

fetch https://ffmpeg.org/releases/ffmpeg-9.0.2.tar.xz \
      8c3850283eb25fa026482078a04051e0be17347b09ef81a0849bec15a96e002e
fetch https://downloads.videolan.org/pub/videolan/dav1d/1.5.5/dav1d-1.5.5.tar.xz \
      ca96b1d0ba3f01f55de7231d775892b64994ba061aaeeaaa4f662a390b3abf9e
