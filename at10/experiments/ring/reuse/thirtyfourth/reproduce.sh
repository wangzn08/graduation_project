#!/usr/bin/env bash
# 第 34 轮。一份候选从源清单到计拍、物理报告和无延时网表验证。
# 已有构建拒绝覆盖，已有的快照可用 physical/freeze.sh TAG --check 验证。
set -euo pipefail
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1 PYTHONUTF8=1
base=$(cd ../../../.. && pwd)
work=$base/build/reuse/thirtyfourth
tag=${1:?usage: reproduce.sh ring2|gamma|delta|epsilon|zeta|decoder|alpha|beta|ring}
physical/freeze.sh "$tag"
case "$tag" in
    ring|ring2)
        trial=a
        if [[ $tag == ring2 ]]; then trial=b; fi
        ring/run.sh "$trial" 9 "$work/designs/$tag"
        python3 -B ring/geometry.py --snapshot "$work/designs/$tag"
        ;;
    alpha|beta|gamma|delta|epsilon|zeta)
        verification/test.sh "$tag"
        if [[ $tag != zeta && -f $work/verification/alpha/fast/receipt.json && $tag != alpha ]]; then
            python3 -B verification/accel/audit.py "$tag" --reuse alpha
        else
            python3 -B verification/accel/audit.py "$tag" --prove --yosys "$base/../../tools/proof/bin/yowasp-yosys"
        fi
        if [[ $tag == alpha || $tag == beta ]]; then
            physical/run.sh "$tag" synth
            exit 0
        fi
        python3 -B ring/trace.py "$tag" --run
        ;;
    decoder)
        python3 -B codec/standalone/check.py --rtl
        ;;
esac
physical/run.sh "$tag" all
if [[ $tag == decoder ]]; then
    python3 -B codec/standalone/check.py --gate
else
    python3 -B physical/gate.py "$tag" --run
fi
# 新布线受工具环境影响，保留在构建目录，不覆盖已发布结果。
python3 -B physical/report.py "$tag" --record --output "$work/physical/$tag/reproduced.json"
