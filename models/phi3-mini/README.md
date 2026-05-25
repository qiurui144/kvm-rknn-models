# phi3-mini

Microsoft Phi-3 Mini (3.8B params) LLM, W8A8 quantized for RK3588 NPU.

## Use case

Higher-quality local Agent LLM for RK3588 boards with sufficient VRAM
(LPDDR5 ≥ 8 GB recommended). Slower than qwen3-0.6b but stronger
reasoning + instruction-following.

## I/O

| Field | Value |
|-------|-------|
| Architecture | Phi-3 decoder-only |
| Hidden size | 3072 |
| Layers | 32 |
| Context length | 4096 (RKNN-LLM max) |
| Vocab | 32064 |
| Quant scheme | W8A8 |

> Runtime is `rkllm-runtime`. See https://github.com/airockchip/rknn-llm.

## Preprocessing

Tokenisation via Phi-3 tokenizer (SentencePiece). No image preprocessing.

## Accuracy vs FP32

| Metric | FP32 baseline | W8A8 RKNN | Delta |
|--------|--------------:|----------:|------:|
| MMLU (5-shot) | _TBD_ | _TBD_ | _TBD_ |
| HumanEval | _TBD_ | _TBD_ | _TBD_ |

> Pending real device benchmark.

## Latency on RK3588 (6 TOPS NPU)

| Metric | Value |
|--------|------:|
| TTFT p50 (ms) | _pending_ |
| Decode throughput (tok/s) | _pending_ |
| Prefill throughput (tok/s) | _pending_ |

> Pending real device benchmark.

## License

Phi-3 upstream: MIT (per Microsoft release).
