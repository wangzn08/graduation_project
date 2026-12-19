#!/usr/bin/env bash
# 第 36 轮。单独实现六库双路环乘，只冻结 4 个乘法器文件，使用公共物理任务锁。
set -euo pipefail
cd "$(dirname "$0")/.."
base=$(cd ../../../.. && pwd)
build=$base/build/reuse/thirtysixth
step=${1:-all}
work=$build/physical/solo
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
phase() (
    source "$base/experiments/performance/vivado_lock.sh"
    cd "$work"
    sha256sum --quiet -c sources.sha
    date
    "$VIVADO_HOME/bin/vivado" -mode batch -source build.tcl -tclargs "$1" "$(cat top)" >"$1.log" 2>&1 || {
        tail -20 "$1.log"
        exit 1
    }
    grep "^ZERO_DSP_CONFIRMED" "$1.log"
    grep "^$2_COMPLETE" "$1.log"
    sha256sum --quiet -c sources.sha
    date
)
case "$step" in
    synth|all)
        src=$build/designs/ring
        if [[ ! -d $src/rtl ]]; then src=$build/physical/ring; fi
        (cd "$src"; sha256sum --quiet -c sources.sha)
        while read -r file; do
            if [[ -f $build/physical/ring/$file ]]; then cmp "$src/$file" "$build/physical/ring/$file"; fi
            if [[ -f $build/designs/pack/$file ]]; then cmp "$src/$file" "$build/designs/pack/$file"; fi
        done < standalone/sources.f
        mkdir -p "$build/physical"
        mkdir "$work"
        mkdir -p "$work/rtl/shared/multiplier"
        cp standalone/sources.f "$work/rtl/"
        while read -r file; do cp "$src/$file" "$work/$file"; done < standalone/sources.f
        cp physical/clock.xdc standalone/build.tcl standalone/guide "$work/"
        echo hqc_six_product >"$work/top"
        (cd "$work"; { printf '%s\n' build.tcl top clock.xdc rtl/sources.f guide; cat rtl/sources.f; } | xargs sha256sum >sources.sha)
        phase synth SYNTH
        if [[ $step == synth ]]; then exit 0; fi ;;
    route|speed) ;;
    *) echo 'usage: bash standalone/run.sh [all|synth|route|speed]' >&2; exit 2 ;;
esac
if [[ $step != speed ]]; then
    test -s "$work/synth.dcp"
    test ! -e "$work/routed.dcp"
    phase route ROUTE
fi
test -s "$work/routed.dcp"
test ! -e "$work/speed.dcp"
phase speed SPEED
