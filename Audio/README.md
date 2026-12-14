# Audio — التعليق الصوتي، تحسين الصوت، والتفريغ

## الأدوات

| الأداة | الترخيص | ملاحظة |
|--------|---------|--------|
| [Piper](https://github.com/OHF-Voice/piper1-gpl) | GPL-3.0 | سريع على CPU، فيه أصوات عربية `ar_JO` |
| [Kokoro](https://github.com/hexgrad/kokoro) | Apache-2.0 | جودة عالية بحجم صغير |
| [Coqui TTS](https://github.com/coqui-ai/TTS) | MPL-2.0 | موديلات كتير + استنساخ صوت |
| [MeloTTS](https://github.com/myshell-ai/MeloTTS) | MIT | متعدد اللغات، سريع |
| [F5-TTS](https://github.com/SWivid/F5-TTS) | MIT | استنساخ صوت من عيّنة قصيرة |
| [ChatTTS](https://github.com/2noise/ChatTTS) | AGPL-3.0 | إيقاع كلام طبيعي |
| [Bark](https://github.com/suno-ai/bark) | MIT | مؤثرات وضحك وتنفّس (إبداعي) |
| [edge-tts](https://github.com/rany2/edge-tts) | LGPL-3.0 | مجاني لكن عبر سيرفر مايكروسوفت (مش محلي) |
| [DeepFilterNet](https://github.com/Rikorose/DeepFilterNet) | MIT/Apache-2.0 | إزالة ضوضاء وصدى |
| [noisereduce](https://github.com/timsainb/noisereduce) | MIT | تنظيف ضوضاء من بايثون |
| [Demucs](https://github.com/adefossez/demucs) | MIT | فصل الغناء عن الموسيقى |
| [Audacity](https://github.com/audacity/audacity) | GPL-3.0 | تحرير يدوي |
| [Silero VAD](https://github.com/snakers4/silero-vad) | MIT | كشف الكلام |
| [Whisper](https://github.com/openai/whisper) | MIT | تفريغ وترجمة |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT | نفس Whisper أسرع وأخف |
| [whisper.cpp](https://github.com/ggml-org/whisper.cpp) | MIT | بدون بايثون |
| [WhisperX](https://github.com/m-bain/whisperX) | BSD-2-Clause | توقيت على مستوى الكلمة |
| [Subtitle Edit](https://github.com/SubtitleEdit/subtitleedit) | MIT | تصحيح ومزامنة SRT |

## تعليق صوتي (TTS)

```bash
pip install piper-tts
# نزّل صوت عربي من مستودع الأصوات الرسمي (rhasspy/piper-voices) ومرّر مساره
echo "أهلاً بيكم في القناة" | piper --model ar_JO-kareem-medium.onnx --output_file voice.wav
```

```bash
# Kokoro
pip install kokoro soundfile
python -c "from kokoro import KPipeline; p=KPipeline(lang_code='a'); [print(a) for a in p('hello world', voice='af_heart')]"
```

## تحسين الصوت

```bash
# إزالة ضوضاء (DeepFilterNet)
pip install deepfilternet
deepFilter voice_raw.wav -o voice_clean/

# فصل الموسيقى عن الغناء (Demucs)
pip install demucs
demucs -n htdemucs music.mp3
```

```python
# noisereduce
import soundfile as sf, noisereduce as nr
data, rate = sf.read("voice_raw.wav")
clean = nr.reduce_noise(y=data, sr=rate)
sf.write("voice_clean.wav", clean, rate)
```

## التفريغ والكابشن

```bash
# Whisper
pip install -U openai-whisper
whisper voice.wav --model small --language ar --output_format srt --output_dir out/
```

```python
# faster-whisper (أسرع على نفس الجهاز)
from faster_whisper import WhisperModel
model = WhisperModel("small", device="cpu", compute_type="int8")
segments, info = model.transcribe("voice.wav", language="ar", vad_filter=True)
with open("out/captions.srt", "w", encoding="utf-8") as f:
    for i, s in enumerate(segments, 1):
        f.write(f"{i}\n{s.start:.2f} --> {s.end:.2f}\n{s.text.strip()}\n\n")
```

## نصائح للعربية

- اكتب السكريبت بعلامات ترقيم واضحة: النقطة والفاصلة بتخلي الـ TTS يوقف صح.
- الأرقام اكتبها بالحروف ("مية وعشرين") عشان النطق يبقى مظبوط.
- الكلمات الأجنبية اكتبها بالعربي الصوتي لو النطق طلع غلط.
- دايمًا اخرج WAV بجودة 44.1kHz/16-bit، واضغط لـ MP3/AAC في آخر خطوة بس.
