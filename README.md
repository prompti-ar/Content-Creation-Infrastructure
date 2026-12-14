# Content-Creation-Infrastructure

> البنية التحتية الدائمة لصناعة المحتوى: أدوات **مجانية بالكامل** و**مفتوحة المصدر** فقط (MIT / Apache-2.0 / GPL / MPL / BSD / Unlicense)، مع اللينك والترخيص لكل أداة، وقوالب تشغيل جاهزة تتستدعى في أي مشروع.

المستودع ده مش تطبيق، هو **ورشة**: كل مجلد فيه مجموعة أدوات مسؤولة عن مرحلة من مراحل إنتاج الفيديو/المحتوى، وكل أداة حقيقية موجودة على GitHub ومتحقق منها (اسم المستودع + الترخيص).

---

## شكل المستودع

```
Content-Creation-Infrastructure/
├── README.md                  ← الخريطة الكاملة + فهرس الأدوات
├── Scripts/                   ← الأفكار، البحث، كتابة السكريبت، وربط المراحل ببعضها
│   ├── README.md
│   └── templates/
│       └── pipeline-full.sh   ← خط إنتاج كامل من نص واحد لملف فيديو
├── Audio/                     ← التعليق الصوتي TTS، تحسين الصوت، التفريغ (Whisper)
│   ├── README.md
│   └── templates/
│       └── tts_local.sh
├── Visuals/                   ← توليد الصور، إزالة الخلفية، معالجة المرئيات
│   ├── README.md
│   └── templates/
│       └── image_pipeline.sh
└── Video_Automation/          ← المونتاج البرمجي، الترجمة، إنتاج الفيديو النهائي
    ├── README.md
    └── templates/
        ├── moviepy_edit.py
        └── ffmpeg_package.sh
```

---

## إزاي الأدوات بتشتغل مع بعض (خط الإنتاج)

المراحل الستة بالترتيب، وكل مرحلة ليها أدوات في مجلدها:

| # | المرحلة | المدخل | المخرج | الأدوات الأساسية |
|---|---------|--------|--------|------------------|
| 1 | **الفكرة والبحث** | موضوع / كلمة مفتاحية | نقاط ومصادر | Ollama + SearXNG + Perplexica |
| 2 | **السكريبت** | نقاط ومصادر | نص مقسّم لمشاهد + Hook | Ollama + Fabric + LangChain |
| 3 | **الصوت** | السكريبت | WAV نضيف + SRT | Piper / Kokoro / Coqui TTS + DeepFilterNet + Whisper |
| 4 | **المرئيات** | كلمات مفتاحية / مشاهد | صور وخلفيات | ComfyUI / SD WebUI + rembg + Real-ESRGAN |
| 5 | **المونتاج** | صوت + صور + SRT | فيديو خام | FFmpeg + MoviePy + auto-editor |
| 6 | **التسليم** | فيديو خام | نسخة نهائية + نسخ لغات | FFmpeg + Argos Translate + Subtitle Edit |

الفكرة المحورية: **كل مرحلة بتخرج ملف على الديسك** (`.txt` / `.wav` / `.srt` / `.png` / `.mp4`)، والمرحلة اللي بعدها بتقرأه. يعني مفيش مرحلة مربوطة بأداة معيّنة، وتقدر تبدّل أي أداة بأي أداة تانية في نفس المرحلة من غير ما تكسر الخط.

```
topic.txt ──(LLM)──> script.md ──(TTS)──> voice.wav ──(Whisper)──> captions.srt
                                        │
                              (Images) ─┴─> scene_01.png ...
                                        │
                              (FFmpeg/MoviePy) ──> final.mp4
```

---

## فهرس الأدوات الكامل

كل أداة هنا موجودة فعلاً على GitHub، والترخيص مأخوذ من ملف الترخيص بتاعها.

### 1) الأفكار والبحث وكتابة السكريبت — `Scripts/`

| الأداة | اللينك | الترخيص | وظيفتها |
|--------|--------|---------|---------|
| Ollama | https://github.com/ollama/ollama | MIT | تشغيل موديلات LLM محلياً بأمر واحد (`ollama run qwen3`) — العقل اللي بيكتب الأفكار والسكريبت |
| llama.cpp | https://github.com/ggml-org/llama.cpp | MIT | تشغيل LLM على CPU بأداء عالي، من غير كارت شاشة قوي |
| vLLM | https://github.com/vllm-project/vllm | Apache-2.0 | سيرفر استدلال سريع لو عندك GPU وعايز سرعة عالية |
| Open WebUI | https://github.com/open-webui/open-webui | MIT (مع شرط علامة تجارية في نسخ أحدث) | واجهة شبيهة بـ ChatGPT فوق Ollama، بمحادثات ومكتبة برومبتات |
| GPT4All | https://github.com/nomic-ai/gpt4all | MIT | تشغيل موديلات محلية بواجهة سطح مكتب بسيطة |
| text-generation-webui | https://github.com/oobabooga/text-generation-webui | AGPL-3.0 | واجهة ويب متقدمة لتشغيل موديلات LLM وتجربة إعداداتها |
| Fabric | https://github.com/danielmiessler/fabric | MIT | مكتبة أنماط (patterns) جاهزة لتلخيص، استخراج أفكار، وإعادة كتابة النصوص |
| LangChain | https://github.com/langchain-ai/langchain | MIT | ربط الموديل بأدوات وخطوات (سلسلة: بحث ← كتابة ← مراجعة) |
| LlamaIndex | https://github.com/run-llama/llama_index | MIT | بناء قاعدة معرفة من ملفاتك والبحث فيها (RAG) لتغذية السكريبت بمصادرك |
| Transformers | https://github.com/huggingface/transformers | Apache-2.0 | المكتبة الأم لأغلب الموديلات مفتوحة المصدر (نص، صوت، صورة) |
| SearXNG | https://github.com/searxng/searxng | AGPL-3.0 | محرك بحث ميتا محلي ومجاني للبحث بدون API مدفوع |
| Perplexica | https://github.com/ItzCrazyKns/Perplexica | MIT | بحث بالذكاء الاصطناعي فوق SearXNG مع مصادر وإجابات |

### 2) الصوت: TTS وتحسين الصوت والتفريغ — `Audio/`

| الأداة | اللينك | الترخيص | وظيفتها |
|--------|--------|---------|---------|
| Piper | https://github.com/OHF-Voice/piper1-gpl | GPL-3.0 | تعليق صوتي سريع وخفيف على CPU، يدعم العربية (أصوات `ar_JO`). النسخة القديمة `rhasspy/piper` (MIT) مؤرشفة |
| Kokoro | https://github.com/hexgrad/kokoro | Apache-2.0 | TTS صغير الحجم بجودة عالية جداً بالنسبة لحجمه (82M) |
| Coqui TTS | https://github.com/coqui-ai/TTS | MPL-2.0 | مجموعة كبيرة من موديلات TTS + استنساخ صوت (voice cloning) |
| MeloTTS | https://github.com/myshell-ai/MeloTTS | MIT | TTS متعدد اللغات سريع، مناسب للتعليق الطويل |
| F5-TTS | https://github.com/SWivid/F5-TTS | MIT | استنساخ صوت بجودة عالية من عيّنة قصيرة |
| ChatTTS | https://github.com/2noise/ChatTTS | AGPL-3.0 | TTS بمحادثة طبيعية وإيقاع كلام واقعي (الأفضل للإنجليزية/الصينية) |
| Bark | https://github.com/suno-ai/bark | MIT | TTS توليدي بمؤثرات صوتية وضحك وتنفّس (إبداعي، مش دقيق) |
| edge-tts | https://github.com/rany2/edge-tts | LGPL-3.0 (وMIT لملف واحد) | أصوات Microsoft Edge المجانية عبر الشبكة — **مجاني لكنه مش تشغيل محلي** (بيبعت النص لسيرفر مايكروسوفت) |
| DeepFilterNet | https://github.com/Rikorose/DeepFilterNet | MIT / Apache-2.0 (مزدوج) | إزالة ضوضاء وصدى من التسجيل الصوتي بجودة عالية |
| noisereduce | https://github.com/timsainb/noisereduce | MIT | تنظيف ضوضاء بسيط من داخل بايثون (سريع، بدون موديلات كبيرة) |
| Demucs | https://github.com/adefossez/demucs | MIT | فصل الغناء عن الموسيقى (stems) — مفيد للموسيقى الخلفية |
| Audacity | https://github.com/audacity/audacity | GPL-3.0 | تحرير صوت يدوي (قص، تسوية مستوى، إزالة نويز) |
| Silero VAD | https://github.com/snakers4/silero-vad | MIT | كشف أجزاء الكلام داخل الصوت (يمنع صمت طويل في التفريغ) |
| Whisper | https://github.com/openai/whisper | MIT | التفريغ والترجمة للكلام، يدعم العربية |
| faster-whisper | https://github.com/SYSTRAN/faster-whisper | MIT | نفس Whisper أسرع 4 مرات وأقل ذاكرة (CTranslate2) |
| whisper.cpp | https://github.com/ggml-org/whisper.cpp | MIT | Whisper بلغة C++ — يشتغل على أجهزة ضعيفة وبدون بايثون |
| WhisperX | https://github.com/m-bain/whisperX | BSD-2-Clause | تفريغ مع توقيت على مستوى الكلمة (مناسب للكابشن المتحرك) |
| Subtitle Edit | https://github.com/SubtitleEdit/subtitleedit | MIT | تحرير وتصحيح ملفات SRT/ASS ومزامنتها مع الصوت |

### 3) الصور والمرئيات — `Visuals/`

| الأداة | اللينك | الترخيص | وظيفتها |
|--------|--------|---------|---------|
| ComfyUI | https://github.com/comfyanonymous/ComfyUI | GPL-3.0 | بناء سلسلة توليد صور بالعقد (nodes) + API للتشغيل الآلي — الأنسب للأتمتة |
| Stable Diffusion WebUI | https://github.com/AUTOMATIC1111/stable-diffusion-webui | AGPL-3.0 | واجهة كاملة لتوليد الصور: txt2img، img2img، inpaint |
| InvokeAI | https://github.com/invoke-ai/InvokeAI | Apache-2.0 | واجهة توليد صور احترافية بتنظيم مشاريع وطبقات |
| Diffusers | https://github.com/huggingface/diffusers | Apache-2.0 | مكتبة بايثون لتشغيل موديلات الصور داخل سكربتك |
| ControlNet | https://github.com/lllyasviel/ControlNet | Apache-2.0 | التحكم في تكوين الصورة (وضعية، حواف، عمق) — يخلي الصور متسقة بين المشاهد |
| rembg | https://github.com/danielgatis/rembg | MIT | إزالة الخلفية بأمر واحد (`rembg i in.png out.png`) |
| backgroundremover | https://github.com/nadermx/backgroundremover | MIT | إزالة خلفية من الصور والفيديو من سطر الأوامر |
| Real-ESRGAN | https://github.com/xinntao/Real-ESRGAN | BSD-3-Clause | تكبير الصور وتحسينها (upscale) بدون فقدان تفاصيل |
| Upscayl | https://github.com/upscayl/upscayl | AGPL-3.0 | نفس فكرة التكبير بواجهة سهلة (Win/Mac/Linux) |
| IOPaint | https://github.com/Sanster/IOPaint | Apache-2.0 | مسح عناصر من الصورة وإعادة رسمها (inpainting). المستودع مؤرشف لكنه شغّال |
| Segment Anything | https://github.com/facebookresearch/segment-anything | Apache-2.0 | تحديد وفصل أي عنصر في الصورة بدقة (mask) |
| ImageMagick | https://github.com/ImageMagick/ImageMagick | ImageMagick License (شبيهة Apache-2.0) | معالجة صور بالسكربت: قص، تحجيم، دمج، ضغط — العمود الفقري للصور |

### 4) المونتاج البرمجي وإنتاج الفيديو — `Video_Automation/`

| الأداة | اللينك | الترخيص | وظيفتها |
|--------|--------|---------|---------|
| FFmpeg | https://github.com/FFmpeg/FFmpeg | LGPL-2.1+ (وبعض المكوّنات GPL) | العمود الفقري لكل حاجة: قص، دمج، ضغط، ترجمة، حركة، تسريع |
| MoviePy | https://github.com/Zulko/moviepy | MIT | مونتاج ببايثون: تركيب مقاطع، نصوص، مؤثرات، تصدير |
| auto-editor | https://github.com/WyattBlue/auto-editor | Unlicense | حذف الصمت والأجزاء الساكنة أوتوماتيك من الفيديو |
| Blender | https://github.com/blender/blender | GPL-2.0-or-later | 3D وأنيميشن وموشن جرافيك + مونتاج عبر Python API |
| Manim | https://github.com/ManimCommunity/manim | MIT | رسومات توضيحية وموشن جرافيك بالكود (الأفضل لشرح المفاهيم) |
| Shotcut | https://github.com/mltframework/shotcut | GPL-3.0 | مونتاج فيديو بواجهة رسومية مفتوحة المصدر |
| Kdenlive | https://github.com/KDE/kdenlive | GPL-3.0 | مونتاج احترافي بواجهة رسومية (MLT framework) |
| OpenTimelineIO | https://github.com/AcademySoftwareFoundation/OpenTimelineIO | Apache-2.0 | صيغة تبادل تايم لاين بين أدوات المونتاج والسكربتات |
| OBS Studio | https://github.com/obsproject/obs-studio | GPL-2.0 | تسجيل الشاشة والبث المباشر (لتسجيل فيديوهات الشرح) |
| Argos Translate | https://github.com/argosopentech/argos-translate | MIT | ترجمة نصوص/ملفات ترجمة أوفلاين بدون API |
| LibreTranslate | https://github.com/LibreTranslate/LibreTranslate | AGPL-3.0 | سيرفر ترجمة محلي بواجهة API (متوافق مع صيغة LibreTranslate/Argos) |
| yt-dlp | https://github.com/yt-dlp/yt-dlp | Unlicense | تنزيل صوت/فيديو من منصات كتير — **للمحتوى اللي عندك حق استخدامه فقط** |

---

## قوالب التشغيل الجاهزة

كلها في مجلدات `templates/` وبتتستدعى من أي مشروع. المتطلبات: `ffmpeg`, `python3`, `pip`.

| القالب | بيعمل إيه | أمر التشغيل |
|--------|-----------|-------------|
| `Scripts/templates/pipeline-full.sh` | نص واحد → صوت → SRT → فيديو نهائي | `bash pipeline-full.sh script.txt` |
| `Audio/templates/tts_local.sh` | نص → WAV بتعليق صوتي محلي (Piper) | `bash tts_local.sh script.txt out.wav` |
| `Visuals/templates/image_pipeline.sh` | صور → إزالة خلفية → تكبير → خلفية موحّدة | `bash image_pipeline.sh in/*.png` |
| `Video_Automation/templates/moviepy_edit.py` | تركيب صوت + صور + كابشن عربي | `python3 moviepy_edit.py` |
| `Video_Automation/templates/ffmpeg_package.sh` | ضغط وحرق الترجمة وتسوية الصوت للتسليم | `bash ffmpeg_package.sh final.mp4 captions.srt` |

---

## التثبيت السريع

```bash
# 1) الأدوات الأساسية
sudo apt install ffmpeg imagemagick git python3-pip

# 2) بايثون
pip install moviepy "faster-whisper" rembg piper-tts argos-translate arabic-reshaper python-bidi

# 3) LLM محلي
curl -fsSL https://ollama.com/install.sh | sh
ollama pull qwen3

# 4) صور (اختياري، يحتاج GPU أفضل)
git clone https://github.com/comfyanonymous/ComfyUI && cd ComfyUI && pip install -r requirements.txt
```

كل أمر هنا هو أمر تثبيت رسمي من المستودع نفسه. مفيش أي مفتاح API مطلوب: كل الأدوات دي تشتغل محلياً ومجاناً.

---

## الترخيص: إيه المسموح؟

| الترخيص | لو هتستخدم الأداة شخصياً/تجارياً | لو هتعدّل الكود وتوزّعه |
|---------|--------------------------------|--------------------------|
| MIT / Apache-2.0 / BSD / Unlicense | حر تماماً | لازم تحتفظ بنص الترخيص والإسناد (Apache كمان بيطلب إشارة للتغييرات) |
| MPL-2.0 | حر | التعديلات في ملفات المصدر تفضل بنفس الترخيص |
| LGPL (FFmpeg، edge-tts) | حر | تعديلك في المكتبة نفسها لازم يفضل LGPL، لكن برنامجك اللي بيستخدمها مش لازم |
| GPL-3.0 / AGPL-3.0 | حر للاستخدام والإنتاج | لو وزّعت نسخة معدّلة، لازم تنشر الكود بنفس الترخيص. AGPL كمان لو قدّمت الخدمة عبر الشبكة |

الخلاصة العملية: **استخدام الأدوات دي في إنتاج محتوى (فيديو، صوت، صور) مجاني ومفتوح، ومش بيلزمك تنشر حاجة.** الإلزام بيبدأ بس لما تعدّل كود الأداة نفسها وتوزّعه.

---

## قواعد الأمان (مهمة)

- **ممنوع أي مفتاح API أو باسورد أو توكن أو بيانات خاصة داخل أي ملف في المستودع.** لو أداة محتاجة مفتاح، خزّنه في متغير بيئة على جهازك (`.env` مستثنى من Git) واكتب في الملف اسم المتغير بس.
- المستودع ده عام (public): أي حاجة بتتكتب فيه بتتعرض للكل.
- لو انكتب سرّ بالغلط: اعمله rotate فوراً، وبعدين امسحه من تاريخ Git.

## التحقق والتحديث

- كل أداة في الجداول فوق تم التحقق من وجودها ومن ترخيصها من GitHub مباشرة (اسم المستودع + ملف الترخيص).
- قبل ما تعتمد على أداة في مشروع كبير، راجع صفحة المستودع: آخر commit، حالة الأرشفة، والمشاكل المفتوحة.
- بعض المستودعات مؤرشفة (Piper القديم، IOPaint) — شغالة لكن مش بتتحدّث؛ في الجدول مكتوب البديل الحديث لو موجود.
