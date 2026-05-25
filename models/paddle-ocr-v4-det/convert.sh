#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
#
# Convert PaddleOCR v4 detection model to RKNN INT8.
# Run on x86 host with RKNN-Toolkit2 >= 2.3.2 installed.
# NOT runnable inside kvm-build-env (toolkit is x86 only).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_ONNX="${SOURCE_ONNX:-sources/paddle-ocr-v4-det/model.onnx}"
DATASET_TXT="${DATASET_TXT:-sources/paddle-ocr-v4-det/dataset.txt}"
OUTPUT_RKNN="${OUTPUT_RKNN:-${SCRIPT_DIR}/model.rknn}"
TARGET_PLATFORM="${TARGET_PLATFORM:-rk3588}"

if ! python3 -c "import rknn.api" 2>/dev/null; then
    echo "ERROR: RKNN-Toolkit2 not installed. See https://github.com/airockchip/rknn-toolkit2" >&2
    exit 2
fi

python3 - <<PYEOF
from rknn.api import RKNN

rknn = RKNN(verbose=True)
rknn.config(
    mean_values=[[123.675, 116.28, 103.53]],
    std_values=[[58.395, 57.12, 57.375]],
    quantized_dtype='asymmetric_quantized-8',
    target_platform='${TARGET_PLATFORM}',
)
assert rknn.load_onnx(model='${SOURCE_ONNX}') == 0
assert rknn.build(do_quantization=True, dataset='${DATASET_TXT}') == 0
assert rknn.export_rknn('${OUTPUT_RKNN}') == 0
rknn.release()
print('OK -> ${OUTPUT_RKNN}')
PYEOF
