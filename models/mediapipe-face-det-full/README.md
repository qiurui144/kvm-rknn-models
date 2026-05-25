# mediapipe-face-det-full

MediaPipe BlazeFace full-range detector, INT8 RKNN for RK3588.

## Use case

High-res / further-distance face detection (up to ~5m) for room-scale
screen captures. Used when short-range model fails to detect small faces.

## I/O

| Field | Value |
|-------|-------|
| Input name | `input` |
| Input shape | `[1, 3, 192, 192]` (NCHW, RGB) |
| Input dtype | `uint8` |
| Output[0] | `regressors` — `[1, 2304, 16]` |
| Output[1] | `classificators` — `[1, 2304, 1]` |

## Preprocessing

- Resize keeping aspect, letterbox-pad to 192x192
- Normalise: mean `[127.5, 127.5, 127.5]`, std `[127.5, 127.5, 127.5]`
- Channel order: RGB

## Accuracy vs FP32

| Metric | FP32 baseline | INT8 RKNN | Delta |
|--------|--------------:|----------:|------:|
| AP (WIDER FACE hard) | _TBD_ | _TBD_ | _TBD_ |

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
