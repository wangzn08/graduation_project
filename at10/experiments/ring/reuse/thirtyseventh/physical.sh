#!/usr/bin/env bash
# 第 37 轮。复用 R36 的独立实现约束和三次禁用 DSP 检查，候选仅替换同名 RTL。
set -euo pipefail
cd "$(dirname "$0")"
base=$(cd ../../../.. && pwd)
prev=$PWD/../thirtysixth
build=$base/build/reuse/thirtyseventh
tag=${1:?candidate name}
step=${2:-all}
[[ "$tag" =~ ^[a-z0-9_]+$ && -d candidates/"$tag"/rtl ]]
work=$build/physical/"$tag"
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
    freeze|synth|all)
        mkdir -p "$build/physical"
        mkdir "$work"
        mkdir -p "$work/rtl/shared/multiplier"
        cp "$prev/standalone/sources.f" "$work/rtl/"
        while read -r file; do
            src="$prev/$file"
            if [[ -f candidates/"$tag"/"$file" ]]; then src=candidates/"$tag"/"$file"; fi
            cp "$src" "$work/$file"
        done < "$work/rtl/sources.f"
        cp "$prev/physical/clock.xdc" "$prev/standalone/build.tcl" "$work/"
        cp "$prev/standalone/guide2" "$work/guide"
        echo hqc_six_product >"$work/top"
        (cd "$work"; { printf '%s\n' build.tcl top clock.xdc rtl/sources.f guide; cat rtl/sources.f; } | xargs sha256sum >sources.sha)
        if [[ $step == freeze ]]; then exit 0; fi
        phase synth SYNTH
        if [[ $step == synth ]]; then exit 0; fi ;;
    resume) phase synth SYNTH; exit 0 ;;
    route|speed) ;;
    *) echo 'usage: bash physical.sh candidate [all|freeze|synth|resume|route|speed]' >&2; exit 2 ;;
esac
if [[ $step != speed ]]; then
    test -s "$work/synth.dcp"
    test ! -e "$work/routed.dcp"
    phase route ROUTE
fi
test -s "$work/routed.dcp"
test ! -e "$work/speed.dcp"
phase speed SPEED
