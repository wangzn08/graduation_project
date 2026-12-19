#!/usr/bin/env bash
# 只读审计。离线包不需要 VCS、Vivado、Yosys 或网络。
set -euo pipefail
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1 PYTHONUTF8=1
old=$PWD/../thirtythird
build=$(cd ../../../.. && pwd)/build/reuse/thirtyfourth
if [[ -d evidence ]]; then
    old=$PWD/reference/thirtythird
    build=$PWD/evidence
    sha256sum --quiet -c SHA256SUMS
fi
args=(--build "$build" --source33 "$old")
python3 -B codec/review.py --build "$build/codec" --source33 "$old"
for tag in alpha beta gamma delta epsilon zeta; do
    python3 -B verification/accel/audit.py "$tag" --build "$build/verification" --source33 "$old"
done
for tag in gamma delta epsilon zeta; do
    python3 -B ring/trace.py "$tag" "${args[@]}"
done
python3 -B ablation/check.py "${args[@]}"
python3 -B codec/standalone/check.py --build "$build"
for tag in ring ring2 gamma delta epsilon zeta decoder; do
    python3 -B physical/report.py "$tag" "${args[@]}"
done
python3 -B codec/standalone/compare.py
python3 -B ring/geometry.py
python3 -B hash/check.py
python3 -B ring/geometry.py --snapshot "$build/physical/epsilon"
python3 -B results.py "${args[@]}"
python3 -B physical/profile.py --build "$build"
python3 -B physical/polish.py --build "$build"
python3 -B dashboard.py
if [[ ${1:-} == --samplers ]]; then
    for sample in sampler sampler/fast sampler/pipe sampler/finish sampler/prefetch; do
        python3 -B "$sample/check.py"
    done
fi
