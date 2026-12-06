#!/usr/bin/env bash
# Convert every audio file in a folder to BOTH:
#   - WAV 24-bit / 48 kHz  (Logic Pro working files)
#   - MP3 320 kbps CBR     (delivery / playing out)
# Usage: ./scripts/export.sh [input_folder] [output_folder]
set -e
IN="${1:-$(dirname "$0")/../incoming}"
OUT="${2:-$(dirname "$0")/../output/exports}"
mkdir -p "$OUT"
shopt -s nullglob nocaseglob
for f in "$IN"/*.{wav,mp3,aif,aiff,flac,m4a,ogg}; do
  name="$(basename "${f%.*}")"
  echo "-> $name"
  ffmpeg -y -loglevel error -i "$f" -c:a pcm_s24le -ar 48000 "$OUT/$name.wav"
  ffmpeg -y -loglevel error -i "$f" -codec:a libmp3lame -b:a 320k -ar 44100 "$OUT/$name.mp3"
done
echo "Done -> $OUT"
