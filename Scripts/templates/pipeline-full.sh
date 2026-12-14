#!/usr/bin/env bash
# pipeline-full.sh — من نص واحد لملف فيديو كامل
# الاستخدام:  bash pipeline-full.sh script.txt [voice.onnx]
# المتطلبات: ffmpeg + piper (pip install piper-tts)  |  اختياري: whisper, deepFilter
set -euo pipefail

SCRIPT="${1:?usage: pipeline-full.sh script.txt [voice.onnx]}"
VOICE="${2:-ar_JO-kareem-medium.onnx}"
WORK="build"
mkdir -p "$WORK/audio" "$WORK/subs" "$WORK/frames" "$WORK/out"

# 1) استخراج نص التعليق من السكريبت (بيشيل سطور وسوم المشاهد)
grep -vE '^\[SCENE' "$SCRIPT" | sed '/^[[:space:]]*$/d' > "$WORK/narration.txt"
echo "[1/6] نص التعليق: $(wc -w < "$WORK/narration.txt") كلمة"

# 2) التعليق الصوتي (Piper)
if ! command -v piper >/dev/null 2>&1; then
  echo "محتاج piper: pip install piper-tts"; exit 1
fi
piper --model "$VOICE" --output_file "$WORK/audio/voice.wav" < "$WORK/narration.txt"
AUD="$WORK/audio/voice.wav"
echo "[2/6] تم التعليق الصوتي"

# 3) تحسين الصوت لو DeepFilterNet موجود
if command -v deepFilter >/dev/null 2>&1; then
  deepFilter "$AUD" -o "$WORK/audio/clean" && AUD="$WORK/audio/clean/voice.wav"
  echo "[3/6] تم تنظيف الصوت"
else
  echo "[3/6] تخطي التنظيف (DeepFilterNet غير مثبت)"
fi

# 4) التفريغ لملف SRT
if command -v whisper >/dev/null 2>&1; then
  whisper "$AUD" --model small --language ar --output_format srt --output_dir "$WORK/subs"
  echo "[4/6] تم التفريغ"
else
  echo "[4/6] تخطي التفريغ (whisper غير مثبت: pip install -U openai-whisper)"
fi

# 5) بناء الفيديو: صور المشاهد (frames/) أو خلفية لونية لو مفيش صور
if compgen -G "$WORK/frames/*.png" > /dev/null; then
  ffmpeg -y -framerate 1/8 -pattern_type glob -i "$WORK/frames/*.png" \
    -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,format=yuv420p" \
    -r 30 -c:v libx264 -crf 20 "$WORK/out/slides.mp4"
else
  DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$AUD")
  ffmpeg -y -f lavfi -i "color=c=0x101820:s=1080x1920:d=${DUR}" \
    -vf format=yuv420p -r 30 -c:v libx264 -crf 20 "$WORK/out/slides.mp4"
fi
ffmpeg -y -i "$WORK/out/slides.mp4" -i "$AUD" -map 0:v -map 1:a \
  -c:v libx264 -crf 20 -c:a aac -b:a 192k -shortest "$WORK/out/with_audio.mp4"
echo "[5/6] تم تركيب الصوت على الصور"

# 6) حرق الترجمة لو موجودة
SRT="$(ls "$WORK/subs"/*.srt 2>/dev/null | head -1 || true)"
if [ -n "${SRT:-}" ]; then
  ffmpeg -y -i "$WORK/out/with_audio.mp4" \
    -vf "subtitles=${SRT}:force_style='FontName=Cairo,FontSize=22,Outline=2'" \
    -c:v libx264 -crf 20 -c:a copy "$WORK/out/final.mp4"
else
  cp "$WORK/out/with_audio.mp4" "$WORK/out/final.mp4"
fi
echo "[6/6] جاهز: $WORK/out/final.mp4"
