# NASM 3.02 (win64) を取得し、固定した SHA-256 で検証して out/tools/nasm-3.02 に展開する。
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dl = Join-Path $root 'out/tools/dl'
$zip = Join-Path $dl 'nasm-3.02-win64.zip'
$url = 'https://www.nasm.us/pub/nasm/releasebuilds/3.02/win64/nasm-3.02-win64.zip'
$sha256 = '161D0BFAFF53C2F9E9F3E69FD0672323EBABAFD1268976A5CEC11BE92A19AEE7'

New-Item -ItemType Directory -Force $dl | Out-Null
if (-not (Test-Path $zip)) { Invoke-WebRequest -Uri $url -OutFile $zip }
$actual = (Get-FileHash -Algorithm SHA256 $zip).Hash
if ($actual -ne $sha256) { throw "sha256 mismatch: $zip ($actual)" }
Expand-Archive -Force $zip (Join-Path $root 'out/tools')
$exe = Join-Path $root 'out/tools/nasm-3.02/nasm.exe'
if (-not (Test-Path $exe)) { throw "nasm.exe not found after extraction: $exe" }
& $exe -v
