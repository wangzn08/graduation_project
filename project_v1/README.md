# HQC-128 Fast RTL / Vivado 工程

本目录是面向 `xc7a200tfbg484-3` 的 Vivado 2022.2 工程。生产顶层为
`hqc_kem_top`，固定使用 HQC-128、`P=2`、128-bit 稠密多项式字和八路稀疏
索引。算法结果只以本仓库当前官方 C 实现生成的向量为准；`project_v2` 不在
生产 filelist 中。

> `project_v1.xpr` 是受版本管理的工程壳，不是生产 source set 的真值来源。不要在
> 未刷新时直接双击打开它。批处理综合必须使用 `scripts/run_vivado.ps1`；需要 GUI
> 时先执行 `scripts/run_vivado.ps1 -SetupOnly -Top hqc_kem_top`，再打开 `.xpr`。
> setup 会重建 source set，随后 provenance guard 会核对 setup 脚本 SHA、顶层和
> 18 个 fast RTL 文件。Vivado 造成的 `.xpr` 改动属于生成状态，不提交到 Git。

## 当前架构

- `hqc_kem_top` 是端口兼容 wrapper，内部只实例化一个 `hqc_kem_fast_core`。
- keygen、encaps、decaps 分时复用一套 Sponge、sampler、稀疏乘法器和 codec。
- 稠密向量按 `139 x 128-bit` 存入 simple-dual-port BRAM，不存在环宽平面总线。
- 乘法操作数只准备一份连续 `A || A`，按 `ext_addr mod 8` 分布到八个固定 BRAM bank；
  不再复制多端口镜像，也不使用任意 bank 到 lane 的 128-bit 动态交叉 MUX。
- L=8 token 只向相邻固定 bank 流水转发；每个 bank 独占一份局部部分和 BRAM，
  最终以固定八路 XOR 归并到结果 RAM。
- decaps 把收到的 `u`、`v` 分别保存在只读生命周期的 SLOT2/SLOT3；乘法仅使用
  `u` 尾字的低 5 bit，H_J 和 FO compare 使用收到的完整尾字节。
- H_J 按 561 个 64-bit beat 从寄存器和 BRAM 流式生成，不构造 4,482-byte 总线。
- re-encryption commit 时通过独立 compare 请求读取不同 slot；同 slot 的
  sequencer/compare 请求会被拒绝。该地址仲裁仍只驱动每个物理 RAM 的一个读口。
- 综合设置 `MAX_DSP=0`，当前网表 `DSP48_COUNT=0`。

## 接口与数据流

输入在时钟上升沿 `valid && ready` 时被接受，字节按低字节优先放在
`data[63:0]` 中。

公钥向量 `s` 使用 `key_data/key_valid/key_ready/key_last` 输入，共 2,209 bytes、
277 个 beat；最后一个 beat 仅 `key_data[7:0]` 有效并拉高 `key_last`。

标准密文 `cKEM = u || v || salt` 使用
`ct_data/ct_valid/ct_ready/ct_last` 输入：

| 字段 | 字节数 | 密文字节范围 |
| --- | ---: | ---: |
| `u` | 2,209 | 0..2,208 |
| `v` | 2,208 | 2,209..4,416 |
| `salt` | 16 | 4,417..4,432 |

总长度为 4,433 bytes、555 个 beat；最后一个 beat 仅 `ct_data[7:0]` 有效并拉高
`ct_last`。完整对象才会设置 loaded flag，`start` 消费该 flag。空闲且没有可接受
的 `start` 时，ciphertext 流优先于 key 流。

## 生产 RTL 文件

| 文件 | 作用 |
| --- | --- |
| `src/rtl/common/hqc_kem_pkg.sv` | HQC-128 常数、KEM mode、slot 和 owner 类型 |
| `src/rtl/hash/hqc_keccak_round.sv` | Keccak-f[1600] 单轮组合函数 |
| `src/rtl/hash/hqc_sponge_fast.sv` | 共享 SHA3-256/SHA3-512/SHAKE256 流式 Sponge |
| `src/rtl/sampler/hqc_sampler_fast.sv` | SUPPORT1/SUPPORT2 采样、连续随机流和索引 RAM |
| `src/rtl/mem/hqc_vec128_bram.sv` | `139 x 128-bit` 同步 simple-dual-port BRAM 模板 |
| `src/rtl/mem/hqc_mul_operand_banked8.sv` | 单份连续 `A || A` 的八 bank 固定端口乘法缓存 |
| `src/rtl/mem/hqc_mul_idx_store8.sv` | 八个 residue bank 的稀疏索引组存储 |
| `src/rtl/mem/hqc_kem_mem128.sv` | 七个生命周期 slot、单份乘法缓存和读口 owner 仲裁 |
| `src/rtl/core/hqc_sparse_mul_b128_l8.sv` | 八 token 邻接转发、八局部 BRAM 部分和的稀疏乘法器 |
| `src/rtl/core/gf256_mul.sv` | Reed-Solomon 使用的 GF(256) 乘法 |
| `src/rtl/core/gf256_inv.sv` | Reed-Solomon 使用的 GF(256) 求逆 |
| `src/rtl/codec/hqc_rs_fast.sv` | 当前 HQC-128 常数的 Reed-Solomon 编解码 |
| `src/rtl/codec/hqc_rm_fast.sv` | 重复 Reed-Muller 编解码 |
| `src/rtl/codec/hqc_codec_fast.sv` | 128-bit 流式 RS/RM 组合 codec |
| `src/rtl/top/hqc_hash_msg_stream.sv` | 小 descriptor 驱动的窄 Hash 消息源 |
| `src/rtl/top/hqc_kem_seq_fast.sv` | 三流程调度、ct 拆包、H_J、FO compare 和资源 owner |
| `src/rtl/top/hqc_kem_fast_core.sv` | 一套共享 datapath 的 fast KEM core |
| `src/rtl/top/hqc_kem_top.sv` | 保持既有端口和参数的生产 wrapper |

旧 RTL 仍保留在源码树中供历史比较，但不进入
`scripts/setup_project.tcl` 或 `sim/modelsim_filelist_kem_project.f`。

## 仿真

```powershell
# 单组完整 P=2 KEM；每次重生成官方 C case_00，并强制 valid/reject serialized-ct
.\scripts\run_modelsim_project.ps1 -PVal 2

# 10 组完整 keygen/encaps/decaps/FO-reject
.\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2

# decaps 专项：H_J 每 beat、ct 边界、不可变 bank、冲突和 owner gating
.\scripts\run_modelsim_kem_fast_decaps.ps1

# Task12 叶子回归
.\scripts\run_modelsim_keccak_fast.ps1
.\scripts\run_modelsim_sponge_fast.ps1
.\scripts\run_modelsim_sampler_fast.ps1
.\scripts\run_modelsim_kem_mem128.ps1
.\scripts\run_modelsim_mul_operand_banked8.ps1
.\scripts\run_modelsim_mul_idx_store8.ps1
.\scripts\run_modelsim_sparse_mul_b128_l8.ps1
.\scripts\run_modelsim_rm_fast.ps1
.\scripts\run_modelsim_codec_fast.ps1
```

`run_modelsim_project.ps1` 只有在 testbench 日志确认绝对 `VEC_DIR`、
`RUN_REJECT=1`、`USE_SERIALIZED_CT=1` 和刚生成的 `KGS0` 后才接受结果，避免把
`clean_rtl/tb/vectors` 的默认向量日志误作正式回归。

10 组 FO-reject 不是重复翻转同一个 U bit。生成器固定覆盖 U body、V body、U 尾部
有效 bit、U 尾部未使用 bit 5/7、V 末字节、U/V 两侧边界、V/salt 边界的 salt[0]
以及 salt[15]。每组的 byte offset 和 mask 写入 `reject_mutation.txt`；专项 testbench
还会逐字证明合法/拒绝密文仅存在该指定差异。拒绝密钥始终由官方
`crypto_kem_dec` 计算。

当前 10 组完整回归的最大周期数：

| 流程 | 最大周期 |
| --- | ---: |
| keygen | 4,925 |
| encaps | 8,876 |
| decaps valid | 15,129 |
| decaps FO reject | 15,129 |

稀疏乘法器现为 L=8、128-bit 稠密字宽。八个索引按 residue bank 成组读取，token
通过固定邻接路径访问单份 `A || A` bank；局部 read-modify-write 只访问本 bank，
不存在源操作数多端口复制或 8x8 的 128-bit 动态交换网络。模块级 120 组回归中，
weight-66 最大 1,484 周期，weight-75 最大 1,633 周期；此前 L=4 分别为 2,421 和
2,705 周期。操作数准备由约 141 周期增加到不超过 285 周期，但完整 KEM 周期仍下降。

封装和解封装重加密阶段现在会在逐字清零 `e`/`r1` 向量 BRAM 的同时运行
SUPPORT2 采样器。散射只有在清零和采样都完成后才开始，因此输出顺序和随机流消费
不变，每个流程减少 278 周期。向量内存将 slot 写请求预先解码并寄存为 7-bit
one-hot write enable，切断了状态解码到 BRAM `ENARDEN` 的长组合路径。

## Vivado 综合

```powershell
# 仅刷新生成工程供 GUI 打开，并验证 fast source provenance；不要直接打开旧 .xpr
.\scripts\run_vivado.ps1 -SetupOnly -Top hqc_kem_top

# 150 MHz、P=2、生产 hqc_kem_top，仅综合和报告
.\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_top

# 完整综合、布局布线和 post-route physical optimization
.\scripts\run_vivado.ps1 -Top hqc_kem_top

# 仅对最近一次 impl_1 checkpoint 做条件式 post-route 时序恢复和门禁
.\scripts\run_vivado.ps1 -RecoverOnly -Top hqc_kem_top

# 单独复核最近一次 setup 生成的 source manifest
.\scripts\check_vivado_source_provenance.ps1 -ExpectedTop hqc_kem_top
```

2026-07-23 的最终 post-route physical optimization 结果：

| 资源/时序 | 结果 |
| --- | ---: |
| Slice LUT | 39,680 |
| Slice Registers | 19,855 |
| RAMB36E1 | 52 |
| RAMB18E1 | 14 |
| BRAM tile | 59.0 |
| DSP48E1 | 0 |
| 150 MHz post-route WNS | +0.001 ns |
| 150 MHz post-route TNS | 0.000 ns |
| Setup failing endpoints | 0 |
| 150 MHz post-route WHS | +0.075 ns |
| Hold failing endpoints | 0 |

150 MHz 内部时序经 route physical optimization 闭合，WNS 为 1 ps；裕量很小，
后续任何 RTL 或实现策略变更都必须重新运行完整门禁。L=8 以额外局部部分和 BRAM
换取吞吐，最终为 52 个 RAMB36E1、14 个 RAMB18E1，且 DSP48E1 为 0。工程仍没有
LOC、IOSTANDARD 或 I/O delay，因此该结果不构成板级 I/O 时序签核。

## 报告位置

- `reports/modelsim/simulation.log`：带向量来源标记的单组完整回归。
- `reports/modelsim/multikem_summary.txt`：10 组官方 C KEM 回归汇总。
- `reports/modelsim/kem_fast_decaps_simulation.log`：decaps 专项回归。
- `reports/post_synth_utilization.rpt`：总资源。
- `reports/post_synth_hierarchy.rpt`：层次资源。
- `reports/post_synth_ram.rpt`：RAM 类型、端口和 primitive 映射。
- `reports/post_synth_timing.rpt`：150 MHz post-synth 时序。
- `reports/post_route_physopt_timing.rpt`：最终 150 MHz 布线后时序。
- `reports/post_route_physopt_utilization.rpt`：最终布线后资源。
- `reports/l8_sparse_mul_gate.txt`：L=8 OOC 单份操作数、bank 数和 primitive 门禁。
- `reports/l8_sparse_mul_ram.rpt`：L=8 OOC RAM 推断与映射明细。
- `reports/timing_gate.txt`：WNS、时钟周期和失败端点门禁。
- `reports/drc_gate.txt`：阻断级 DRC 和允许的已知 warning 规则。
- `reports/resource_gate.txt`：DSP/BRAM primitive 门禁和层次清单。
- `reports/source_provenance_manifest.txt`：本次综合的精确生产 source manifest。
