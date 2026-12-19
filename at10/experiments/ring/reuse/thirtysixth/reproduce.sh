#!/usr/bin/env bash
# 第 36 轮。在原工程的新构建区逐个重跑，保留已测版本的回执。
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
tag=$1
case "$tag" in lead|retain|codec|ring|pack|ahead|quarter) ;; *) exit 2 ;; esac
base=$(cd ../../../.. && pwd)/build/reuse/thirtysixth
test ! -e "$base/physical/$tag"
test ! -e "$base/verification/$tag"
python3 -B physical/prepare.py "$tag"
python3 -B verification/check.py "$tag" --run
if [[ "$tag" != lead ]]; then
    python3 -B verification/reset/run.py "$tag" --run --build "$base"
fi
bash physical/run.sh "$tag" all
python3 -B physical/ready.py "$base/physical/$tag/physical.v"
python3 -B ../thirtyfourth/physical/gate.py "$tag" --run --jobs 10 --build "$base" --source33 ../thirtythird
python3 -B score.py "$tag" --record --output "$base/physical/$tag/reproduced.json"
