# Visuals — توليد الصور وإزالة الخلفية ومعالجة المرئيات

## الأدوات

| الأداة | الترخيص | الاستخدام |
|--------|---------|-----------|
| [ComfyUI](https://github.com/comfyanonymous/ComfyUI) | GPL-3.0 | توليد بالعقد + API للأتمتة |
| [Stable Diffusion WebUI](https://github.com/AUTOMATIC1111/stable-diffusion-webui) | AGPL-3.0 | واجهة كاملة txt2img/img2img |
| [InvokeAI](https://github.com/invoke-ai/InvokeAI) | Apache-2.0 | واجهة احترافية بمشاريع |
| [Diffusers](https://github.com/huggingface/diffusers) | Apache-2.0 | توليد من داخل بايثون |
| [ControlNet](https://github.com/lllyasviel/ControlNet) | Apache-2.0 | تثبيت التكوين بين المشاهد |
| [rembg](https://github.com/danielgatis/rembg) | MIT | إزالة خلفية |
| [backgroundremover](https://github.com/nadermx/backgroundremover) | MIT | إزالة خلفية صور وفيديو |
| [Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN) | BSD-3-Clause | تكبير وتحسين |
| [Upscayl](https://github.com/upscayl/upscayl) | AGPL-3.0 | تكبير بواجهة |
| [IOPaint](https://github.com/Sanster/IOPaint) | Apache-2.0 | مسح عناصر (مستودع مؤرشف) |
| [Segment Anything](https://github.com/facebookresearch/segment-anything) | Apache-2.0 | فصل العناصر بدقة |
| [ImageMagick](https://github.com/ImageMagick/ImageMagick) | ImageMagick License | قص/تحجيم/دمج/ضغط |

## توليد الصور أوتوماتيك (ComfyUI API)

1. صمّم الـ workflow مرة واحدة في واجهة ComfyUI واعمله Export (API).
2. شغّل السيرفر: `python main.py --listen 127.0.0.1 --port 8188`
3. ابعت الـ workflow كـ JSON:

```python
import json, urllib.request
wf = json.load(open("workflow_api.json"))
# عدّل الـ prompt في العقدة اللي فيها النص قبل الإرسال
req = urllib.request.Request("http://127.0.0.1:8188/prompt",
    data=json.dumps({"prompt": wf}).encode(), headers={"Content-Type": "application/json"})
print(urllib.request.urlopen(req).read())
```

الصور بتتحفظ في مجلد `ComfyUI/output/`.

## إزالة الخلفية

```bash
pip install "rembg[cli]"
rembg i scene_01.png scene_01_nobg.png
```

## تكبير وتحسين

```bash
git clone https://github.com/xinntao/Real-ESRGAN && cd Real-ESRGAN
pip install -r requirements.txt
python inference_realesrgan.py -n RealESRGAN_x4plus -i inputs -o results
```

## معالجة بالجملة (ImageMagick)

```bash
# توحيد المقاس 1080x1920 مع قص مركزي
magick mogrify -resize 1080x1920^ -gravity center -extent 1080x1920 *.png

# تحويل الدفعة لـ WebP بجودة 85
magick mogrify -format webp -quality 85 *.png
```

## نصائح للاتساق البصري

- ثبّت seed واحد لكل مشاهد الفيديو لو عايز نفس الستايل.
- استخدم ControlNet (openpose/depth) عشان العناصر تفضل في نفس المكان بين المشاهد.
- اكتب في البرومبت نفس وصف الإضاءة والعدسة في كل المشاهد ("soft window light, 50mm").
- خرج الصور بمقاس الفيديو النهائي من الأول (1080x1920 للريلز/شورتس) لتجنّب القص المتكرر.

## القوالب

- `templates/image_pipeline.sh` — إزالة خلفية + تكبير + خلفية موحّدة لكل الصور في مجلد.
