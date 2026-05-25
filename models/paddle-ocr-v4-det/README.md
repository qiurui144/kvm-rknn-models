# paddle-ocr-v4-det

PaddleOCR v4 text detection model, quantized INT8 for RK3588 NPU.

## Use case

Screen text region detection for KVM screen OCR. Locates bounding boxes
around text on a captured screen frame; downstream `paddle-ocr-v4-rec`
recognises each region.

## I/O

| Field | Value |
|-------|-------|
| Input name | `x` |
| Input shape | `[1, 3, 736, 1280]` (NCHW, RGB) |
| Input dtype | `uint8` (RKNN handles int8 quant internally) |
| Output name | `sigmoid_0.tmp_0` |
| Output shape | `[1, 1, 736, 1280]` (probability heatmap) |

## Preprocessing

- Resize longer side to 1280 keeping aspect, pad to (736, 1280)
- Normalise: mean `[123.675, 116.28, 103.53]`, std `[58.395, 57.12, 57.375]`
- Channel order: RGB

## Accuracy vs FP32

| Metric | FP32 baseline | INT8 RKNN | Delta |
|--------|--------------:|----------:|------:|
| H-Mean (ICDAR2015) | _TBD_ | _TBD_ | _TBD_ |

> Pending real device benchmark.

## Latency on RK3588 (6 TOPS NPU)

| Metric | Value |
|--------|------:|
| p50 (ms) | _pending_ |
| p95 (ms) | _pending_ |
| p99 (ms) | _pending_ |
| Throughput (fps) | _pending_ |

> Pending real device benchmark. Run `tools/bench.sh --model models/paddle-ocr-v4-det/model.rknn`
> on RK3588 to populate.

## License

PaddleOCR upstream: Apache-2.0. See https://github.com/PaddlePaddle/PaddleOCR
