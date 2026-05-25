# qwen3-0.6b

Qwen3 0.6B parameter LLM, W8A8 quantized for RK3588 NPU.

## Use case

Local fallback Agent LLM when cloud relay (hiapi.online) is unreachable
or user opted into full-local mode. Smaller footprint than phi3-mini for
lower-VRAM RK3588 boards.

## I/O

| Field | Value |
|-------|-------|
| Architecture | Qwen3 decoder-only |
| Hidden size | 1024 |
| Layers | 28 |
| Context length | 4096 (RKNN-LLM max) |
| Vocab | 151936 |
| Quant scheme | W8A8 (weights INT8, activations INT8) |

> Runtime is `rkllm-runtime` (not `rknnlite`). See
> https://github.com/airockchip/rknn-llm for the runtime API.

## Preprocessing

Tokenisation via Qwen3 tokenizer (BPE). No image preprocessing.

## Accuracy vs FP32

| Metric | FP32 baseline | W8A8 RKNN | Delta |
|--------|--------------:|----------:|------:|
| MMLU (5-shot) | _TBD_ | _TBD_ | _TBD_ |
| Perplexity (WikiText) | _TBD_ | _TBD_ | _TBD_ |

> Pending real device benchmark.

## Latency on RK3588 (6 TOPS NPU)

| Metric | Value |
|--------|------:|
| TTFT p50 (ms) | _pending_ |
| Decode throughput (tok/s) | _pending_ |
| Prefill throughput (tok/s) | _pending_ |

> Pending real device benchmark.

## License

Qwen3 upstream: Apache-2.0 (per Alibaba release).
