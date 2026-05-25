#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
#
# Benchmark a .rknn model on RK3588 using rknnlite.
#
# Usage:
#   tools/bench.sh --model <path-to-model.rknn> [--reps 100] [--warmup 10]
#
# Outputs JSON to stdout:
#   {"model_id": "...", "p50_ms": ..., "p95_ms": ..., "p99_ms": ..., "throughput_fps": ...}
#
# If rknnlite is not installed (e.g. running on x86 host), prints a graceful
# skip message and exits 0. Run on a real RK3588 device for benchmark data.

set -euo pipefail

MODEL=""
REPS=100
WARMUP=10

while [[ $# -gt 0 ]]; do
    case "$1" in
        --model) MODEL="$2"; shift 2 ;;
        --reps)  REPS="$2";  shift 2 ;;
        --warmup) WARMUP="$2"; shift 2 ;;
        -h|--help)
            grep -E '^# ' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "ERROR: unknown arg: $1" >&2
            exit 2
            ;;
    esac
done

if [[ -z "$MODEL" ]]; then
    echo "ERROR: --model <path> required" >&2
    exit 2
fi

if [[ ! -f "$MODEL" ]]; then
    echo "ERROR: model file not found: $MODEL" >&2
    exit 2
fi

# Detect rknnlite availability gracefully
if ! python3 -c "from rknnlite.api import RKNNLite" 2>/dev/null; then
    echo "RKNN runtime not on this host; run on RK3588" >&2
    exit 0
fi

python3 - "$MODEL" "$REPS" "$WARMUP" <<'PYEOF'
import json
import os
import sys
import time
import numpy as np
from rknnlite.api import RKNNLite

model_path = sys.argv[1]
reps = int(sys.argv[2])
warmup = int(sys.argv[3])

model_id = os.path.basename(os.path.dirname(os.path.abspath(model_path)))

rknn = RKNNLite()
if rknn.load_rknn(model_path) != 0:
    print(f'ERROR: load_rknn failed: {model_path}', file=sys.stderr)
    sys.exit(1)

# RK3588 has 3 NPU cores; auto picks one
if rknn.init_runtime(core_mask=RKNNLite.NPU_CORE_AUTO) != 0:
    print('ERROR: init_runtime failed', file=sys.stderr)
    sys.exit(1)

# Query input attrs to build a dummy input
in_attrs = rknn.query_in_out_num()
# Default to a generic 1x3x224x224 uint8 zero input; real test should
# provide a representative tensor. This dummy run is for latency only.
dummy = np.zeros((1, 3, 224, 224), dtype=np.uint8)

# Warmup
for _ in range(warmup):
    rknn.inference(inputs=[dummy])

latencies_ms = []
for _ in range(reps):
    t0 = time.perf_counter()
    rknn.inference(inputs=[dummy])
    t1 = time.perf_counter()
    latencies_ms.append((t1 - t0) * 1000.0)

rknn.release()

latencies_ms.sort()
def pct(p):
    k = int(round((p / 100.0) * (len(latencies_ms) - 1)))
    return latencies_ms[k]

p50 = pct(50)
p95 = pct(95)
p99 = pct(99)
mean_s = sum(latencies_ms) / 1000.0 / len(latencies_ms)
throughput = 1.0 / mean_s if mean_s > 0 else 0.0

out = {
    'model_id': model_id,
    'reps': reps,
    'warmup': warmup,
    'p50_ms': round(p50, 3),
    'p95_ms': round(p95, 3),
    'p99_ms': round(p99, 3),
    'throughput_fps': round(throughput, 2),
}
print(json.dumps(out, indent=2))
PYEOF
