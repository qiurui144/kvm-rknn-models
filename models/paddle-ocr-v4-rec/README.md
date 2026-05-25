# paddle-ocr-v4-rec

PaddleOCR v4 text recognition model (CN+EN), quantized INT8 for RK3588 NPU.

## Use case

Recognises text inside cropped bounding boxes produced by
`paddle-ocr-v4-det`. Supports Simplified Chinese + English characters.

## I/O

| Field | Value |
|-------|-------|
| Input name | `x` |
| Input shape | `[1, 3, 48, 320]` (NCHW, RGB) |
| Input dtype | `uint8` |
| Output name | `softmax_5.tmp_0` |
| Output shape | `[1, 40, 6625]` (sequence x charset) |

## Preprocessing

- Resize to height 48, keep aspect, pad width to 320
- Normalise: mean `[127.5, 127.5, 127.5]`, std `[127.5, 127.5, 127.5]` (i.e. `(x-127.5)/127.5`)
- Channel order: RGB

## Accuracy vs FP32

| Metric | FP32 baseline | INT8 RKNN | Delta |
|--------|--------------:|----------:|------:|
| Accuracy (CN test set) | _TBD_ | _TBD_ | _TBD_ |
| Accuracy (EN test set) | _TBD_ | _TBD_ | _TBD_ |

> Pending real device benchmark.

## Latency on RK3588 (6 TOPS NPU)

| Metric | Value |
|--------|------:|
| p50 (ms) | _pending_ |
| p95 (ms) | _pending_ |
| p99 (ms) | _pending_ |
| Throughput (fps) | _pending_ |

> Pending real device benchmark.

## License

PaddleOCR upstream: Apache-2.0.
