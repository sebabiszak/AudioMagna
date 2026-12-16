@echo off
title Build Automat FFmpeg Minimal + OGG (Windows)

if not exist "C:\msys64\usr\bin\bash.exe" (
    echo [EROARE] Nu am gasit MSYS2 in C:\msys64!
    pause
    exit /b 1
)

set MSYSTEM=MINGW64
set CHERE_INVOKING=1

C:\msys64\usr\bin\bash.exe -lc "
set -e

echo '=== 1. Instalare dependinte (inclusiv LAME, Opus, Vorbis) ==='
pacman -S --needed --noconfirm mingw-w64-x86_64-toolchain mingw-w64-x86_64-lame mingw-w64-x86_64-opus mingw-w64-x86_64-libvorbis mingw-w64-x86_64-pkgconf yasm nasm git make

echo '=== 2. Clonare cod sursa FFmpeg ==='
rm -rf ffmpeg_src_tmp
git clone --depth 1 https://github.com ffmpeg_src_tmp
cd ffmpeg_src_tmp

echo '=== 3. Configurare minimala statica (MP3, WAV, FLAC, OGG, AAC + Thumbnail) ==='
./configure \
  --pkg-config-flags='--static' \
  --extra-cflags='-O2 -static' \
  --extra-ldflags='-static' \
  --disable-everything \
  --disable-doc \
  --disable-debug \
  --disable-network \
  --disable-autodetect \
  --enable-small \
  --enable-static \
  --disable-shared \
  --enable-libmp3lame \
  --enable-libopus \
  --enable-libvorbis \
  --enable-protocol=file,pipe \
  --enable-demuxer=mp3,wav,flac,ogg,aac,mov,matroska,webm,image2,webp_pipe,jpeg_pipe,png_pipe \
  --enable-muxer=mp3,wav,flac,ogg,adts,mp4,webm,image2,mjpeg,null \
  --enable-decoder=mp3,pcm_s16le,pcm_s24le,pcm_f32le,flac,vorbis,opus,aac,webp,mjpeg,png \
  --enable-encoder=libmp3lame,pcm_s16le,flac,libvorbis,libopus,aac,mjpeg \
  --enable-parser=mpegaudio,aac,flac,vorbis,opus,webp,vp8,mjpeg \
  --enable-filter=aresample,volume,aformat,anull,crop,scale,format,null \
  --enable-bsf=aac_adtstoasc,mp3_header_decompress

echo '=== 4. Compilare si strip ==='
make -j\$(nproc)
strip --strip-all ffmpeg.exe

echo '=== 5. Salvare executabil, backup si curatenie ==='
cp ffmpeg.exe ../ffmpeg.exe
cp ffmpeg.exe ../ffmpeg_backup.exe
cd ..
rm -rf ffmpeg_src_tmp

echo '=== VERIFICARE FINALA ==='
ls -lh ffmpeg.exe ffmpeg_backup.exe
objdump -p ffmpeg.exe | grep 'DLL Name:'
"

echo.
echo [SUCCES] ffmpeg.exe si ffmpeg_backup.exe sunt gata!
pause
