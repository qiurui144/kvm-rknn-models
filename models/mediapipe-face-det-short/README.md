# mediapipe-face-det-short

MediaPipe BlazeFace short-range detector, INT8 RKNN for RK3588.

## Use case

Privacy face-redaction pipeline in kvm-privacy. Low-latency detection on
near-camera faces (≤ 2m); designed for selfie / video-call framing where
faces are large in frame.

## I/O

| Field | Value |
|-------|-------|
| Input name | `input` |
| Input shape | `[1, 3, 128, 128]` (NCHW, RGB) |
| Input dtype | `uint8` |
| Output[0] | `regressors` — `[1, 896, 16]` (anchor box offsets) |
| Output[1] | `classificators` — `[1, 896, 1]` (face score logits) |

## Preprocessing

- Resize keeping aspect, letterbox-pad to 128x128
- Normalise: mean `[127.5, 127.5, 127.5]`, std `[127.5, 127.5, 127.5]` (i.e. `(x-127.5)/127.5` → range `[-1, 1]`)
- Channel order: RGB

## Accuracy vs FP32

| Metric | FP32 baseline | INT8 RKNN | Delta |
|--------|--------------:|----------:|------:|
| AP (WIDER FACE easy) | _TBD_ | _TBD_ | _TBD_ |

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

MediaPipe upstream: Apache-2.0.
