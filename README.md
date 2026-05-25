# kvm-rknn-models

> Quantized INT8 model zoo for RK3588 NPU. Models used by KVM main +
> kvm-privacy + future skills.

## What's here

| Model | Source | Quant | Size | Use case |
|-------|--------|-------|-----:|----------|
| `paddle-ocr-v4-det.rknn` | PaddleOCR v4 | INT8 | 1.7 MB | Screen text detection |
| `paddle-ocr-v4-rec.rknn` | PaddleOCR v4 | INT8 | 7.0 MB | Screen text recognition (CN+EN) |
| `mediapipe-face-det-short.rknn` | MediaPipe BlazeFace | INT8 | 0.8 MB | Privacy face redaction |
| `mediapipe-face-det-full.rknn` | MediaPipe BlazeFace Full | INT8 | 1.9 MB | High-res face detection |
| `qwen3-0.6b-w8a8.rknn` | Qwen3 0.6B | W8A8 | ~700 MB | Fallback local Agent LLM |
| `phi3-mini-w8a8.rknn` | Phi3 Mini 3.8B | W8A8 | ~3.8 GB | Local Agent LLM (high VRAM) |

## Per-model spec

Each subdir has:
- `model.rknn` — the converted model
- `config.toml` — input/output shape, preprocessing params
- `README.md` — accuracy vs FP32 / latency at RK3588 6TOPS / sample usage
- `convert.sh` — RKNN-Toolkit2 conversion script (reproduces from source)

## Use

```bash
# Linux on RK3588 (with rknn-runtime installed)
python3 -c "
from rknnlite.api import RKNNLite
r = RKNNLite()
r.load_rknn('paddle-ocr-v4-det.rknn')
r.init_runtime()
out = r.inference(inputs=[img])
"
```

Or in Rust via `rknn-rs` crate (vendored by kvm-privacy).

## Verification

Every model has a baseline accuracy + latency measured **on RK3588**
(per KVM CLAUDE.md §模型测试目标硬件 — 4090 not allowed for KVM model
validation):

```bash
# In kvm-build-env on aarch64 device:
./bench paddle-ocr-v4-rec.rknn --reps 100 --warmup 10
# Outputs: p50 / p95 latency_ms, accuracy_vs_fp32
```

## Add a model

1. Place source in `sources/<model-name>/` (ONNX / PaddlePaddle / PyTorch)
2. Add `convert.sh` using RKNN-Toolkit2 (host x86 only — not in kvm-build-env)
3. Add `model.rknn` + `config.toml` + `README.md`
4. Run benchmark on RK3588, paste numbers in README
5. PR with manifest in catalog `index.json`

## License

Apache-2.0 for the catalog + scripts.
Each individual model retains its upstream license — see per-model README.

## Related

- [kvm-privacy](https://github.com/qiurui144/kvm-privacy) — major consumer
- KVM main `privacy/info-privacy-rs/deps/` — currently vendors rknn-lite runtime
