# Video_Automation — المونتاج البرمجي والترجمة وإنتاج الفيديو

## الأدوات

| الأداة | الترخيص | الاستخدام |
|--------|---------|-----------|
| [FFmpeg](https://github.com/FFmpeg/FFmpeg) | LGPL-2.1+ (بعض المكوّنات GPL) | كل عمليات الفيديو والصوت |
| [MoviePy](https://github.com/Zulko/moviepy) | MIT | مونتاج ببايثون |
| [auto-editor](https://github.com/WyattBlue/auto-editor) | Unlicense | حذف الصمت أوتوماتيك |
| [Blender](https://github.com/blender/blender) | GPL-2.0-or-later | 3D وموشن جرافيك + Python API |
| [Manim](https://github.com/ManimCommunity/manim) | MIT | رسومات شرح بالكود |
| [Shotcut](https://github.com/mltframework/shotcut) | GPL-3.0 | مونتاج بواجهة |
| [Kdenlive](https://github.com/KDE/kdenlive) | GPL-3.0 | مونتاج بواجهة |
| [OpenTimelineIO](https://github.com/AcademySoftwareFoundation/OpenTimelineIO) | Apache-2.0 | تبادل تايم لاين بين الأدوات |
| [OBS Studio](https://github.com/obsproject/obs-studio) | GPL-2.0 | تسجيل الشاشة |
| [Argos Translate](https://github.com/argosopentech/argos-translate) | MIT | ترجمة أوفلاين |
| [LibreTranslate](https://github.com/LibreTranslate/LibreTranslate) | AGPL-3.0 | سيرفر ترجمة API |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Unlicense | تنزيل من منصات (لمحتوى تملك حق استخدامه) |

## وصفات FFmpeg اللي بتغطي 90% من الشغل

```bash
# 1) استخراج الصوت mono 16k (أفضل مدخل لـ Whisper)
ffmpeg -i input.mp4 -vn -ac 1 -ar 16000 audio.wav

# 2) دمج صوت مع صورة ثابتة = فيديو
ffmpeg -loop 1 -i cover.png -i voice.wav -c:v libx264 -tune stillimage -c:a aac -shortest out.mp4

# 3) تسوية مستوى الصوت (بودكاست/تعليق)
ffmpeg -i voice.wav -af "loudnorm=I=-16:TP=-1.5:LRA=11" voice_norm.wav

# 4) دمج عدة مقاطع بنفس الإعدادات (من غير إعادة ترميز)
printf "file '%s'\n" scene_*.mp4 > list.txt
ffmpeg -f concat -safe 0 -i list.txt -c copy joined.mp4

# 5) حرق الترجمة العربية على الفيديو
ffmpeg -i joined.mp4 -vf "subtitles=captions.srt:force_style='FontName=Cairo,FontSize=22,Outline=2'" \
  -c:v libx264 -crf 20 -c:a copy final.mp4

# 6) نسخة عمودية 1080x1920 للريلز
ffmpeg -i final.mp4 -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2" \
  -c:v libx264 -crf 20 -c:a copy final_vertical.mp4

# 7) تصدير للتسليم
ffmpeg -i final.mp4 -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart deliver.mp4
```

## المونتاج ببايثون (MoviePy 2.x)

```bash
pip install "moviepy>=2" arabic-reshaper python-bidi
python3 templates/moviepy_edit.py
```

السكربت بيقرأ `voice.wav` + صور المشاهد + `captions.srt` ويطلع فيديو نهائي.

## حذف الصمت

```bash
pip install auto-editor
auto-editor input.mp4 --edit audio:threshold=4% -o tight.mp4
```

## الترجمة

```bash
# نص
pip install argostranslate
argos-translate --from-lang en --to-lang ar "This is the script"

# ملف SRT: ترجم النص سطر سطر واحتفظ بالتوقيتات (Argos بيترجم النص بس)
```

```bash
# سيرفر ترجمة
docker run -d -p 5000:5000 libretranslate/libretranslate
curl -X POST http://localhost:5000/translate \
  -H "Content-Type: application/json" \
  -d '{"q":"Hello world","source":"en","target":"ar","format":"text"}'
```

## نصائح إنتاج

- خرج نسخة master بجودة عالية (CRF 18) واحتفظ بيها؛ اعمل منها نسخ المنصات.
- `-movflags +faststart` بيخلي الفيديو يبدأ يشتغل قبل ما يكتمل تحميله.
- للترجمة المحروقة استخدم خط عربي مثبت على الجهاز (Cairo, Amiri, Noto Naskh Arabic).
- قبل أي تسليم: شغّل `ffprobe` وتأكد من المقاس، معدل الإطارات، ومدة الصوت.

## القوالب

- `templates/moviepy_edit.py` — تركيب صوت + صور + كابشن.
- `templates/ffmpeg_package.sh` — ضغط + حرق ترجمة + تسوية صوت للتسليم.
