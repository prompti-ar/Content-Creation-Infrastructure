#!/usr/bin/env bash
# ffmpeg_package.sh — تجهيز نسخة تسليم + نسخة عمودية، مع حرق ترجمة اختيارية
# الاستخدام: bash ffmpeg_package.sh final.mp4 [captions.srt]
set -euo pipefail

IN="${1:?usage: ffmpeg_package.sh final.mp4 [captions.srt]}"
SRT="${2:-}"
OUTDIR="deliver"
mkdir -p "$OUTDIR"

# 1) حرق الترجمة لو موجودة
if [ -n "$SRT" ] && [ -f "$SRT" ]; then
  ffmpeg -y -i "$IN" -vf "subtitles=${SRT}:force_style='FontName=Cairo,FontSize=22,Outline=2'" \
    -c:v libx264 -crf 20 -c:a copy "$OUTDIR/_burned.mp4"
  SRC="$OUTDIR/_burned.mp4"
else
  SRC="$IN"
fi

# 2) نسخة أفقية للتسليم
ffmpeg -y -i "$SRC" -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart "$OUTDIR/final_16x9.mp4"

# 3) نسخة عمودية 1080x1920
ffmpeg -y -i "$SRC" \
  -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,format=yuv420p" \
  -c:v libx264 -preset slow -crf 20 -c:a aac -b:a 160k -movflags +faststart "$OUTDIR/final_9x16.mp4"

rm -f "$OUTDIR/_burned.mp4"
echo "جاهز في $OUTDIR/"
ls -lh "$OUTDIR"
