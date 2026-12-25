# av-ffmpeg

Build scripts for the FFmpeg DLLs bundled with **av** (an image / video viewer for Windows).

**This is an unofficial build. It is not affiliated with or endorsed by the FFmpeg project.**
FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.

- FFmpeg 9.0.3, licensed under **LGPL 2.1 or later** (no `--enable-gpl`, `--enable-version3` or `--enable-nonfree`)
- Only external library: dav1d 1.5.5 (BSD-2-Clause, statically linked)
- Decoders and demuxers are limited to what av uses (see `scripts/build.sh`)
- Output: `avcodec-63.dll` `avformat-63.dll` `avutil-61.dll` `swscale-10.dll` `swresample-7.dll`
- CRT is linked statically (/MT). The DLLs depend only on `KERNEL32.dll`, `bcrypt.dll` and each other

## Downloads and source code

Each [release](../../releases) contains:

- `av-ffmpeg-win64.zip` — DLLs, headers, import libraries, license texts, configure options and SHA-256 sums
- `ffmpeg-9.0.3.tar.xz`, `dav1d-1.5.5.tar.xz` — the unmodified source code the DLLs were built from

Releases are built by GitHub Actions (`.github/workflows/build.yml`) from the scripts in this repository.

## Building locally (PowerShell)

Requirements: Visual Studio 2022 (C++ workload), MSYS2 at `C:\msys64` (`make diffutils pkgconf tar xz curl`), Python with `meson` and `ninja`.

```powershell
./scripts/get-nasm.ps1
$env:PYTHON = (Get-Command python).Source
cmd /c scripts\msvc-bash.bat scripts/all.sh
```

Output goes to `out/package/`.

## License

The scripts in this repository are under the MIT License (`LICENSE`).
The built binaries are under LGPL 2.1 or later (FFmpeg) and BSD-2-Clause (dav1d); see `licenses/` in the release zip.

---

## 日本語

画像・動画ビューア **av** に同梱する FFmpeg DLL のビルドスクリプトです。

**FFmpeg 公式とは無関係の非公式ビルドです。**

- FFmpeg 9.0.3、ライセンスは LGPL 2.1 以降。外部ライブラリは dav1d 1.5.5 だけ（静的リンク）
- 復号器・分離器は av が使うものだけに絞っています（`scripts/build.sh`）
- 各リリースに、DLL 一式（`av-ffmpeg-win64.zip`）と、ビルドに使った無改変のソース（`ffmpeg-9.0.3.tar.xz`、`dav1d-1.5.5.tar.xz`）を置いています
- リリースは GitHub Actions がこのリポジトリのスクリプトからビルドします
