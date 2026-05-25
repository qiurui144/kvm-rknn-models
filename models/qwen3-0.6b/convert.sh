#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
#
# Convert Qwen3-0.6B HF checkpoint to RKLLM W8A8.
# Run on x86 host with rkllm-toolkit installed.
# See https://github.com/airockchip/rknn-llm for toolkit install.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_HF="${SOURCE_HF:-sources/qwen3-0.6b/Qwen3-0.6B}"
DATASET_JSON="${DATASET_JSON:-sources/qwen3-0.6b/calibration.json}"
OUTPUT_RKLLM="${OUTPUT_RKLLM:-${SCRIPT_DIR}/model.rkllm}"
TARGET_PLATFORM="${TARGET_PLATFORM:-rk3588}"

if ! python3 -c "from rkllm.api import RKLLM" 2>/dev/null; then
    echo "ERROR: rkllm-toolkit not installed. See https://github.com/airockchip/rknn-llm" >&2
    exit 2
fi

python3 - <<PYEOF
from rkllm.api import RKLLM

llm = RKLLM()
ret = llm.load_huggingface(model='${SOURCE_HF}', model_lora=None, device='cpu')
assert ret == 0
ret = llm.build(
    do_quantization=True,
    optimization_level=1,
    quantized_dtype='w8a8',
    quantized_algorithm='normal',
    target_platform='${TARGET_PLATFORM}',
    num_npu_core=3,
    extra_qparams=None,
    dataset='${DATASET_JSON}',
)
assert ret == 0
ret = llm.export_rkllm('${OUTPUT_RKLLM}')
assert ret == 0
print('OK -> ${OUTPUT_RKLLM}')
PYEOF
