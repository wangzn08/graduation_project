#!/usr/bin/env bash
# 独立目录，只读原始检查点，使用统一 Vivado 锁。
set -euo pipefail
cd "$(dirname "$0")/.."
base=$(cd ../../../.. && pwd)
dest=$base/build/reuse/thirtyfourth/physical/polish
test -s "$base/build/reuse/thirtyfourth/physical/zeta/routed.dcp"
mkdir "$dest"
cp physical/polish.tcl "$dest/"
source "$base/experiments/performance/vivado_lock.sh"
cd "$dest"
sha256sum polish.tcl ../zeta/{routed.dcp,physical.v,sources.sha} >inputs.sha
"$VIVADO_HOME/bin/vivado" -mode batch -source polish.tcl >polish.log 2>&1
sha256sum --quiet -c inputs.sha
grep '^POLISH' polish.log
grep -q '^POLISH_COMPLETE$' polish.log
