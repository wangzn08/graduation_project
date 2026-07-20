# HQC-128 Vivado RTL 工程

本目录是 HQC-128 的独立 Vivado 2022.2 工程。正式综合顶层为
`hqc_kem_top`，参数固定 `P=2`，目标器件为 `xc7a200tfbg484-3`。
算法结果以 C 黄金模型生成的向量为准，`project_v2` 只提供架构参考。

## 当前架构

- 一个顶层依次执行 keygen、encaps、decaps，外部 `start/busy/done` 协议不变。
- Keccak 状态保存在两个 25x64-bit BRAM 中，通过窄地址接口执行轮函数。
- sampler、稀疏乘法器和 scatter 共享一个三 bank 索引 BRAM，不再传递宽索引总线。
- 原始 decaps ciphertext 保存在只读生命周期 bank 中，解密、FO 比较和 Hash-J
  都通过窄 BRAM 端口访问，不再构造 35,904-bit Hash-J 消息。
- 公钥向量 `s` 和序列化密文通过 64-bit ready/valid 流装入 BRAM；顶层不再
  暴露 17k-bit `u_in/v_in` 或内部 bank 写接口。
- 所有乘法路径禁止 DSP，当前综合网表中 `DSP48_COUNT=0`。

## 输入流协议

输入传输在时钟上升沿的 `valid && ready` 时发生，数据按小端字节顺序放在
`data[63:0]` 中。输入流只在 `busy=0` 时接收；如果 key 和 ciphertext 同时有效，
ciphertext 优先。

### 公钥向量流

ENCAPS 和 DECAPS 启动前，通过 `key_data/key_valid/key_ready/key_last` 写入公钥
中的 2,209-byte 向量 `s`。共传输 277 个 64-bit beat，beat 276 只使用低字节并
同时拉高 `key_last`。数据顺序写入 `BANK_S`。

### 密文流

DECAPS 启动前，通过 `ct_data/ct_valid/ct_ready/ct_last` 输入完整的标准序列：

| 字段 | 字节数 | 密文字节范围 |
| --- | ---: | ---: |
| `u` | 2,209 | 0..2,208 |
| `v` | 2,208 | 2,209..4,416 |
| `salt` | 16 | 4,417..4,432 |

`cKEM = u || v || salt` 总计 4,433 bytes、555 个 64-bit beat；beat 554 只使用
`ct_data[7:0]` 并拉高 `ct_last`。内部解析器处理 `u/v` 间的非 64-bit 对齐，
将 `u/v` 分别写入 `BANK_ORIG_U/V`，并锁存 salt。

KEYGEN 不需要预装。ENCAPS 在完整 key stream 后启动；DECAPS 在完整 key 和
ciphertext stream 后启动。最后一个 beat 被接受后的下一周期，继续使用原有
`mode/start/busy/done` 握手。长度或 `last` 位置不正确的数据不会被标记为可启动。

## 生产 RTL 文件

### 顶层与公共定义

- `src/rtl/top/hqc_kem_top.sv`：统一 KEM 顶层、三流程调度、资源仲裁和 Hash 消息流。
- `src/rtl/common/hqc_kem_pkg.sv`：KEM 模式、操作码和公共参数定义。
- `src/rtl/common/hqc_pkg.sv`：基础 HQC 类型和参数定义。

### Hash 与 Keccak

- `src/rtl/hash/hqc_sponge.sv`：SHA3/SHAKE absorb、padding、permutation 和 squeeze 控制。
- `src/rtl/hash/hqc_keccak_stream_core.sv`：窄接口、低面积 Keccak-f[1600] 轮函数。
- `src/rtl/hash/hqc_keccak_lane_ram.sv`：Keccak 25x64-bit 同步状态 RAM。

### 采样与稀疏乘法

- `src/rtl/sampler/hqc_sampler_idx.sv`：SUPPORT1/SUPPORT2 采样调度和共享索引 RAM 仲裁。
- `src/rtl/sampler/hqc_sample2_core.sv`：拒绝采样、Barrett 约减和 BRAM 串行去重。
- `src/rtl/sampler/hqc_sample3_core.sv`：SUPPORT2 采样、串行乘法和逆序重复修正。
- `src/rtl/sampler/hqc_idx_store.sv`：三个 75x15-bit 逻辑 bank 的同步 BRAM。
- `src/rtl/core/hqc_sparse_mul_p.sv`：P=2 稀疏乘稠密多项式乘法控制器。
- `src/rtl/core/hqc_macc_stage.sv`：双 lane 移位异或累加数据通路。
- `src/rtl/core/hqc_funnel_shifter.sv`：多项式字间移位拼接。

### 向量存储与编解码

- `src/rtl/mem/hqc_kem_mem.sv`：KEM 命名向量 bank、乘法 accumulator 和端口仲裁。
- `src/rtl/mem/hqc_bram_sdpram.sv`：Vivado XPM simple-dual-port BRAM 封装。
- `src/rtl/codec/hqc_code_encode.sv`：RS/RM 串接编码顶层。
- `src/rtl/codec/hqc_code_decode.sv`：RS/RM 串接解码顶层。
- `src/rtl/codec/reed_solomon_encode.sv`：Reed-Solomon 编码。
- `src/rtl/codec/reed_solomon_decode.sv`：Reed-Solomon 解码。
- `src/rtl/codec/reed_muller_encode.sv`：Reed-Muller 编码。
- `src/rtl/codec/reed_muller_decode.sv`：Reed-Muller 解码。
- `src/rtl/codec/gf256_mul.sv`：GF(256) 乘法。
- `src/rtl/codec/gf256_inv.sv`：GF(256) 求逆。

`src/rtl/legacy` 和未进入 `hqc_kem_top` 层次的旧 PKE/Keccak/sampler 文件仅作参考，
不属于 Arch2 正式生产路径。

## 运行命令

```powershell
cd E:\code\hqc_vivado\project_v1

# ModelSim 完整 KEM 回归
.\scripts\run_modelsim_project.ps1 -PVal 2

# 重新编译 C 参考模型，生成并验证 10 组 KEM + FO reject 向量
.\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2

# 独立模块测试
.\scripts\run_modelsim_keccak_stream.ps1
.\scripts\run_modelsim_idx_store.ps1

# 10 MHz 综合、布局布线和报告
.\scripts\run_vivado.ps1

# 结构与面积门禁；周期只记录，不作为当前面积阶段门禁
.\scripts\check_arch2_structure.ps1
.\scripts\check_optimization_gate.ps1 -IgnoreCycles `
    -RequireStrictLutReduction -MaxLut 12000

# 对当前 routed checkpoint 重新施加 20 ns 时钟并评估 50 MHz
.\scripts\report_50mhz.ps1
```

## 当前结果

| 项目 | 结果 |
| --- | ---: |
| Post-synth Slice LUT | 9,848 |
| Post-route Slice LUT | 9,681 |
| `u_mem` post-synth LUT | 626 |
| Slice Registers | 8,936 |
| RAMB36E1 | 12 |
| RAMB18E1 | 3 |
| DSP48E1 | 0 |
| Keygen cycles | 472,165 |
| Encaps cycles | 949,650 |
| Decaps cycles | 1,807,422 |
| 10 MHz post-route WNS/TNS | +80.790 ns / 0 ns |
| 50 MHz routed-checkpoint WNS/TNS | +0.790 ns / 0 ns |

ModelSim 对 keygen 的 `seed_ek/seed_dk/s`、encaps 的 `u/v/K` 和 decaps 的
`K` 进行完整比较。项目本地的多向量回归会从当前 C 参考源码重新编译生成器，
执行 10 组不同 seed、message、salt 和 sigma，并将每组篡改密文的隐式拒绝密钥
与 `crypto_kem_dec` 逐字比较。当前 10 组共 30 个正常阶段和 10 个 FO reject
阶段全部通过。采样拒绝次数与输入相关，因此多向量 keygen/decaps 周期会小幅变化。
C 生成器调用 `hqc_c_kem_to_string()` 直接输出 4,433-byte `cKEM`；多向量测试
将这个标准序列化结果原样送入 RTL，覆盖 `u/v` 跨 64-bit 边界的内部解析路径。
testbench 还检查输入流同时有效时的仲裁、已接受启动周期的反压，以及错误 `last`
不能使截断密文进入 decaps。

### 仿真与黄金模型文件

- `tools/gen_multikem_vectors.c`：调用当前 HQC-128 C 参考实现，生成相互一致的
  keygen、encaps、有效 decaps 和单比特篡改 FO reject 向量。
- `scripts/generate_multikem_vectors.ps1`：编译 C 生成器并写出指定数量的 `.mem` 向量集。
- `scripts/run_modelsim_multikem.ps1`：RTL 只编译一次，逐组运行 KEM 与 FO reject 回归并汇总结果。
- `sim/tb_hqc_kem_area.sv`：统一 KEM testbench；`VEC_DIR` 选择向量目录，
  `RUN_REJECT` 控制是否追加隐式拒绝测试。

## 报告位置

- `reports/post_synth_utilization.rpt`：综合资源。
- `reports/post_synth_hierarchy.rpt`：综合层次资源。
- `reports/post_synth_ram.rpt`：BRAM 映射。
- `reports/post_route_utilization.rpt`：布局布线后资源。
- `reports/post_route_timing.rpt`：10 MHz 时序。
- `reports/post_route_50mhz_timing.rpt`：50 MHz 复算时序。
- `reports/post_route_drc.rpt`：布局布线后 DRC。
- `reports/optimization_gate.txt`：面积、DSP、BRAM和周期汇总。
- `reports/modelsim/multikem_summary.txt`：10 组 C 黄金向量与 FO reject 回归汇总。

## 约束边界

`constraints/hqc_kem_top.xdc` 当前使用 100 ns 时钟进行面积和布局布线基线。
工程没有开发板信息，因此没有设置 `PACKAGE_PIN`、`IOSTANDARD`、
`set_input_delay` 或 `set_output_delay`。当前50 MHz结果证明内部寄存器路径满足
20 ns，但不等同于完整板级时序签核；提供板卡、接口协议和外部时序后还需补齐
I/O约束并重新实现。

当前 post-route DRC 没有 error 或 critical warning，但保留 43 条普通 warning：
1 条缺少板级 `CFGBVS/CONFIG_VOLTAGE`，40 条是异步复位寄存器驱动 BRAM
地址/控制端的 `REQP-1839/1840` 检查，另 2 条是规则显示上限提示。后续板级签核
需要补齐配置电压，并将 BRAM 地址和控制路径上的状态寄存器改为同步复位后重新实现。
