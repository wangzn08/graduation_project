#!/usr/bin/env bash
# 第 36 轮。同一份六库双路环乘，唯一改动为布局引导周期 3.350 ns。
set -euo pipefail
cd "$(dirname "$0")/.."
base=$(cd ../../../.. && pwd)
build=$base/build/reuse/thirtysixth
step=${1:-all}
work=$build/physical/solo2
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
phase() (
    source "$base/experiments/performance/vivado_lock.sh"
    cd "$work"
    sha256sum --quiet -c sources.sha
    cmp <(grep -v '  guide$' sources.sha) <(grep -v '  guide$' ../solo/sources.sha)
    date
    "$VIVADO_HOME/bin/vivado" -mode batch -source build.tcl -tclargs "$1" "$(cat top)" >"$1.log" 2>&1 || {
        tail -20 "$1.log"
        exit 1
    }
    grep "^ZERO_DSP_CONFIRMED" "$1.log"
    grep "^$2_COMPLETE" "$1.log"
    sha256sum --quiet -c sources.sha
    cmp <(grep -v '  guide$' sources.sha) <(grep -v '  guide$' ../solo/sources.sha)
    date
)
case "$step" in
    synth|all)
        src=$build/physical/solo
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
        cmp standalone/build.tcl "$src/build.tcl"
        cmp physical/clock.xdc "$src/clock.xdc"
        cmp standalone/sources.f "$src/rtl/sources.f"
        cp "$src/clock.xdc" "$src/build.tcl" "$work/"
        cp standalone/guide2 "$work/guide"
        echo hqc_six_product >"$work/top"
        (cd "$work"; { printf '%s\n' build.tcl top clock.xdc rtl/sources.f guide; cat rtl/sources.f; } | xargs sha256sum >sources.sha)
        phase synth SYNTH
        if [[ $step == synth ]]; then exit 0; fi ;;
    route|speed) ;;
    *) echo 'usage: bash standalone/run2.sh [all|synth|route|speed]' >&2; exit 2 ;;
esac
if [[ $step != speed ]]; then
    test -s "$work/synth.dcp"
    test ! -e "$work/routed.dcp"
    phase route ROUTE
fi
test -s "$work/routed.dcp"
test ! -e "$work/speed.dcp"
phase speed SPEED
