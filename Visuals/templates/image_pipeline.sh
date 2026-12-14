#!/usr/bin/env bash
# image_pipeline.sh — إزالة خلفية + تكبير + خلفية موحّدة لكل صور مجلد
# الاستخدام: bash image_pipeline.sh "frames/*.png" [1080x1920] [#101820]
# المتطلبات: rembg (pip install "rembg[cli]") + ImageMagick (magick)
set -euo pipefail

GLOB="${1:?usage: image_pipeline.sh \"frames/*.png\" [1080x1920] [#101820]}"
SIZE="${2:-1080x1920}"
BG="${3:-#101820}"
OUTDIR="visuals_out"
mkdir -p "$OUTDIR"

command -v magick >/dev/null 2>&1 || { echo "محتاج ImageMagick: sudo apt install imagemagick"; exit 1; }

for f in $GLOB; do
  base="$(basename "${f%.*}")"
  # 1) إزالة الخلفية لو rembg متاح
  if command -v rembg >/dev/null 2>&1; then
    rembg i "$f" "$OUTDIR/${base}_nobg.png"
    SRC="$OUTDIR/${base}_nobg.png"
  else
    SRC="$f"
  fi
  # 2) خلفية موحّدة + مقاس الفيديو
  magick "$SRC" -background "$BG" -alpha remove -alpha off \
    -resize "${SIZE}^" -gravity center -extent "$SIZE" \
    -quality 92 "$OUTDIR/${base}_final.png"
  echo "تم: $OUTDIR/${base}_final.png"
done
