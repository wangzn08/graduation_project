#!/usr/bin/env bash
# 第 36 轮。默认离线重算已有证据，不依赖厂商工具。
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
base=$(cd ../../../.. && pwd)/build/reuse/thirtysixth
if [[ -d ../../evidence ]]; then
    base=$(cd ../../evidence && pwd)
    (cd ../.. && sha256sum --quiet -c SHA256SUMS)
fi
python3 -B sampler/check.py
python3 -B candidates/quarter/check.py
python3 -B candidates/codec/check.py
python3 -B candidates/ring/check.py
if [[ ${1:-} == --simulate ]]; then
    python3 -B sampler/check.py --simulate
    python3 -B candidates/quarter/check.py --simulate
    python3 -B candidates/codec/check.py --simulate
    python3 -B candidates/ring/check.py --simulate --prove --unisim
    python3 -B candidates/hash/check.py
elif (( $# )); then
    exit 2
fi
python3 -B standalone/score.py
python3 -B standalone/solo2.py
for tag in lead retain codec ring pack ahead quarter; do
    python3 -B verification/check.py "$tag"
    python3 -B score.py "$tag"
    if [[ "$tag" != lead ]]; then
        python3 -B verification/reset/run.py "$tag" --build "$base"
    fi
done
python3 -B verification/timeline/run.py --build "$base"
python3 -B results.py
python3 -B ablation.py
python3 -B dashboard.py
echo 'PASS HQC-1/3/5 round 36, zero DSP'
