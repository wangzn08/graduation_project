# 第 37 轮复现

在工作区根目录执行以下命令。需要本工程的第 33、34、36 轮向量和证据、第 36 轮发布包，以及 Python 3.11、VCS、Vivado 2019.1 与 Yosys。新结果仅写入第 37 轮构建区。Vivado 三阶段分别获取工程锁，等到可用内存达到 8 GiB 后执行。

~~~bash
source ./env-pair.sh
export PATH="$PWD/../tools/proof/bin:$PATH"
cd at10/experiments/ring/reuse/thirtyseventh
build=../../../../build/reuse/thirtyseventh
~~~

已有结果使用 `bash audit.sh` 复核。它会比对本地快照、日志和回执。下面的重跑命令适用于空的构建区。保留旧目录，使用新工作副本。不同构建的网表、日志散列可能变化。

## 独立环乘

[物理脚本](physical.sh) 按 [R36 清单](../thirtysixth/standalone/sources.f) 复制源文件并叠加本轮的同名文件。综合和时序复查以 5 ns 为初始约束，独立环乘布局引导为 3.350 ns。基线复用 [R36 solo2 布线](../thirtysixth/standalone/SOLO2.md)。测试边界见[独立验证](verify/README.md)。

~~~bash
set -e
python3 -B pairing/check.py
python3 -B candidates/wide/layout.py --simulate
python3 -B verify/run.py --rtl ../thirtysixth/rtl/shared/multiplier --out "$build/verify/first"
python3 -B verify/timing.py first
python3 -B verify/timing.py first --gate
for tag in single lean tdp dual wide row
do
    bash physical.sh "$tag" synth
    opts=()
    case "$tag" in single|lean|row) opts+=(--flex) ;; esac
    python3 -B verify/run.py --rtl "$build/physical/$tag/rtl/shared/multiplier" \
        --out "$build/verify/$tag" "${opts[@]}"
    python3 -B verify/timing.py "$tag"
done
for tag in lean wide row
do
    bash physical.sh "$tag" route
    python3 -B verify/timing.py "$tag" --gate
done
~~~

## 整机

[原始 RTL 冒烟](kem/README.md) 后，沿用上一轮 4.350 ns 的整机布局引导。每版均在重开检查点后复查时钟，保留至少 15 ps 的建立裕量。每个网表做[接口级功能回放](kem/GATE.md)，未反标 SDF。

~~~bash
python3 -B kem/run.py row wide lean --jobs 3
python3 -B kem/fifo.py
for tag in lean row
do
    bash kem/physical.sh "$tag"
    python3 -B kem/gate.py --netlist "$build/system/$tag/physical.v" \
        --tag "$tag" --out "$build/kem/gate-$tag"
done
~~~

完整回归分别见 [row](regression/README.md) 和 [lean](lean_check/README.md)。在主目录按下列命令生成汇总所需的默认目录。原始手写 RTL 和向量化副本分开编译，物理流程仅用原始版本。

~~~bash
python3 -B regression/prepare.py
python3 -B lean_check/model.py --out "$build/lean_check"
for tag in row lean
do
    run="$build/regression"
    if [ "$tag" = lean ]; then run="$build/lean_check"; fi
    python3 -B ../thirtyfourth/verification/run.py "$tag" --snapshot "$run/generated" \
        --build "$run" --suite full --parts 12 --jobs 8
done
python3 -B regression/review.py --record
python3 -B regression/compare.py
python3 -B regression/equivalence.py --run
python3 -B regression/reset/run.py --run
python3 -B lean_check/review_lean.py --record
~~~

## 汇总与打包

四个汇总脚本仅在目标不存在且有 `--record` 时写入，已存在的记录只核对。首次生成新记录应在独立工作副本中保留旧表的备份并让输出路径空出。

~~~bash
python3 -B compare.py --record
python3 -B system.py --record
python3 -B report.py --record
python3 -B dashboard.py --record
bash audit.sh
out=$(mktemp -d)
python3 -B package.py --tag row "$out/row.zip"
python3 -B package.py --tag lean "$out/lean.zip"
~~~

两个包都包含源文件、时钟约束和三档第 0 组冒烟脚本。解压后在包内执行 `sha256sum --quiet -c SHA256SUMS` 和 `python3 -B smoke.py --jobs 3`。无需本工程历史目录即可运行这两步。
