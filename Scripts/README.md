# Scripts — الأفكار والبحث وكتابة السكريبت

المرحلة اللي قبل أي صوت أو صورة: من الموضوع لنص جاهز للتصوير/التعليق.

## الأدوات

| الأداة | الترخيص | بتعمل إيه |
|--------|---------|-----------|
| [Ollama](https://github.com/ollama/ollama) | MIT | تشغيل LLM محلي |
| [llama.cpp](https://github.com/ggml-org/llama.cpp) | MIT | تشغيل LLM على CPU |
| [vLLM](https://github.com/vllm-project/vllm) | Apache-2.0 | سيرفر سريع على GPU |
| [Open WebUI](https://github.com/open-webui/open-webui) | MIT (مع شرط علامة تجارية) | واجهة محادثة فوق Ollama |
| [GPT4All](https://github.com/nomic-ai/gpt4all) | MIT | موديلات محلية بواجهة سطح مكتب |
| [text-generation-webui](https://github.com/oobabooga/text-generation-webui) | AGPL-3.0 | واجهة ويب متقدمة للموديلات |
| [Fabric](https://github.com/danielmiessler/fabric) | MIT | أنماط جاهزة (تلخيص/أفكار/إعادة صياغة) |
| [LangChain](https://github.com/langchain-ai/langchain) | MIT | ربط خطوات وأدوات ببعضها |
| [LlamaIndex](https://github.com/run-llama/llama_index) | MIT | RAG على مصادرك الخاصة |
| [Transformers](https://github.com/huggingface/transformers) | Apache-2.0 | المكتبة الأم للموديلات |
| [SearXNG](https://github.com/searxng/searxng) | AGPL-3.0 | بحث ميتا محلي بدون API |
| [Perplexica](https://github.com/ItzCrazyKns/Perplexica) | MIT | بحث بالـ AI فوق SearXNG |

## التشغيل

```bash
# موديل محلي
ollama pull qwen3
ollama run qwen3 "اقترح 10 أفكار فيديو قصير عن توفير الطاقة في المنزل"

# أنماط جاهزة (Fabric)
fabric -p extract_wisdom < notes.txt
fabric -p summarize < article.txt

# بحث محلي (Docker)
docker run -d -p 8080:8080 --name searxng searxng/searxng
# النتيجة JSON: http://localhost:8080/search?q=الذكاء+الاصطناعي&format=json
```

## مسار العمل المقترح (اللي بيستخدمه القالب)

1. **موضوع خام** → `topic.txt`
2. **بحث**: SearXNG/Perplexica يجمع 5-10 مصادر → `research.md`
3. **زاوية + Hook**: برومبت واحد يطلع 3 زوايا مختلفة، تختار واحدة
4. **سكريبت مقسّم لمشاهد**: كل مشهد بسطر، ومعه الكلمة المفتاحية للصورة ومدة تقديرية
5. **مراجعة**: تشيل الحشو، تتأكد إن أول 3 ثواني فيها وعد واضح

قالب السكريبت اللي القالب بيتوقعه (`script.txt`):

```
[SCENE 01 | 6s | hook: سؤال صادم]
الجملة اللي بتتقال في المشهد الأول.

[SCENE 02 | 8s | visual: kitchen appliance closeup]
...
```

## القوالب

- `templates/pipeline-full.sh` — من `script.txt` لملف فيديو كامل (بيستدعي Audio و Video_Automation).
