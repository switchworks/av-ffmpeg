@echo off
rem MSVC x64 環境 + MSYS2 ツールで bash スクリプトを実行する入口。
rem 使い方: msvc-bash.bat <script.sh> [args...]
rem PATH の順序: MSVC (vcvars が前置) -> MSYS2 usr\bin -> nasm -> System32
rem   MSVC の link.exe を MSYS2 の link.exe より前に、MSYS2 の find/sort を System32 より前に置くため。
setlocal
if "%MSYS2_ROOT%"=="" set MSYS2_ROOT=C:\msys64
if "%NASM_DIR%"=="" set NASM_DIR=%~dp0..\out\tools\nasm-3.02
if not exist "%MSYS2_ROOT%\usr\bin\bash.exe" (echo ERROR: %MSYS2_ROOT%\usr\bin\bash.exe not found & exit /b 1)
if not exist "%NASM_DIR%\nasm.exe" (echo ERROR: %NASM_DIR%\nasm.exe not found & exit /b 1)

for /f "usebackq delims=" %%i in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath`) do set VSDIR=%%i
if "%VSDIR%"=="" (echo ERROR: Visual Studio not found & exit /b 1)

set PATH=%MSYS2_ROOT%\usr\bin;%NASM_DIR%;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\WindowsPowerShell\v1.0;%ProgramFiles(x86)%\Microsoft Visual Studio\Installer
call "%VSDIR%\VC\Auxiliary\Build\vcvars64.bat" >nul || (echo ERROR: vcvars64 failed & exit /b 1)

set MSYSTEM=MSYS
set CHERE_INVOKING=1
"%MSYS2_ROOT%\usr\bin\bash.exe" %*
exit /b %ERRORLEVEL%
