#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C PYTHONUTF8=1
src=$PWD
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
python3 -B inv.py
cat test/vectors.txt test/corners.txt > "$work/input.txt"
cd "$work"
vcs -full64 -timescale=1ns/1ps -sverilog -top tb_rs $(sed "s|^|$src/|" "$src/rtl/sources.f") "$src/tb_rs.sv" > compile.log 2>&1 || { tail -26 compile.log; exit 1; }
./simv | tee run.log
grep -q 'PASS frames=582 ' run.log
