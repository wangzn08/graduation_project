#!/usr/bin/env bash
# 第 35 轮。默认仅核验既有证据。可在无 Vivado 和 VCS 的目录中解压复查。
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
if [[ -d ../../evidence ]]; then
    (cd ../.. && sha256sum --quiet -c SHA256SUMS)
fi
python3 -B sampler/arithmetic.py
python3 -B candidates/lut/build.py
python3 -B codec/check.py
if [[ ${1:-} == --samplers ]]; then
    for name in dual burst; do python3 -B sampler/check.py "$name"; done
    for name in stream burst; do python3 -B candidates/stream/check.py "$name"; done
    python3 -B candidates/lut/check.py
    python3 -B codec/check.py --simulate
elif (( $# )); then
    exit 2
fi
python3 -B rejected.py
python3 -B score.py direct
for tag in dual ram burst fused lut theta; do
    python3 -B verification/check.py "$tag"
    python3 -B score.py "$tag"
done
python3 -B results.py
python3 -B dashboard.py
echo 'PASS HQC-1/3/5 round 35, zero DSP'
