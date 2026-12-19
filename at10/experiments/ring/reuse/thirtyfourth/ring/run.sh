#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
here=$PWD
base=$(cd ../../../.. && pwd)
work=$base/build/reuse/thirtyfourth/ring/$1
mkdir -p "$(dirname "$work")"
mkdir "$work"
cd "$work"
cp "$here"/ring/{test.py,tb_six.sv,sources.f} .
while read -r file; do mkdir -p "$(dirname "$file")"; cp "${3:-$here}/$file" "$file"; done <sources.f
sha256sum $(cat sources.f) tb_six.sv test.py > sources.sha
python3 -B test.py "${2:-9}"
lib=$VIVADO_HOME/data/verilog/src
vcs -full64 -timescale=1ns/1ps -sverilog -f sources.f tb_six.sv "$lib/glbl.v" "$lib"/unisims/{LUT6_2,CARRY4}.v -top tb_six -top glbl -o simv >compile.log 2>&1 || { tail -35 compile.log; exit 1; }
./simv >sim.log 2>&1 || { tail -15 sim.log; exit 1; }
grep -E '^(RING|PASS)' sim.log
grep -q '^PASS ' sim.log
