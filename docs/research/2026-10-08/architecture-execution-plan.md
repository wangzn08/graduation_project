# HQC-128 并行组织与局部存储重构执行计划

日期：2026-10-08。依据：实验分支 `codex/hqc128-paper-beating-impl`，RTL 提交 `b029beb`。
本文件只制定执行计划；本次未修改 RTL、C 黄金模型或启动新的综合。
状态：算法/RTL 静态核对完成，S0-S7 待执行。

## 1. 目标与决策原则

目标是在单参数 HQC-128、零 DSP、128-bit 多项式存储字宽下，获得小于 20,000 Total LUT 的统一 KEM 核，并在同一功能边界下超过目标论文的实测延迟。
内部时序首先闭合 150 MHz，190 MHz 为开题挑战目标。达到频率不等于达到性能，最终使用完整操作的周期/频率计算延迟。
这些是验收目标，尚无证据保证新架构一定同时达到。

本轮的核心决策是重新分配并行度：比较稀疏索引并行与连续结果字并行，配套设计源存储、累加存储、回绕处理和局部地址控制。
保留 8x1 对照，优先验证 1x8；2x4 作为混合候选，只有端口模型证明可行才进入 RTL。这里前一个数表示索引数，后一个数表示每索引的并行 128-bit 字数。

约束：

- 冻结 `project_v1/golden/hqc_c_ref` 的官方修订 `161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d`，算法、域分离、采样顺序和序列化不变。
- 顶层继续是 `hqc_kem_top`，外部 64-bit 流接口、start/busy/done 和三种 mode 保持现有约定。
- 构建保留 generic `P=2`；新增内部参数用 `PAR_IDX`、`PAR_WORD`，不能用 P 的值推断真实并行度。
- 器件 `xc7a200tfbg484-3`，Vivado 2022.2，ModelSim 和现有 C 向量生成器。
- 单份规范化源多项式，低位交叉编址；不物化完整 A||A，不以镜像源数组换多读口。
- 大向量优先 BRAM；小缓存单独核算 LUTRAM。Total LUT 必须包含 LUTRAM。
- 当前组合实验 47 BRAM tile 作为比较基准，最终尽量不超过它；单核心探索允许记录到旧基线 61 tile 的方案，但不能仅凭省 LUT 自动推广。原 32 tile 建议作为后续压缩目标。
- 只修改隔离工作树中的 project_v1 和研究文档；project_v2、clean_rtl 源码只读。生成库逐步移到 project_v1/sim 下，避免测试目录污染。

## 2. 已核对的算法与现有实现

### 2.1 算法数据流

参数为 N=17669、omega=66、omega_r=omega_e=75；RS 为 (46,16)、可纠正 15 个符号错误，RM 为 128-bit 基码重复三次。
编码输出 46x384=17664 bit，即 138 个 128-bit 字；完整环向量为 139 字，末字只有 5 个有效 bit。两者不可混用。

| 操作 | 当前 C 运算和数据依赖 | 重构需保留的条件 |
| --- | --- | --- |
| KeyGen 核 | H_I(seed_pke) 得 seed_dk/seed_ek；同一 XOF 顺序采 y、x；独立 XOF 生成 h；s=x+h*y | y/x 共用随机流，x 起点随 y 消耗字节数改变；一遍 weight-66 乘法 |
| Encaps 核 | H(ek)；G(H(ek),m,salt) 得 K/theta；生成 h；同一 theta XOF 顺序采 r2、e、r1；u=h*r2+r1；v=Encode(m)+Truncate(s*r2+e) | 两遍 weight-75 乘法共用最终 r2；截断在环乘法之后 |
| Decaps 核 | 重生 y；m'=Decode(v+Truncate(u*y))；G 后重加密；J(H(ek),sigma,收到的密文) 得 Kbar；FO 比较后选择 K | 一遍 weight-66 加两遍 weight-75；收到的 u/v 在 H_J、FO 完成前不能覆盖 |

H_I/H_G 使用 SHA3-512，H_H/H_J 使用 SHA3-256，扩展使用 SHAKE256。
当前包括 HQC 域字节的消息长度分别为 33、65、2242、4482 bytes；H_J 顺序为 H(ek)、sigma、u、v、salt、域字节。
HQC 域字节与 FIPS-202 padding suffix 是两层不同操作，不能合并或交换。

SUPPORT1 每次读取三个小端字节，先做拒绝门限判断，再模 N、按原顺序去重；重复或超界都会影响后续随机流位置。
SUPPORT2 每组消耗 4*75=300 bytes，先生成 a[i]=i+high32(rand[i]*(N-i))，再从后向前修正重复。
因此 r2/e 的分界可能在 64-bit beat 中间；现有 RTL 的半字 replay 和 SUPPORT1 字节偏移都属于功能行为，不能作为优化冗余删除。

C 的 `vect_mul` 使用 dense Karatsuba 再模约减。硬件可以采用稀疏算法，但必须比较环运算结果；C 的算法步骤不作为硬件周期模型。

### 2.2 当前 RTL 的真实结构

| 位置 | 核对结果 | 对计划的影响 |
| --- | --- | --- |
| hqc_kem_top / hqc_kem_fast_core | P 保留用于参数兼容；u_seq 中实际实例化 BANKS=8、B=128 乘法器；fast_core 注释仍写 l=4 | S0 修正文档/注释，报告同时记录 wrapper generic 和实际内部并行度 |
| hqc_sparse_mul_b128_l8 | 不同索引形成 token，携带 low_logical、fine、tail5 等信息在 bank 间流转；每 bank 做 funnel shift | 主要成本来自多索引数据流及其控制，窗口缩小没有取消它们 |
| WINDOW_MODE=1 | 8x32x128 小窗口，固定延迟归并到单份全局结果 | 已省 14 tile，但乘法 Total LUT 仍约 13.6k；作为实验对照保留 |
| hqc_vec128_interleaved8 | bank=word[2:0]，row=slot*18+(word>>3)，七个 slot；每 bank 128-bit TDP XPM | BRAM 已正确实现；32 RAMB36 是宽端口/分 bank 成本，不能归因于推断失败 |
| hqc_kem_mem128 | OWN_MUL 独占乘法请求；scalar、aux、mul 依 owner 仲裁 | 当前不能直接并行启动乘法与 scatter/hash，需端口预约和响应归属设计 |
| hqc_kem_seq_fast | Encode 已和 r2 采样重叠；之后仍等待 e、r1 scatter 才启动第一遍乘法 | 调度收益必须扣除已有重叠，优先探索 r2 就绪后的计算与后续采样重叠 |
| hqc_rs_fast | RTL 包含 30 个 const 通路 gf256_mul 和 15 个 general 通路 gf256_mul，共享于若干状态 | 不能把实例数直接当最终乘法器面积；要独立比较常数 XOR 网络与综合现状 |
| hqc_rm_fast / hqc_codec_fast | 每轮 64 蝶形，32 候选峰值批处理；codec 按三字接收、RM 运算、下一符号串行 | 折叠蝶形会增加运算拍数，必须通过缓冲重叠/峰值融合评估完整 decoder 延迟 |
| hqc_sponge_fast | 一个完整状态的逐轮 Keccak，64-bit absorb/squeeze；一次 start 逐 lane 清状态 | 第一轮不直接换慢速 sliced 核，先测 clear、接口停顿和 permutation 的占比 |

乘法接口当前只有一路 128-bit 结果写回，新 1x8 核即使内部每拍产生八字，也不能假设现有顶层能同时接收。
实验必须包含分 bank 累加及输出 drain 的成本；若最终一字/拍导出，需要计入约 139 拍，或者证明已融合到现有最终处理流程。

### 2.3 必须统一的功能/计时边界

`tools/gen_multikem_vectors.c` 直接调用 `hqc_pke_keygen(..., seed)`，sigma 由测试输入提供。
完整 C `crypto_kem_keypair` 还包含 seed_kem 到 seed_pke/sigma 的 XOF 扩展及私钥打包；当前 core 的 KeyGen 周期没有包含这些步骤。
Encaps 的 m/salt 也是外部输入；公钥/密文先加载，随后 start 才被接受。

S0 建立三套口径：

1. core_cycles：accepted start 到 done，与现有回归直接比较。
2. transaction_cycles：首个必要输入 beat 到完整输出读取完毕，明确外部停顿策略。
3. paper_scope_cycles：补齐目标论文所含的预处理、输入输出和 key compression 范围。缺少的硬件功能用独立 benchmark wrapper 实测；未实现前留空，不凭估算宣布超越。

还有一个需审计的边界：C parsing 保留收到的 u 尾字节高位，当前 RTL 乘法按 N 有效位处理；H_J/FO 则保留原始字节。
合法输入要求中间值逐位等价；非规范密文需另外检查中间行为差异和最终拒绝 K，不能用最终 K 一致声称所有内部值一致。
当前顶层没有使用 codec 的 uncorrectable 标志参与 FO 选钥；重构不得自行增加一条与冻结 C 不一致的拒绝规则。

## 3. 基线、预算和淘汰规则

| 项目 | 同流程原基线 | b029beb 三开关组合 |
| --- | ---: | ---: |
| post-synth Total LUT | 42389 | 40843 |
| FF | 19906 | 17234 |
| BRAM tile | 61 | 47 |
| DSP | 0 | 0 |
| 相同前 10 seed：KG/ENC/DEC | 4835/8714/15021 | 4763/8367/14604 |
| 100 seed：KG/ENC/DEC | 未按该组重新统计 | 4777/8367/14608 |

组合 post-route 为 40512 LUT，150 MHz WNS=-0.806 ns、TNS=-936.407 ns，未闭合。
不能将 150 MHz 作为当前已经达到的运行频率。最差路径 age_q 到向量 BRAM 地址，数据路径 6.926 ns，布线占 85.273%。

下面是分配给新设计的目标预算，不能当作预测结果：

| 模块组 | 当前约 Total LUT | 目标预算 |
| --- | ---: | ---: |
| 乘法及其局部调度/累加 | 13643 | 6000 |
| RS/RM/codec 控制 | 10833 | 4000 |
| Sponge | 5748 | 4500 |
| Sampler | 1521 | 1000 |
| 全部其余逻辑，包括 memory/top/消息流/索引/适配器 | 9098 | 4000 |
| 合计 | 40843 | 19500 |

各项必须无重复无遗漏。不能通过把 shifter、比较器或缓存移到父层/存储层来满足子模块预算。
即使乘法和 codec 达标，其他不动仍为 26367 LUT；顶层/存储/哈希优化是两万目标的必要部分。

性能优先的探索按 Pareto 规则保存：候选在 Total LUT、BRAM、可闭合频率下的延迟之间必须有明确收益。
功能失败立即隔离；面积与延迟均劣于对照的方案停止。功能通过但局部面积门禁失败的候选只归档，不接入正式默认。
最终整机需要同时满足小于两万 LUT、零 DSP、规定时序及对齐后的论文延迟目标。

## 4. S0：冻结基线与可归因的周期剖析

输入：b029beb、当前 100 seed 向量与原始报告。输出：source_manifest.json、scope_matrix.md、phase_profile.csv、baseline_summary.json。

- 固化源码/脚本/向量 SHA、工具、器件、defines、generic、时钟、综合与实现选项。三开关组合和 production-default 分开记录。
- 将 profiler 接到实际使用的 tb_hqc_kem_area；旧专项 TB 中的计数可借鉴，必须核对当前层次。
- 对每阶段记录 begin/end、engine busy、等待源输入/下游/端口、有效 beat、空泡和重叠区间。状态桶不能代替真实 engine 利用率。
- 建立 KeyGen 一乘、Encaps 两乘、Decaps 三乘的事件记录，保证重叠时间只计一次。
- 增加连续输入/随机背压两种模式。codec 现有 378/1646 周期包含 TB 交互策略，需重新测无背压与集成后的实际值。
- 按相同测试集补齐默认配置 100 seed 的统计；已有组合 100 seed 结果可复用，只有源码/向量/统计边界变化才重跑。
- 建立可闭合的共同频率基线，例如从 100 MHz 开始做实际 P&R，然后单独测 150/190 MHz。频率改变需要新的报告，不能只用失败 WNS 反推 Fmax。

退出条件：阶段耗时能还原总周期；清楚知道 hash、采样、乘法、codec、scatter/XOR 中哪些位于关键路径；论文统计范围对齐。

## 5. S1：周期准确的并行组织和端口模型

建议新增 `project_v1/tools/explore_parallel_layout.py`，产出 `reports/arch_search/<variant>/schedule.json`、bank trace 和冲突统计。
它模拟硬件端口/流水/回写，不替代官方 C 黄金模型。

### 5.1 数学和数据映射

对稀疏索引 p，输出系数满足 C[k] ^= A[(k-p) mod N]。
输出字 j 的首位地址 t_j=(128*j-p) mod N；全部源索引落在 [0,N-1]。
不能用模 139 的字循环替代模 17669 的 bit 循环，因为 N=138*128+5。

完整枚举 p=0..17668，逐字验证首末位置、跨 128-bit 边界、跨 N 边界和末字 5 bit；与独立 bit 模型对照。
对 1x8，连续八个结果字一般需要九个相邻源字；第一次 halo 读取、跨行请求和回绕 helper 必须显式建模。
允许短小的前缀字/尾部 5-bit 缓存，容量和填充周期计入报告，不扩成完整源副本。
此前 18-20 批的枚举只按算法分段计数，未包含 bank/输出对齐、端口和流水，不能直接写成最终周期上限。

### 5.2 候选与端口约束

- 8x1：复现现有读时序与退休窗口，确认模型能解释 1462/1624 的完整乘法周期。
- 1x8：一个共享索引描述符，连续字并行，固定层数循环置换和局部细移位，各结果 bank 原位 XOR。
- 2x4：两个描述符并行。检查它们的请求落在同一源 bank 时是否超过物理端口；不能假设两组四字天然无冲突。
- 4x2 仅在前三者均不合适时补测，避免无边界扩大搜索。

分别统计 source-read、accumulator-read、accumulator-write 和 scalar/hash 请求。读改写占用两个访问，不能把它视为一个端口。
现有 memory 的 scalar A 口只有一路命令，B 口有八路 mul 命令；不能在软件模型中虚构第二组八路端口。
若需要修改命令接口，必须把地址网络、响应 tag、寄存器和 BRAM 端口实际成本作为候选的一部分。
累加 scratch 与规范化源存储分开核算，既防止三访问挤进双口 RAM，也避免隐含的源镜像。

枚举所有单索引边界；多索引采用同 bank 最坏构造、同细移位、跨 N、极端聚簇和至少 10000 组固定随机 seed。
用断言/有限状态穷举检查地址发射、响应归属、同址 RAW/WAW 和回绕，不以随机无冲突代替证明。

退出条件：只有最多两种候选进入 S2；完整计入 clear/setup/halo/flush/139-word 输出 drain 后，模型显示有机会达到现有乘法延迟且显著降低控制复杂度。
若不能达到，保留当前核心，优先转 S3/S4，避免为一个概念继续改整个顶层。

## 6. S2：独立乘法核心与存储一起验证

拟新增 `hqc_sparse_mul_word_parallel.sv`、`hqc_shift128_pipeline.sv`、`hqc_mul_bank_ctrl.sv`、专用 TB 与 ModelSim/Vivado 脚本；文件名可随实现调整，模块责任不能混在一个大 FSM 中。

建议数据流水：描述符预解码 -> bank 本地读地址寄存 -> BRAM 响应/边界拼接 -> 分级字排列/细移位 -> 结果 bank RMW -> 最终输出。
valid、地址、末字 mask、group/index tag 与数据走相同流水；busy/done 以最后写入和 drain 完成为准。
索引描述符预解码可与前一索引计算重叠；禁止在关键路径上重新引入 age_q 到全部 bank 的组合判定链。

先综合三类小单元，限定成本：

1. 128-bit funnel shift 的现有形式、共用输入选择形式、分级寄存形式；比较等吞吐率和实际 LUT，不假定语法简化必然节省。
2. 固定三层循环 bank 置换；它只实现循环排列，不实现任意全连接交换。计入层间寄存和布线。
3. source+accumulator 存储外壳；确认 8-word 写回、read-first 和 RAW 前递在 XPM 与仿真模型中一致。

大规模 RTL 只采用通过这些测量的组合。共享控制仍需处理 1024 bit/拍，不能把八份数据运算预算按一份计算。

验证与门禁：

- 独立数学模型对全部索引正确；RTL 覆盖边界、全零/全一/单 bit/随机向量、w=0/1/66/75、连续任务、流水中复位，至少沿用 1020 组乘法 C 回归。
- 测试首末地址、输出单调性、有效次数、未写 RAM 首读、组间冒险和最后有效 5 bit。
- 面积包含新增适配器、控制、累加及源接口增量；目标 <=6000 LUT。6000-7000 只作为待优化候选，超过 7000 且无突出延迟收益则停止。
- 同一工具/约束下独立 P&R 达到 150 MHz，190 MHz 做挑战测量；DSP=0，无 latch、未解析模块或多驱动。
- 记录 w66/w75 的完整延迟，对照 1462/1624；周期增加只能在更高已闭合频率和整机端口模型确实改善总延迟时接受，不能凭预估 MHz 放行。

提交后只通过实验配置接入顶层，完成同 seed KEM 回归和一次 whole-core 综合，确认收益没有转移为顶层大 MUX。

## 7. S3：算术融合与可证明的任务重叠

这一阶段依赖 S1 的端口模型，不能仅调整 FSM 顺序。
首先做独立的结果融合，再做任务重叠，两个变化分别验证、分别提交。

### 7.1 结果融合

- KeyGen：评估用 x 初始化最终累加器，再累加 h*y，省掉 ST_XOR 全向量遍历；x 的 scatter/清零并不免费，必须计入。
- Encaps：u 累加器初始化为 r1；v 累加器初始化为 Encode(m)+e，再累计 s*r2 的所需结果。
- Decaps：把最后一遍 u*y 的有效结果与 v XOR 后直接送 codec，可省掉 SLOT6 的整向量中间写回/重读。
- 截断为 17664 bit 只能作用于模 N 乘法输出，不能提前删掉稠密输入的尾部 5 bit。最后结果字是否可省算由模型证明。
- FO 在最终 u/v 生成流上比较，保留收到的原始密文供 H_J/FO 使用。
- 直接流入 codec 时必须有真实 ready/valid；先测最小弹性缓存，缓存不足则保留现有 scratch，不能丢失乘法不可暂停的输出。

### 7.2 任务重叠

目标依赖图为 h、r2 就绪后启动 h*r2，同时完成同一 theta XOF 后续的 e/r1 采样；随后复用同一乘法器计算 s*r2。
不复制第二个大乘法器。e/r1 可暂存为索引列表，延迟 scatter，以避免和乘法争用稠密存储。
如果选择预置 r1 的累加模式，则 r1 尚未就绪时不能提前启动该乘法；需要在“预置融合”与“乘法提前/后加稀疏项”之间实测选择，不能把互斥收益同时计算。

H_J 只依赖 H(ek)、sigma、收到的密文，不依赖 m'，有提前执行的数学条件；但单 Sponge 正在生成 y 或 r2/e/r1 时无法并行处理另一条 hash。
只在 Sponge 空闲且端口可预约的区间移动 H_J；不引入未经计价的第二 Sponge 或状态上下文交换。
现有 Encode/r2 重叠继续保留；RS/RM 解码与重加密之间有 m' 依赖，不能错误并行。

交付：操作 DAG、slot 生存期表、每 bank 每拍端口表、response tag 规则及仿真 trace。
退出：没有依赖/端口违规；正常和拒绝路径均正确；同一 seed 的整机关键路径实际缩短，并列出新增缓存与仲裁 LUT。

## 8. S4：RS/RM 专用共享流水

RS 与 RM 的算法固定，架构参数可搜索。128-bit 是输入输出打包单位，不要求 GF(256) 内部强行按 128-bit 运算。

RS：

- 对 RS_POLY、ALPHA_POW、ALPHA_INV_POW 的固定乘法生成明确的 GF(256) 线性 XOR 网络，先对全部 256 输入穷举等价，再与当前综合映射比较。
- 通用乘法测试 8 路、4 路，并保留 15 路对照；BM 更新/差异、Chien、错误值计算按阶段共享。
- 小系数数组选择寄存器或局部分 bank RAM，以端口需求决定，禁止把数组全部塞 BRAM 后再补大 MUX。
- 逐步对比 syndrome、sigma、根位置、错误值、校正码字、最终 message。超过纠错范围时不假定都能被 RS 标志识别，以 C 输出及最终 FO 为准。

RM：

- 先做 32 蝶形，只有端到端延迟允许才进一步测试 16 蝶形；FHT 每符号需 7x64=448 个蝶形运算，折叠后的额外周期必须进入模型。
- 双缓冲三组 128-bit 输入，把下一符号接收与当前变换重叠；最后一级变换逐项送 peak reducer。
- 保留 metric[0] 的偏置处理、有符号位宽和幅值相同时选择较小索引的规则。

门禁：codec 总计目标 <=4000 LUT；无背压/随机背压两种测试，合法/边界/不可纠正案例、RM 平局、RS 0..15 个符号错误及超界错误均覆盖。
小单元功能通过后跑完整 KEM/FO，判断解封装总延迟；不能用单个 encode 更快掩盖 decode 变慢。

## 9. S5：C 等价位图采样与支持集直送

保留已经验证的 FastRange。位图只替换查重结构，不能替换随机分布或重排 C 的抽样结果。

- SUPPORT1：位图测试 candidate 是否出现；重复则继续消费同一 XOF，接受顺序不变。
- SUPPORT2：从末项开始维护“已修正后缀”的出现集合；命中则输出 i，否则输出原 candidate，再插入最终值。利用后缀元素 >=i+1 的不变式证明替换 i 不会产生新冲突。
- 最终支持集按原数组地址写回，乘法可以改顺序计算，但黄金索引输出仍按 C 顺序比较。
- 位图清零 139 个 128-bit 字或等价实现，计算其周期/端口/位选择成本；不使用会在 epoch 回绕后失效的懒清零方案。
- 目标替代 14 份查重读副本；乘法只需 1/2 个索引入口时，重新评估 idx_store8 和中间 copy，但不能预先计为零开销。

验证包括现有 300 seed、至少 1000 seed 扩展、人工构造长重复链/拒绝门限/跨 SHAKE block、rand_bytes_used 和每个索引的精确顺序。
最终 KEM 至少 1000 seed；有限随机样本的最大周期不表述为 SUPPORT1 的理论上界。拒绝采样使整个核心不能据此宣称固定周期或侧信道安全。

## 10. S6：剩余面积收敛与存储布局

先更新整机面积和关键路径，再决定哪个子实验必要。

- Sponge：先压缩 absorb/squeeze 选择、清状态和空泡；保持 permutation 吞吐为对照。32-bit slice 仅在完整 hash 工作量证明可补偿延迟时做候选，不直接强制切换。
- 存储：逐 slot 检查生命周期和是否需乘法带宽；只有用于乘法的向量需要八 bank 高带宽访问。对按标量流读取的对象测紧凑存储，转换成本必须计入。
- 删除因融合而确实不再需要的临时向量、copy 和适配层；原始 u/v 直到最后消费者完成才可释放。
- 顶层用小描述符指定 src/dst/length/truncate/final-action，宽数据留在局部流水内。描述符化只在能减少多路选择时采用，不自动等于面积优化。
- 检查阶段重构产生的控制扇出、跨 bank 长线和 wide dynamic select；结构检查与层次 LUT 一起使用，不能仅靠搜索 `>>` 判断面积。

若剩余模块预算仍无法支持总 LUT<20000，更新设计空间结果并回到 S1/S4 的次优组合，不能靠缩小统计范围达标。

## 11. S7：集成验收和论文证据

- 统一核心 1000 seed 正常 KEM + FO reject，keygen 完整 seed_ek/seed_dk/s、encaps 完整 u/v/K、decaps K 对照 C。
- 加入多任务交替、短包/长包/last 错误、输入背压、输出停顿、复位、尾字节变异；协议行为以现有约定为准。
- codec 和乘法分别覆盖算法边界；XPM 仿真与综合 RAM 类型对齐，检查 read-first、读延迟和碰撞规则。
- 综合和 P&R 记录 Total LUT、FF、RAMB36/RAMB18、DSP、latch、关键 warning、setup/hold、未约束路径、路由完整性。
- 时序通过同时要求 WNS>=0、TNS=0、WHS>=0、THS=0、无相关未约束内部路径。复位、BRAM 异步控制单独审计；不通过加 false path 隐藏实际数据路径。
- 在 150 MHz 完成内部 P&R 验收，再测 190 MHz；板级 LOC/IOSTANDARD/I/O delay 未给出时，只报告内部时序，不生成 bitstream。
- 论文比较使用同一算法版本、合法/拒绝范围、key compression、输入输出边界、SHAKE 是否包含及 DSP 条件；模块资源和全 KEM 资源分列。
- 消融顺序：当前 8x1 -> 新并行组织 -> 融合 -> 重叠调度 -> codec -> bitmap -> 剩余收敛。每一步报告面积、周期、频率、完整延迟和端口成本。
- 创新主张以调度/访存证明与消融证据为依据；1x8、分级 shifter、bitmap 本身均不宣称首次提出。

## 12. 执行组织、文件与时间安排

每个候选配置有独立文件清单、仿真库、向量目录、report 目录和源 SHA；禁止多个运行覆盖同一套报告。
内部配置固定为少量可枚举 profile，不能堆积相互组合但未经验证的开关。
基线源码保持可重现。失败候选只在研究分支保留结论，不进入被选择的生产构建；已有用户改动和 tmp 不回退。

建议提交序列：

| 阶段 | 提交内容 | 退出产物 | 工程工作量估计 |
| --- | --- | --- | --- |
| S0 | 计时边界、profiler、基线清单 | scope/profile/baseline 报告 | 1-2 工作日 |
| S1 | 数学/周期/端口模型及反例 | 候选筛选与冲突证明 | 2-3 工作日 |
| S2 | 小单元和独立新乘法核心 | C 回归、OOC/P&R、整机增量 | 4-7 工作日 |
| S3 | 结果融合、任务重叠各一提交 | DAG/slot/端口表、整机收益 | 3-5 工作日 |
| S4 | RS、RM 各一提交 | 中间值和 codec/KEM 对照 | 4-6 工作日 |
| S5 | 位图采样和索引接口 | seed/字节消耗/顺序证明 | 2-3 工作日 |
| S6/S7 | 剩余面积、集成、物理结果 | 消融表、最终基准、README | 3-5 工作日 |

合计约 19-31 个工程工作日，按门禁推进；这是工作量估计，不是完成承诺。S4 的独立模型可与 S1/S2 并行准备，最终集成串行进行。
第一轮执行只推进 S0-S2，尽早决定新乘法架构是否值得继续，不能等整机大改后才首次测面积。

## 13. 核对入口与文献

本次实际阅读的本地入口（均相对工作树根目录）：

- `project_v1/golden/hqc_c_ref/src/common/kem.c`：完整 KEM API、FO、seed_kem 扩展。
- `project_v1/golden/hqc_c_ref/src/common/symmetric.c`：H_I/H_H/H_G/H_J 和 XOF 域分离。
- `project_v1/golden/hqc_c_ref/src/ref/hqc.c`：PKE 依赖与三类乘法。
- `project_v1/golden/hqc_c_ref/src/ref/vector.c`：两类采样与截断。
- `project_v1/golden/hqc_c_ref/src/ref/gf2x.c`、`parsing.c`：环乘法与原始密文字节。
- `project_v1/golden/hqc_c_ref/src/ref/hqc-1/parameters.h`：当前参数、RS 常数。
- `project_v1/tools/gen_multikem_vectors.c`、`sim/tb_hqc_kem_area.sv`：真实测试输入与计时边界。
- `project_v1/src/rtl/top/hqc_kem_seq_fast.sv`：实际 FSM、slot、哈希拼接和乘法/codec 接口。
- `project_v1/src/rtl/mem/hqc_kem_mem128.sv`、`hqc_vec128_interleaved8.sv`：仲裁及真实端口。
- `project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv`：现有索引并行和窗口路径。
- `project_v1/src/rtl/codec/hqc_rs_fast.sv`、`hqc_rm_fast.sv`、`hqc_codec_fast.sv`：运算阵列与缓冲握手。
- `project_v1/src/rtl/hash/hqc_sponge_fast.sv`：逐轮 permutation 和流接口。
- `project_v1/sim/modelsim_filelist_kem_project.f`：当前生产源图，排除 legacy/v2。

前一轮已阅读的文献用于结构定位，执行 S1 时继续查重并固定版本：

- [TC 2025：统一 HQC RTL](https://re.public.polimi.it/bitstream/11311/1288768/1/main.pdf)：128-bit、多稀疏项并行的主要对照。
- [HSPA](https://cetinkayakoc.net/docs/j94.pdf)：PSA/PWP；并行稀疏移位累加已经有先例。
- [SAC 2026：参数化 HQC](https://sacworkshop.org/SAC26/preproceedings/SAC2026_1-final51.pdf)及[源码](https://github.com/dbroy-iitk/HQC_SAC)：宽数据路和分级移位对照；核对统一设计 DSP 与独立模块 SHAKE 统计范围。
- [2026 跨层设计空间](https://arxiv.org/html/2610.06058v1)：局部存储共享与独立 FIPS-202 数据流参考，不直接搬入其 RISC-V 系统。
- [CEDAR](https://eprint.iacr.org/2026/764)：本会话只取得摘要，尚未核查完整微结构，不作为已证实的 codec 面积预测来源。

不使用任何文献输出替代冻结官方 C；新结构能否形成足够的论文贡献，由差异查新、调度性质证明和 FPGA 实测共同决定。
