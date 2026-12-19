#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-$SCRIPT_DIR}"
WORK_DIR="/tmp/ffmpeg_build_$$"

cleanup() {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT

for cmd in git make pkg-config; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "[ERROR] Lipseste comanda necesara: $cmd" >&2
    exit 1
  fi
done

mkdir -p "$TARGET_DIR" "$WORK_DIR"
cd "$WORK_DIR"

git clone --depth 1 https://github.com/FFmpeg/FFmpeg.git ffmpeg_src_tmp
cd ffmpeg_src_tmp

./configure \
  --pkg-config-flags="--static" \
  --extra-cflags="-O2" \
  --disable-everything \
  --disable-doc \
  --disable-debug \
  --disable-network \
  --disable-autodetect \
  --enable-gpl \
  --enable-small \
  --enable-static \
  --disable-shared \
  --enable-zlib \
  --enable-libmp3lame \
  --enable-libopus \
  --enable-libvorbis \
  --enable-libwebp \
  --enable-protocol=file,pipe \
  --enable-demuxer=mp3,wav,flac,ogg,aac,mov,matroska,webm,image2,image2pipe,webp_pipe,jpeg_pipe,png_pipe,mjpeg \
  --enable-muxer=mp3,wav,flac,ogg,adts,mp4,webm,image2,image2pipe,mjpeg,webp,null \
  --enable-decoder=mp3,mp3float,mp2,mp2float,mp1,mp1float,aac,aac_fixed,aac_latm,ac3,ac3_fixed,eac3,dts,dca,truehd,mlp,flac,alac,ape,wavpack,tak,tta,shorten,vorbis,opus,speex,cook,wmav1,wmav2,wmapro,wmavoice,wmalossless,amrnb,amrwb,gsm,gsm_ms,g722,g726,g729,adpcm_ima_wav,adpcm_ms,adpcm_yamaha,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_s32be,pcm_f32le,pcm_f32be,pcm_f64le,pcm_f64be,pcm_u8,pcm_s8,pcm_alaw,pcm_mulaw,webp,libwebp,mjpeg,png \
  --enable-encoder=libmp3lame,mp2,mp2fixed,aac,ac3,ac3_fixed,eac3,dca,flac,alac,wavpack,tta,libvorbis,libopus,wmav1,wmav2,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_f32le,pcm_u8,pcm_alaw,pcm_mulaw,mjpeg,png,libwebp \
  --enable-parser=mpegaudio,aac,ac3,dca,flac,vorbis,opus,webp,mjpeg,png \
  --enable-filter=aresample,volume,aformat,anull,crop,scale,format,null

make -j"$(nproc)"

if command -v strip >/dev/null 2>&1; then
  strip --strip-all ffmpeg
fi

cp -f ffmpeg "$TARGET_DIR/ffmpeg"
cp -f ffmpeg "$TARGET_DIR/ffmpeg_backup"
chmod +x "$TARGET_DIR/ffmpeg" "$TARGET_DIR/ffmpeg_backup"

cd "$TARGET_DIR"
ls -lh ffmpeg ffmpeg_backup
./ffmpeg -bsfs