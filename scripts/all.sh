#!/bin/bash
# 全工程: 取得 → dav1d → FFmpeg → 依存先とライセンスの検査 → 配布用フォルダ。msvc-bash.bat 経由で実行する。
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${OUT:-$(cd "$HERE/.." && pwd)/out}
export OUT

bash "$HERE/fetch.sh"
bash "$HERE/step1-dav1d.sh"
bash "$HERE/build.sh"

# 受け入れ基準 1〜3 の機械検査
DLLS="avcodec-63 avformat-63 avutil-61 swscale-10 swresample-7"
ALLOWED=" KERNEL32.dll bcrypt.dll $(for d in $DLLS; do printf '%s.dll ' "$d"; done)"
for d in $DLLS; do
  f=$OUT/prefix/bin/$d.dll
  [ -f "$f" ] || { echo "ERROR: missing $d.dll" >&2; exit 1; }
  deps=$(dumpbin -nologo -dependents "$(cygpath -w "$f")" | grep -iE '^ +[^ ]+\.dll$' | tr -d ' \r')
  echo "$deps" | grep -qx KERNEL32.dll || { echo "ERROR: could not read dependents of $d.dll" >&2; exit 1; }
  for dep in $deps; do
    case "$ALLOWED" in *" $dep "*) ;; *) echo "ERROR: $d.dll depends on $dep" >&2; exit 1 ;; esac
  done
done
grep -A1 '^External libraries:' "$OUT/configure.log" | tail -1 | grep -qx 'libdav1d' \
  || { echo "ERROR: external libraries are not exactly libdav1d" >&2; exit 1; }
( cd "$OUT/prefix/bin" && sha256sum *.dll ) > "$OUT/dll-sha256.txt"
( cd "$OUT/dl" && sha256sum ffmpeg-*.tar.xz dav1d-*.tar.xz ) > "$OUT/source-sha256.txt"

# 配布用フォルダ: DLL・ヘッダ・.lib・ライセンス・ビルド条件
PKG=$OUT/package
rm -rf "$PKG"
mkdir -p "$PKG/licenses"
cp -r "$OUT/prefix/bin" "$OUT/prefix/include" "$OUT/prefix/lib" "$PKG/"
cp "$OUT/src/ffmpeg-9.0.3/COPYING.LGPLv2.1" "$PKG/licenses/FFmpeg-COPYING.LGPLv2.1"
cp "$OUT/src/dav1d-1.5.5/COPYING" "$PKG/licenses/dav1d-COPYING"
cp "$OUT/configure-options.txt" "$OUT/dll-sha256.txt" "$OUT/source-sha256.txt" "$PKG/"
echo "ALL OK: $(du -cb "$OUT"/prefix/bin/*.dll | tail -1 | cut -f1) bytes"
