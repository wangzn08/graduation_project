#!/usr/bin/env bash
# 第 37 轮。将已通过 21 笔冒烟的三档整机送入第 36 轮完整物理流程。
set -euo pipefail
cd "$(dirname "$0")/.."
base=$(cd ../../../.. && pwd)
prev=$PWD/../thirtysixth
build=$base/build/reuse/thirtyseventh
tag=${1:?candidate name}
step=${2:-all}
[[ "$tag" == row || "$tag" == wide || "$tag" == lean ]]
work=$build/system/"$tag"
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
phase() (
    source "$base/experiments/performance/vivado_lock.sh"
    cd "$work"
    sha256sum --quiet -c sources.sha
    date
    test ! -e "$1.log"
    "$VIVADO_HOME/bin/vivado" -mode batch -source build.tcl -tclargs "$1" "$(cat top)" >"$1.log" 2>&1 || {
        tail -25 "$1.log"; exit 1
    }
    grep '^ZERO_DSP_CONFIRMED' "$1.log"
    grep "^$2_COMPLETE" "$1.log"
    sha256sum --quiet -c sources.sha
    date
)
case "$step" in
    synth|all)
        python3 -B kem/score.py "$tag"
        mkdir -p "$build/system"
        mkdir "$work"
        cp -a "$build/kem/$tag/rtl" "$work/"
        cmp "$work/rtl/sources.f" "$prev/rtl/sources.f"
        while read -r file; do
            src="$prev/$file"
            if [[ -f candidates/"$tag"/"$file" ]]; then src=candidates/"$tag"/"$file"; fi
            cmp "$src" "$work/$file"
        done < "$work/rtl/sources.f"
        cp "$prev/physical/clock.xdc" "$prev/physical/build.tcl" "$prev/candidates/ahead/guide" "$work/"
        echo hqc_tri_kem >"$work/top"
        (cd "$work"; { printf '%s\n' build.tcl top clock.xdc rtl/sources.f guide; cat rtl/sources.f; } | xargs sha256sum >sources.sha)
        phase synth SYNTH
        if [[ $step == synth ]]; then exit 0; fi ;;
    route|speed) ;;
    *) echo 'usage: bash kem/physical.sh {row|wide|lean} [all|synth|route|speed]' >&2; exit 2 ;;
esac
if [[ $step != speed ]]; then
    test -s "$work/synth.dcp"
    test ! -e "$work/routed.dcp"
    phase route ROUTE
fi
grep '^CMD_READY_DRIVER_PROTECTED$' "$work/route.log"
python3 -B kem/ready.py "$work/physical.v"
test -s "$work/routed.dcp"
test ! -e "$work/speed.dcp"
phase speed SPEED
python3 -B kem/ready.py "$work/speed.v"
