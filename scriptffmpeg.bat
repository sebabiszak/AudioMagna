@echo off
setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

set "MSYS_ROOT="
for %%R in ("C:\msys64" "D:\msys64" "%LOCALAPPDATA%\msys64") do (
    if exist "%%~R\usr\bin\bash.exe" (
        set "MSYS_ROOT=%%~R"
        goto :found_msys
    )
)

echo [ERROR] Nu am gasit MSYS2 (bash.exe). Instaleaza MSYS2 sau pune-l in C:\msys64.
exit /b 1

:found_msys
set "DIR_POSIX=%SCRIPT_DIR:\=/%"
set "DIR_POSIX=/%DIR_POSIX::=%"

set "TMP_SH=%TEMP%\ffmpeg_build_%RANDOM%_%RANDOM%.sh"
set "TMP_SH_POSIX=%TMP_SH:\=/%"
set "TMP_SH_POSIX=/%TMP_SH_POSIX::=%"

> "%TMP_SH%" (
  echo #!/usr/bin/env bash
  echo set -euo pipefail
  echo TARGET_DIR="%DIR_POSIX%"
  echo WORK_DIR="/tmp/ffmpeg_build_$$"
  echo cleanup^(^) { rm -rf "$WORK_DIR"; }
  echo trap cleanup EXIT
  echo mkdir -p "$TARGET_DIR" "$WORK_DIR"
  echo cd "$WORK_DIR"
  echo git clone --depth 1 https://github.com/FFmpeg/FFmpeg.git ffmpeg_src_tmp
  echo cd ffmpeg_src_tmp
  echo ./configure \
  echo   --pkg-config-flags="--static" \
  echo   --extra-cflags="-O2 -static" \
  echo   --extra-ldflags="-static" \
  echo   --disable-everything \
  echo   --disable-doc \
  echo   --disable-debug \
  echo   --disable-network \
  echo   --disable-autodetect \
  echo   --enable-gpl \
  echo   --enable-small \
  echo   --enable-static \
  echo   --disable-shared \
  echo   --enable-zlib \
  echo   --enable-libmp3lame \
  echo   --enable-libopus \
  echo   --enable-libvorbis \
  echo   --enable-libwebp \
  echo   --enable-protocol=file,pipe \
  echo   --enable-demuxer=mp3,wav,flac,ogg,aac,mov,matroska,webm,image2,image2pipe,webp_pipe,jpeg_pipe,png_pipe,mjpeg \
  echo   --enable-muxer=mp3,wav,flac,ogg,adts,mp4,webm,image2,image2pipe,mjpeg,webp,null \
  echo   --enable-decoder=mp3,mp3float,mp2,mp2float,mp1,mp1float,aac,aac_fixed,aac_latm,ac3,ac3_fixed,eac3,dts,dca,truehd,mlp,flac,alac,ape,wavpack,tak,tta,shorten,vorbis,opus,speex,cook,wmav1,wmav2,wmapro,wmavoice,wmalossless,amrnb,amrwb,gsm,gsm_ms,g722,g726,g729,adpcm_ima_wav,adpcm_ms,adpcm_yamaha,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_s32be,pcm_f32le,pcm_f32be,pcm_f64le,pcm_f64be,pcm_u8,pcm_s8,pcm_alaw,pcm_mulaw,webp,libwebp,mjpeg,png \
  echo   --enable-encoder=libmp3lame,mp2,mp2fixed,aac,ac3,ac3_fixed,eac3,dca,flac,alac,wavpack,tta,libvorbis,libopus,wmav1,wmav2,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_f32le,pcm_u8,pcm_alaw,pcm_mulaw,mjpeg,png,libwebp \
  echo   --enable-parser=mpegaudio,aac,ac3,dca,flac,vorbis,opus,webp,mjpeg,png \
  echo   --enable-filter=aresample,volume,aformat,anull,crop,scale,format,null
  echo make -j"$^(nproc^)"
  echo strip --strip-all ffmpeg.exe
  echo cp -f ffmpeg.exe "$TARGET_DIR/ffmpeg.exe"
  echo cp -f ffmpeg.exe "$TARGET_DIR/ffmpeg_backup.exe"
  echo cd "$TARGET_DIR"
  echo ls -lh ffmpeg.exe ffmpeg_backup.exe
  echo ./ffmpeg.exe -bsfs
)

set "MSYSTEM=MINGW64"
set "CHERE_INVOKING=1"

"%MSYS_ROOT%\usr\bin\bash.exe" -lc "bash '%TMP_SH_POSIX%'"
set "RC=%ERRORLEVEL%"

if exist "%TMP_SH%" del /q "%TMP_SH%" >nul 2>&1

if not "%RC%"=="0" (
    echo [ERROR] Compilarea FFmpeg a esuat ^(cod %RC%^).
    exit /b %RC%
)

echo [OK] Gata: "%SCRIPT_DIR%\ffmpeg.exe" si "%SCRIPT_DIR%\ffmpeg_backup.exe"
endlocal