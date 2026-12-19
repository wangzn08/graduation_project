#!/usr/bin/env bash
# 第三十四轮。独立冻结源码，按全工程约定串行排队。
set -euo pipefail
cd "$(dirname "$0")/.."
here=$PWD
base=$(cd ../../../.. && pwd)
build=$base/build/reuse/thirtyfourth
tag=$1
step=${2:-all}
work=$build/physical/$tag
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
    grep "^$2_COMPLETE" "$1.log"
    sha256sum --quiet -c sources.sha
    date
)
case "$step" in
    synth|all)
        mkdir -p "$build/physical"
        mkdir "$work"
        cp -a "$build/designs/$tag/rtl" "$work/"
        cp physical/{clock.xdc,build.tcl} "$work/"
        if [[ -f variants/$tag/guide ]]; then cp "variants/$tag/guide" "$work/"; fi
        if grep -q 'hqc_tri_kem' "$work/rtl/sources.f"; then
            echo hqc_tri_kem >"$work/top"
        elif grep -q "hqc_tri_decode.sv" "$work/rtl/sources.f"; then
            echo hqc_tri_decode >"$work/top"
        else
            echo hqc_six_product >"$work/top"
        fi
        (cd "$work"; { printf '%s\n' build.tcl top clock.xdc rtl/sources.f; if [[ -f guide ]]; then echo guide; fi; cat rtl/sources.f; } | xargs sha256sum >sources.sha)
        phase synth SYNTH
        if [[ $step == synth ]]; then exit 0; fi ;;
    route|speed) ;;
    *) exit 2 ;;
esac
if [[ $step != speed ]]; then
    test -s "$work/synth.dcp"
    test ! -e "$work/routed.dcp"
    phase route ROUTE
fi
test -s "$work/routed.dcp"
test ! -e "$work/speed.dcp"
phase speed SPEED
