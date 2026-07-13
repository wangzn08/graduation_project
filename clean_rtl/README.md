# HQC RTL 工程

这是整理后的 HQC-1 RTL、C 黄金模型和 ModelSim 仿真工程。正式的芯片集成入口是
`rtl/top/hqc_kem_top.sv`；它在同一个控制器中完成 keygen、encaps、decaps，并复用
Keccak、稀疏乘法、编码器和向量存储等主要资源。

## 目录

```text
rtl/                    RTL 源码
  top/hqc_kem_top.sv    正式 KEM 集成顶层
  common/               参数包
  core/                 GF(2) 稀疏乘法、MACC、移位等基础数据通路
  hash/                 Keccak、SHA3、SHAKE/XOF
  sampler/              固定重量采样器
  codec/                RS/RM 编解码、PKE、FO 选择
  mem/                  统一顶层的共享向量存储
  legacy/               历史单流程 wrapper，仅供定位问题
tb/                     SystemVerilog testbench
tb/vectors/             testbench 读取的 .mem 黄金向量
golden/hqc_c_ref/       HQC-1 C 算法黄金模型
tools/gen_vectors/      从 C 模型生成 .mem 向量的脚本和源码
sim/                    ModelSim 文件列表与运行脚本
```

## 集成顶层

芯片中只实例化：

```text
rtl/top/hqc_kem_top.sv
```

通过 `mode` 选择三条流程：

| `mode` | 功能 | 主要输入 | 主要输出 |
| --- | --- | --- | --- |
| `KEYGEN` | 生成密钥对 | `seed` | `seed_ek`、`seed_dk`、共享存储中的 `s` |
| `ENCAPS` | 封装 | `seed_ek`、`m`、`salt`、预载入的 `s` | `u`、`v`、`K` |
| `DECAPS` | 解封装 | 密钥材料、`u`、`v`、`salt`、预载入的 `s` | `K` |

宽向量 `s/u/v` 使用顶层的流式读写端口进入或读出共享存储，避免在顶层接口上长期
复制大位宽寄存器。

`rtl/legacy/` 下的 `hqc_keygen.sv`、`hqc_encaps.sv`、`hqc_decaps.sv` 是旧的独立
wrapper，不应在最终芯片中同时实例化。

## C 黄金模型与向量

`golden/hqc_c_ref/` 是 HQC-1 的 C 参考实现，包含 `crypto_kem_keypair`、
`crypto_kem_enc` 和 `crypto_kem_dec`。它不参与 ModelSim 编译，而是用于产生和审查
RTL 所需的 `.mem` 黄金向量。

生成统一 KEM 向量并立即回归：

```powershell
cd E:\code\hqc_vivado\clean_rtl
.\tools\gen_vectors\generate_vectors.ps1 -Target kem -RunModelSim
```

生成全部模块级向量：

```powershell
.\tools\gen_vectors\generate_vectors.ps1 -Target all
```

生成器需要系统可找到 `gcc`。构建产生的临时可执行文件放在被忽略的
`tools/gen_vectors/build/`，成功后默认删除。

`kgs.mem` 专用于统一 KEM keygen；独立 PKE keygen 使用 `kgs_pke.mem`，两者不会再
互相覆盖。更多生成器目标见 `tools/gen_vectors/README.md`。

## ModelSim 仿真

运行脚本固定使用：

```text
ModelSim: E:\modelsim\win64
License : E:\modelsim\LICENSE.TXT
```

脚本会设置 `LM_LICENSE_FILE` 和 `MGLS_LICENSE_FILE`。常用命令：

```powershell
cd E:\code\hqc_vivado\clean_rtl
.\sim\run_modelsim.ps1 -Target kem -PVal 2
.\sim\run_modelsim.ps1 -Target sparse_mul
.\sim\run_modelsim.ps1 -Target pke_keygen -PVal 2
```

仿真日志写入 `logs/`。通过标志为：

```text
SIM RESULT: ALL TESTS PASSED
```

## 当前验证状态

已验证 C 自动生成的统一 KEM 向量可驱动 `hqc_kem_top` 完成 keygen、encaps、decaps，
三阶段均通过 ModelSim 回归。

历史独立 wrapper 中仍有待处理项：`hqc_decaps` 单独仿真会出现未知值；
`hqc_sparse_mul_p` 的 `mulp` 单独仿真与 C 黄金结果不一致。它们不影响已通过的统一
`hqc_kem_top` 集成回归，但不应被当作通过项。

## 不包含的内容

本目录不包含综合工程、综合网表、时序/面积报告、旧 VCS 环境、C 编译产物或 macOS
元数据文件。工程清单见 `MANIFEST.txt`。

每个代码文件的职责见 `CODE_INDEX.md`。
