#!/bin/bash
# Step 1: dav1d を静的ライブラリ（/MT）としてビルドする。msvc-bash.bat 経由で実行する。
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${OUT:-$ROOT/out}
DAV1D_VER=1.5.5
SRC=$OUT/src/dav1d-$DAV1D_VER
BUILD=$OUT/dav1d-build
PREFIX=$OUT/deps
PYTHON=${PYTHON:-"/c/Program Files/Python310/python.exe"}
export PATH="$PATH:$(cygpath -u "$(dirname "$PYTHON")")/Scripts"

command -v cl >/dev/null || { echo "ERROR: cl not in PATH" >&2; exit 1; }
command -v ninja >/dev/null || { echo "ERROR: ninja not in PATH" >&2; exit 1; }

if [ ! -d "$SRC" ]; then
  tar -C "$OUT/src" -xf "$OUT/dl/dav1d-$DAV1D_VER.tar.xz"
fi
rm -rf "$BUILD"

"$PYTHON" -m mesonbuild.mesonmain setup "$(cygpath -m "$BUILD")" "$(cygpath -m "$SRC")" \
  --prefix="$(cygpath -m "$PREFIX")" --libdir=lib \
  --buildtype=release \
  -Ddefault_library=static -Db_vscrt=mt \
  -Denable_tools=false -Denable_tests=false -Denable_examples=false
"$PYTHON" -m mesonbuild.mesonmain install -C "$(cygpath -m "$BUILD")" >/dev/null
grep -q 'Program nasm found: YES' "$BUILD/meson-logs/meson-log.txt" || { echo "ERROR: dav1d built without nasm" >&2; exit 1; }
# meson は MSVC でも静的ライブラリを libdav1d.a と名付ける。FFmpeg の msvc ツールチェインは -ldav1d を dav1d.lib に読み替えるので複製を置く
cp "$PREFIX/lib/libdav1d.a" "$PREFIX/lib/dav1d.lib"
PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig" pkg-config --exists dav1d
echo "pkg-config: dav1d $(PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig" pkg-config --modversion dav1d)"
