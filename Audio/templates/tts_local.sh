#!/usr/bin/env bash
# tts_local.sh — نص -> WAV بتعليق صوتي محلي + تسوية مستوى
# الاستخدام: bash tts_local.sh script.txt out.wav [voice.onnx]
set -euo pipefail

TXT="${1:?usage: tts_local.sh script.txt out.wav [voice.onnx]}"
OUT="${2:?usage: tts_local.sh script.txt out.wav [voice.onnx]}"
VOICE="${3:-ar_JO-kareem-medium.onnx}"

command -v piper >/dev/null 2>&1 || { echo "محتاج piper: pip install piper-tts"; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || { echo "محتاج ffmpeg"; exit 1; }

# نطق أنضف: نقطة في آخر كل سطر
awk 'NF { print $0 "." }' "$TXT" > /tmp/tts_input.txt

piper --model "$VOICE" --output_file /tmp/tts_raw.wav < /tmp/tts_input.txt

# تسوية المستوى (معيار البودكاست: -16 LUFS)
ffmpeg -y -i /tmp/tts_raw.wav -af "loudnorm=I=-16:TP=-1.5:LRA=11" -ar 44100 "$OUT"

echo "تم: $OUT"
ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT" | awk '{printf "المدة: %.1f ثانية\n", $1}'
