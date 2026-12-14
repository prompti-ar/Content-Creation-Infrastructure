#!/usr/bin/env python3
"""
moviepy_edit.py — تركيب صوت + صور المشاهد + كابشن عربي (MoviePy 2.x)

الاستخدام:
    pip install "moviepy>=2" arabic-reshaper python-bidi
    python3 moviepy_edit.py

المدخلات (بتتولد من القوالب التانية):
    build/audio/voice.wav     التعليق الصوتي
    build/frames/*.png        صور المشاهد بالترتيب (اختياري)
    build/subs/captions.srt   الترجمة (اختياري)

المخرج:
    build/out/final_moviepy.mp4  (1080x1920)
"""

import os
import re
import sys

from moviepy import (
    AudioFileClip,
    ColorClip,
    CompositeVideoClip,
    ImageClip,
    TextClip,
    concatenate_videoclips,
)

try:
    import arabic_reshaper
    from bidi.algorithm import get_display

    def ar(text: str) -> str:
        """إعادة تشكيل الحروف العربية + اتجاه RTL قبل الرسم."""
        return get_display(arabic_reshaper.reshape(text))

except ImportError:  # لو المكتبتين مش مثبتين، النص اللاتيني بس هيتظبط
    def ar(text: str) -> str:
        return text

W, H = 1080, 1920
FPS = 30
AUDIO = "build/audio/voice.wav"
FRAMES_DIR = "build/frames"
SRT = "build/subs/captions.srt"
OUT = "build/out/final_moviepy.mp4"
FONT = os.environ.get("AR_FONT", "/usr/share/fonts/truetype/cairo/Cairo-Bold.ttf")
BG = (16, 24, 32)


def parse_srt(path: str):
    """يقرأ SRT ويرجّع [(start, end, text), ...] بالثواني."""
    if not os.path.exists(path):
        return []
    raw = open(path, encoding="utf-8").read().replace("\r\n", "\n")
    blocks, cues = raw.split("\n\n"), []
    for block in blocks:
        lines = [ln for ln in block.split("\n") if ln.strip()]
        if len(lines) < 2:
            continue
        m = re.search(
            r"(\d{2}):(\d{2}):(\d{2})[,.](\d{3})\s*-->\s*(\d{2}):(\d{2}):(\d{2})[,.](\d{3})",
            block,
        )
        if not m:
            continue
        g = [int(x) for x in m.groups()]
        start = g[0] * 3600 + g[1] * 60 + g[2] + g[3] / 1000
        end = g[4] * 3600 + g[5] * 60 + g[6] + g[7] / 1000
        text = " ".join(lines[2:]) if len(lines) > 2 else ""
        if text:
            cues.append((start, end, text))
    return cues


def main() -> int:
    if not os.path.exists(AUDIO):
        print(f"مش لاقي {AUDIO} — شغّل Audio/templates/tts_local.sh الأول", file=sys.stderr)
        return 1

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    audio = AudioFileClip(AUDIO)
    total = audio.duration

    frames = []
    if os.path.isdir(FRAMES_DIR):
        frames = sorted(
            os.path.join(FRAMES_DIR, f)
            for f in os.listdir(FRAMES_DIR)
            if f.lower().endswith((".png", ".jpg", ".jpeg", ".webp"))
        )

    # تقسيم المدة على عدد المشاهد
    n = max(len(frames), 1)
    per = total / n
    scene_clips = []
    for i in range(n):
        bg = ColorClip(size=(W, H), color=BG).with_duration(per)
        if frames:
            img = ImageClip(frames[i % len(frames)]).with_duration(per)
            img = img.resized(height=H) if img.h < img.w * H / W else img.resized(width=W)
            bg = CompositeVideoClip([bg, img.with_position("center")], size=(W, H)).with_duration(per)
        scene_clips.append(bg)

    video = concatenate_videoclips(scene_clips, method="compose").with_audio(audio)

    # الكابشن
    overlays = [video]
    for start, end, text in parse_srt(SRT):
        if start >= total:
            continue
        dur = min(end, total) - start
        if dur <= 0.2:
            continue
        try:
            cap = TextClip(
                font=FONT,
                text=ar(text),
                font_size=54,
                color="white",
                stroke_color="black",
                stroke_width=2,
                size=(W - 120, None),
                method="caption",
            )
        except Exception as exc:  # خط ناقص أو مشكلة في الرسم
            print(f"تحذير: تعذّر رسم كابشن ({exc})", file=sys.stderr)
            continue
        overlays.append(
            cap.with_start(start).with_duration(dur).with_position(("center", H - 260))
        )

    final = CompositeVideoClip(overlays, size=(W, H)).with_duration(total)
    final.write_videofile(OUT, fps=FPS, codec="libx264", audio_codec="aac", preset="medium")
    print(f"تم: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
