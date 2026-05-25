#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
#
# verify-catalog.sh — sanity check index.json against on-disk model subdirs.
#
# Checks:
#   1. index.json is valid JSON with schema_version + models[]
#   2. each models[].subdir exists on disk
#   3. each subdir has README.md + config.toml + convert.sh
#   4. no orphan subdirs under models/ that aren't in index.json
#
# Exit code: 0 OK, 1 catalog has issues, 2 prereq missing.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INDEX_JSON="${REPO_ROOT}/index.json"

if [[ ! -f "$INDEX_JSON" ]]; then
    echo "ERROR: index.json not found at $INDEX_JSON" >&2
    exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "ERROR: python3 required" >&2
    exit 2
fi

python3 - "$REPO_ROOT" "$INDEX_JSON" <<'PYEOF'
import json
import os
import sys

repo_root = sys.argv[1]
index_path = sys.argv[2]

with open(index_path) as f:
    try:
        cat = json.load(f)
    except json.JSONDecodeError as e:
        print(f'FAIL: index.json invalid JSON: {e}', file=sys.stderr)
        sys.exit(1)

errors = []

if cat.get('schema_version') != 1:
    errors.append(f'schema_version must be 1, got {cat.get("schema_version")!r}')

models = cat.get('models')
if not isinstance(models, list) or not models:
    errors.append('models[] must be a non-empty list')
    print('\n'.join(errors), file=sys.stderr)
    sys.exit(1)

required_fields = {'id', 'version', 'task', 'quant', 'size_mb',
                   'rknn_runtime_version', 'release_url', 'subdir'}
required_files = {'README.md', 'config.toml', 'convert.sh'}

declared_subdirs = set()

for i, m in enumerate(models):
    missing = required_fields - set(m.keys())
    if missing:
        errors.append(f'models[{i}] ({m.get("id", "?")}): missing fields {sorted(missing)}')
        continue

    subdir_rel = m['subdir']
    declared_subdirs.add(subdir_rel)
    subdir_abs = os.path.join(repo_root, subdir_rel)

    if not os.path.isdir(subdir_abs):
        errors.append(f'models[{i}] {m["id"]}: subdir {subdir_rel} does not exist')
        continue

    for fname in required_files:
        if not os.path.isfile(os.path.join(subdir_abs, fname)):
            errors.append(f'models[{i}] {m["id"]}: missing {subdir_rel}/{fname}')

# Detect orphan subdirs
models_root = os.path.join(repo_root, 'models')
if os.path.isdir(models_root):
    on_disk = {f'models/{name}' for name in os.listdir(models_root)
               if os.path.isdir(os.path.join(models_root, name))}
    orphans = on_disk - declared_subdirs
    for o in sorted(orphans):
        errors.append(f'orphan subdir not in index.json: {o}')

if errors:
    print('verify-catalog FAILED', file=sys.stderr)
    for e in errors:
        print(f'  - {e}', file=sys.stderr)
    sys.exit(1)

print(f'OK: {len(models)} models, all subdirs valid')
PYEOF
