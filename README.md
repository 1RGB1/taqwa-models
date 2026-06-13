# Taqwa Models

Model files downloaded on demand by the [Taqwa: Islamic Companion](https://apps.apple.com/app/id6775221928) app.

## Quran recitation ASR (Tajweed Trainer / Tasmee')

Whisper models fine-tuned on Quranic recitation by [Tarteel AI](https://huggingface.co/tarteel-ai)
(Apache-2.0), converted to ggml for on-device inference via whisper.cpp:

| File | Size | sha256 |
|---|---|---|
| `ggml-base-ar-quran-q8_0.bin` | 78 MB | `72194195f7d280adebec57acf2c6e01e209484322ec1cec21c275a3c0b1e3d77` |
| `ggml-silero-v5.1.2.bin` (VAD) | 864 KB | `29940d98d42b91fbd05ce489f3ecf7c72f0a42f027e4875919a28fb4c04ea2cf` |

### Provenance

- ASR model: converted from the official `tarteel-ai/whisper-base-ar-quran`
  HuggingFace weights with `whisper.cpp/models/convert-h5-to-ggml.py`
  (config `max_length` corrected to `max_target_positions`=448 — the upstream
  config value 1024 produces a broken ggml header), then quantized `q8_0`
  with `whisper-quantize`.
- VAD model: byte-identical copy of
  [`ggml-org/whisper-vad/ggml-silero-v5.1.2.bin`](https://huggingface.co/ggml-org/whisper-vad).

The app verifies the sha256 of every download against hashes pinned in its source.

## License

Model weights: Apache-2.0 (Tarteel AI). Silero VAD: MIT.
