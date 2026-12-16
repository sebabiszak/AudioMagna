#!/usr/bin/env bash
set -e

echo "=== 1. Instalare dependinte (inclusiv LAME, Opus, Vorbis) ==="
if command -v apt-get &> /dev/null; then
    sudo apt-get update
    sudo apt-get install -y build-essential pkg-config libmp3lame-dev libopus-dev libvorbis-dev yasm nasm git
elif command -v dnf &> /dev/null; then
    sudo dnf install -y gcc gcc-c++ make pkgconfig lame-devel opus-devel libvorbis-devel yasm nasm git
elif command -v pacman &> /dev/null; then
    sudo pacman -S --needed --noconfirm base-devel pkgconf lame opus libvorbis yasm nasm git
else
    echo "[EROARE] Instaleaza manual: gcc, make, pkg-config, libmp3lame-dev, libopus-dev, libvorbis-dev, yasm, nasm, git"
    exit 1
fi

echo "=== 2. Clonare cod sursa FFmpeg ==="
rm -rf ffmpeg_src_tmp
git clone --depth 1 https://github.com ffmpeg_src_tmp
cd ffmpeg_src_tmp

echo "=== 3. Configurare minimala (MP3, WAV, FLAC, OGG, AAC + Thumbnail) ==="
./configure \
  --extra-cflags="-O2" \
  --disable-everything \
  --disable-doc \
  --disable-debug \
  --disable-network \
  --disable-autodetect \
  --enable-small \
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

echo "=== 4. Compilare si strip ==="
make -j"$(nproc)"
strip --strip-all ffmpeg

echo "=== 5. Salvare binar, backup si curatenie ==="
cp ffmpeg ../ffmpeg
cp ffmpeg ../ffmpeg_backup
cd ..
rm -rf ffmpeg_src_tmp

echo "=== VERIFICARE FINALA ==="
ls -lh ffmpeg ffmpeg_backup
