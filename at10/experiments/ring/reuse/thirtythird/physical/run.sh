#!/usr/bin/env bash
# 单独实现三档整机。只在独立构建目录中写入，每个阶段单独排队。
set -euo pipefail
cd "$(dirname "$0")/.."
here=$PWD
base=$(cd ../../../.. && pwd)
case "${2:-base}" in
    base) work=$base/build/reuse/thirtythird/physical ;;
    parallel) work=$base/build/reuse/thirtythird/parallel ;;
    *) exit 2 ;;
esac
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
phase() (
    source "$base/experiments/performance/vivado_lock.sh"
    cd "$work"
    sha256sum --quiet -c sources.sha
    date
    "$VIVADO_HOME/bin/vivado" -mode batch -source "$here/physical/build.tcl" -tclargs "$1" >"$1.log" 2>&1 || {
        tail -10 "$1.log"
        exit 1
    }
    grep "^$2_COMPLETE" "$1.log"
    sha256sum --quiet -c sources.sha
    date
)
case "${1:-all}" in
    synth|all)
        mkdir "$work"
        cp -a rtl "$work/"
        if [[ ${2:-base} == parallel ]]; then
            src=rtl/kem/hqc_tri_kem.sv
            sed "s|^overlap/$src$|$src|" overlap/rtl/sources.f | cmp - rtl/sources.f
            cp "overlap/$src" "$work/$src"
        fi
        cp physical/clock.xdc "$work/"
        (cd "$work"; { printf '%s\n' clock.xdc rtl/sources.f; cat rtl/sources.f; } | xargs sha256sum >sources.sha)
        phase synth SYNTH
        if [[ ${1:-all} == synth ]]; then exit 0; fi ;;
    route|speed) ;;
    *) exit 2 ;;
esac
if [[ ${1:-all} != speed ]]; then
    test -s "$work/synth.dcp"
    test ! -e "$work/routed.dcp"
    phase route ROUTE
fi
test -s "$work/routed.dcp"
test ! -e "$work/speed.dcp"
phase speed SPEED
