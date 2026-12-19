#!/usr/bin/env bash
# 先跑原始电路，再核对加速模型和完整向量。
set -euo pipefail
cd "$(dirname "$0")/.."
trial=$(cd ../../../.. && pwd)/build/reuse/thirtyfourth/designs/$1
opts=("$1" --snapshot "$trial" --jobs 12 --parts 12)
python3 -B verification/run.py "${opts[@]}" --suite smoke
python3 -B verification/accel/launch.py "${opts[@]}"
