#!/usr/bin/env bash
# 单次隔离实验，必须在原工作区执行。默认只创建新的 memory 构建目录。
set -euo pipefail
export LC_ALL=C PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1
cd "$(dirname "$0")"
here=$PWD
base=$(cd ../../../../.. && pwd)
work=$base/build/reuse/thirtythird/memory
mkdir "$work"
cp hqc_memory_probe.sv tb_memory.sv synth.tcl clock.xdc run.sh "$work/"
cd "$work"
sha256sum hqc_memory_probe.sv tb_memory.sv synth.tcl clock.xdc run.sh >sources.txt
iverilog -g2012 -Wall -s tb_memory -o sim hqc_memory_probe.sv tb_memory.sv
vvp sim | tee simulation.txt
grep -q '^MEMORY PASS ' simulation.txt
echo "Waiting for shared Vivado lock"
(
    source "$base/experiments/performance/vivado_lock.sh"
    awk '/MemAvailable/ {print "MEM_AVAILABLE_KIB",$2; ok=($2>=8388608)} END{exit !ok}' /proc/meminfo >synth.txt
    sha256sum --quiet -c sources.txt
    "$VIVADO_HOME/bin/vivado" -mode batch -source synth.tcl >>synth.txt 2>&1
)
grep '^MEMORY_SYNTH_COMPLETE$' synth.txt
sha256sum --quiet -c sources.txt
cd "$here"
sha256sum --quiet -c "$work/sources.txt"
