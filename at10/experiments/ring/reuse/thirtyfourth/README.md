# 第 34 轮 · 三档六库环乘与完整 HQC v5.1 KEM

[论文实验稿](PAPER.md) · [交互对照](dashboard.html) · [单变量消融](ablation/README.md) · [关键路径与面积](physical/PROFILE.md) · [整机对照](RESULTS.md) · [测量明细](results.json) · [六库寻址与配对](ring/GEOMETRY.md) · [RS/RM](codec/README.md) · [独立译码](codec/standalone/RESULTS.md) · [Keccak](hash/README.md) · [采样](sampler/finish/README.md) · [验证](verification/README.md)

## 推荐实现

zeta 在同一份三档布线上使用 22,008 LUT、19,398 FF、13 BRAM36、3 DSP，内部单时钟复核到 203.046 MHz。在不超过 22,702 LUT 且达到 200 MHz 的候选中，它在三档均取得最低的核心 AT。密钥生成、封装和一次有效解封装的合计如下。按每档 100 组取平均，含端口一列包含无外部停顿的全部传输。AT 单位为 eSlice·ms。

| 档位 | 核心 µs | 含端口 µs | Zhang 表 IV µs | 核心延迟降幅 | 核心 AT | AT 降幅 |
|---|---:|---:|---:|---:|---:|---:|
| HQC‑1 | 65.306 | 69.507 | 135.258 | 51.72% | 565.68 | 55.94% |
| HQC‑3 | 152.106 | 160.508 | 342.412 | 55.58% | 1317.54 | 59.46% |
| HQC‑5 | 284.364 | 297.789 | 671.124 | 57.63% | 2463.16 | 61.33% |

表 IV 的三项延迟按论文整数周期除以 194 MHz 复算，AT 降幅采用论文原列。版本与接口差异见[计时口径](RESULTS.md)。本版少用 694 LUT 和 5 个 BRAM36，多用 7,048 FF 和 3 个 DSP。内部 250 MHz 及 20,000 LUT 设计目标仍未达到。HQC‑1 核心 AT 还需降低 2.77% 才能达到 550。

### 获取可编译的整机

从本轮目录执行以下命令。第一条将推荐版所有 RTL 合并到一份清单，第二条还会打包单时钟约束、三档原始 RTL 冒烟测试和实现脚本。两者均拒绝覆盖已有输出。下载的独立包解压后，在 hqc34-zeta/ 运行 python3 -B smoke.py。

~~~bash
python3 -B physical/prepare.py zeta --output /tmp/hqc34-zeta
python3 -B release.py zeta /tmp/hqc34-zeta.zip
~~~

## 选型

本轮将第 29 轮的六库双路方案扩展到运行时三档。所有整机版本均使用同一个 hqc_six_product 实例。KeyGen 计算一次，Encaps 连续计算两次，Decaps 依次进行密钥重建、解密和两次重加密乘法。没有 Map 或 OctMask 硬件分支。第 33 轮原始工程保留为对照。

## 入口与边界

顶层是 rtl/kem/hqc_tri_kem.sv。启动时 mode 取 0、1、2 对应 HQC‑1、3、5，op 取 0、1、2 对应 KeyGen、Encaps、Decaps。主机提供随机字节，采用小端 128 位握手流。具体载荷顺序见第 33 轮的 kat/campaign.py。解压包内位于 reference/thirtythird/。全设计只用顶层 clk。低有效同步复位会中止请求，不保证存储器内容清零。

本目录 rtl/sources.f 是 alpha 的直接编译清单。其余版本由 [prepare.py](physical/prepare.py) 选择变动的 RTL，每次生成一套可独立编译的 rtl/ 和对应的 sources.f。请从冻结目录运行编译，避免把同名候选混在一起。构建根目录为 at10/build/reuse/thirtyfourth/。

| 标签 | 与前版相比的主要改动 | 物理测量 |
|---|---|---|
| ring | 双读六库、六桶配对、共享四位细移、末行拼接 | 独立布线 |
| ring2 | 写页寄存器扇出上限为 8，放置目标收紧到 3.5 ns | 独立布线 |
| alpha | 六库乘法，密文与位图写地址预选，H 与解密并行，保留 J 与重加密并行 | 综合 |
| beta | 接入 ring2，h 展开直送首乘，结果地址直接读位图或密文，去掉加数副本，双口清表，折叠 RS 伴随式 | 综合 |
| gamma | 原位分组 RS、共享摘要缓存、分段密文比较、预存采样跨度 | 整机布线 |
| delta | 分离采样最后一次提交和补抽判断，提前发射首乘，稠密字入口增加一级寄存 | 整机布线 |
| epsilon | 候选表读地址寄存器兼作游标，短化组合读路径 | 整机布线 |
| zeta | 合并 Keccak 最后一行的 θ 校正与 χ 运算 | 整机布线 |
| decoder | 直接串联 gamma 同款 RM 和 compact RS | 译码器独立布线 |

每版只计算本版的硬件和时钟。ring2 同时改变了寄存器扇出与放置目标，两次布线的频率差无法仅归因于 RTL。gamma 首次在 4.45 ns 放置目标下运行中断，保留日志后以 4.70 ns 重跑。delta、epsilon、zeta 分别用 4.00、4.25、4.35 ns 引导布局。独立译码因多线程物理优化异常，从原综合检查点单线程重跑布局布线。所有版本在 5 ns 重新打开布线结果，以 25 ps 步长查找建立余量至少 15 ps，保持和脉宽余量非负的周期。

## 主要设计

- [六桶配对](rtl/shared/multiplier/hqc_six_plan.sv)以 13p mod 16 分桶。HQC‑3 的环长余数为 −5，另两档为 +5，同余位置按档位反向排序。两路只需支持相对转量 0、5、10、15，即可共用最后一级细移。每行计算 742 位，行首步进 736 位，末行单独拼接，位置分布不会改变发射拍数。
- [重加密提前启动](variants/delta/rtl/kem/hqc_tri_kem.sv)利用 r2 和 e 先于 r1 完成的顺序。当 r1 进入最终位图检查，后面不再消耗海绵，允许启动 h 展开或 J 以及第一笔乘法。位图存储在乘积返回前完成提交。J 与密文重算共用原 u、v 读口，比较优先，最后等待比较流水排空。
- [采样器](sampler/prefetch/README.md)用写前递处理相邻候选落在同一字的情况，区分密钥拒绝补抽和加密回退。每个档位各 100 组密钥及临时采样输入，另测边界与中断。连续 257 次重复时，反复排空乘法流水会让极端样本慢于第 33 轮。
- [级联编解码](codec/README.md)采用 8 路 RM 蝶形及有限突发缓冲。RS 在伴随式、BM 和求值间复用八路域乘，另有辅助乘法，压缩系数存储。编码器顺序计算并把等待隐藏在首乘内。此处的 GF(256) 乘法器与大环乘法器分属不同运算。
- [独立译码](codec/standalone/README.md)回放真实输入突发和每 24 拍给 6 字的压力输入。区分首输入到末消息和最后一字之后的尾延迟。不能拿尾延迟直接与论文整段译码比较。

## 布线后调优

以 zeta 的原始布线检查点为起点，在 4.775 ns 下执行 AggressiveExplore。回到 5 ns 后，建立和保持余量仍为 94、57 ps，资源不变，网表正文逐字节相同。[测量结果](physical/polish.json)保留前后两份时序报告的摘要。归档中提供网表与报告，二进制检查点保留在本机构建区。

## 两项整机消融

在 zeta 上用官方第 0 组输入，各自只换一处。关掉提前启动后，HQC‑1、3、5 的封装和解封装各多 154、230、302 拍。单独换回 fold RS 后，解封装少 65、145、257 拍。两组均对照正常与拒绝输出。这里比较控制时序，未给两组变体另做布线。[逐项测量](ablation/README.md)

## 复查与复现

在工作区根目录执行下列命令。已有原始证据时使用只读审计。归档解压后可直接在 hqc34/ 执行 bash audit.sh，只需 Python 3.11 和 sha256sum。附加的 --samplers 开关还会用 Icarus 复跑采样器。

~~~bash
source ./env-pair.sh
cd at10/experiments/ring/reuse/thirtyfourth
bash audit.sh
bash audit.sh --samplers
~~~

在全新构建区，先准备[上一轮](../thirtythird/README.md)的官方输入与 C 参考回执。保留共享 Vivado 锁和内存检查，使用 Vivado 2019.1、VCS、Python 3.11 和 tools/proof 下的 Yosys。下列命令将新结果写入独立构建区，已有同名目录会被拒绝。

~~~bash
for tag in ring ring2 alpha beta gamma delta epsilon zeta decoder; do
    bash reproduce.sh "$tag"
done
python3 -B ablation/check.py --run
bash physical/polish.sh
~~~

只测运算时可单独冻结并运行验证。verification/test.sh 先运行 42 条原 RTL 命令，再用等价向量表达式对照相同 42 条，逐项一致后运行每档 100 组、共 2,100 条命令。原语真值表与三项局部 SAT 证明另行复核。完整向量化仿真只证明所测输入的行为。布线功能网表复跑 42 条命令，不含 SDF。未验证板级频率、功耗或侧信道安全。
