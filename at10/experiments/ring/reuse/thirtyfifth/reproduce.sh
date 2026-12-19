#!/usr/bin/env bash
# 第 35 轮。在新构建区逐个重跑。保留旧回执和所有检查点。
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
tag=$1
case "$tag" in direct|dual|ram|burst|fused|lut|theta) ;; *) exit 2 ;; esac
base=$(cd ../../../.. && pwd)/build/reuse/thirtyfifth
test ! -e "$base/physical/$tag"
test ! -e "$base/verification/$tag"
python3 -B physical/prepare.py "$tag"
if [[ $tag != direct ]]; then
    python3 -B verification/check.py "$tag" --run
fi
if [[ $tag == direct || $tag == dual ]]; then
    bash physical/run.sh "$tag" synth
else
    bash physical/run.sh "$tag" all
    python3 -B ../thirtyfourth/physical/gate.py "$tag" --run --jobs 10 --build "$base" --source33 ../thirtythird
fi
python3 -B score.py "$tag" --record --output "$base/physical/$tag/reproduced.json"
