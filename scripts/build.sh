#!/bin/bash
# av 同梱用 FFmpeg（9.0 系、LGPL-2.1 以降、外部ライブラリは dav1d のみ）をビルドする。
# msvc-bash.bat 経由で実行する（MSVC x64 + MSYS2 + nasm）。
# 出力: $OUT/prefix/{bin,include,lib}、$OUT/configure-options.txt、$OUT/configure.log
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
OUT=${OUT:-$ROOT/out}
FFMPEG_VER=9.0.3
SRC=$OUT/src/ffmpeg-$FFMPEG_VER
BUILD=$OUT/ffmpeg-build
PREFIX=$OUT/prefix
DEPS=$OUT/deps

command -v cl >/dev/null || { echo "ERROR: cl not in PATH" >&2; exit 1; }
[ "$(command -v link)" != /usr/bin/link ] || { echo "ERROR: MSYS2 link shadows MSVC link" >&2; exit 1; }
command -v nasm >/dev/null || { echo "ERROR: nasm not in PATH" >&2; exit 1; }
[ -f "$DEPS/lib/pkgconfig/dav1d.pc" ] || { echo "ERROR: dav1d not built ($DEPS)" >&2; exit 1; }
[ -d "$SRC" ] || tar -C "$OUT/src" -xf "$OUT/dl/ffmpeg-$FFMPEG_VER.tar.xz"

join() { local IFS=,; echo "$*"; }

DECODERS=(
  # 映像
  h264 hevc vp8 vp9 libdav1d mpeg1video mpeg2video mpeg4 h263 flv
  msmpeg4v1 msmpeg4v2 msmpeg4v3 wmv1 wmv2 wmv3 vc1 theora
  rv10 rv20 rv30 rv40 mjpeg
  vp6 vp6a vp6f
  # 音声
  aac aac_latm mp1 mp1float mp2 mp2float mp3 mp3float ac3 eac3 opus vorbis
  flac alac wmav1 wmav2 wmapro dca truehd mlp cook amrnb amrwb
  adpcm_ms adpcm_ima_wav adpcm_swf nellymoser
  pcm_s16le pcm_s16be pcm_s24le pcm_s24be pcm_s32le pcm_s32be
  pcm_f32le pcm_f32be pcm_f64le pcm_f64be pcm_u8 pcm_s8 pcm_alaw pcm_mulaw
  pcm_dvd pcm_bluray
)
DEMUXERS=(
  mov matroska avi flv asf mpegts mpegps ogg rm
  # コーデック推定用（libavformat/demux.c の fmt_id_type）。MPEG-PS/TS で種別が書かれていない
  # ストリームは、これらの生 ES 分離器で中身を推定する。無いと PSM の無い .mpg/.vob の映像が codec=none になる
  mpegvideo m4v h264 hevc aac ac3 eac3 mp3 dts truehd loas
)
PARSERS=(
  h264 hevc vp8 vp9 av1 mpegvideo mpeg4video h263 vc1 mjpeg vp3 rv34
  aac aac_latm mpegaudio ac3 opus vorbis flac dca mlp cook amr
)

OPTS=(
  --prefix="$PREFIX"
  --toolchain=msvc --arch=x86_64
  --enable-shared --disable-static
  --disable-autodetect --disable-programs --disable-doc
  --disable-avdevice --disable-avfilter --disable-network
  --disable-everything
  --enable-libdav1d
  --enable-decoder="$(join "${DECODERS[@]}")"
  --enable-demuxer="$(join "${DEMUXERS[@]}")"
  --enable-parser="$(join "${PARSERS[@]}")"
  --enable-protocol=file
)

rm -rf "$BUILD" "$PREFIX"
mkdir -p "$BUILD"
cd "$BUILD"
printf '%s\n' "${OPTS[@]}" > "$OUT/configure-options.txt"

PKG_CONFIG_PATH="$DEPS/lib/pkgconfig" "$SRC/configure" "${OPTS[@]}" > "$OUT/configure.log" 2>&1 \
  || { tail -30 "$OUT/configure.log"; tail -30 ffbuild/config.log; exit 1; }

grep -qx 'License: LGPL version 2.1 or later' "$OUT/configure.log" \
  || { echo "ERROR: license is not LGPL-2.1+" >&2; grep '^License' "$OUT/configure.log" >&2; exit 1; }
grep -q '^x86 assembler *nasm' "$OUT/configure.log" || { echo "ERROR: nasm not used" >&2; exit 1; }

make -j"$(nproc)" > make.log 2>&1 || { tail -40 make.log; exit 1; }
make install > install.log 2>&1 || { tail -40 install.log; exit 1; }
ls -l "$PREFIX/bin"
