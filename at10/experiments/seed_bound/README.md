# HQC v5.1 固定发布周期核验

验收范围包含所有合法的 256 位主种子。KeyGen 与 Decaps 密钥重建都按 v5.1 的 SampleSupport1 规则消耗 SHAKE 字节，直到 Y、X 各得到 67 个互异的合格位置。本文的候选保持原接口。1,400/3,400/5,370 拍是百组整机回归观察到的发布时间。[整机证据](../../docs/bitmap-port-routed.json)

## 真实主种子

独立模型从主种子派生两条子种子，按 24 位小端读数、阈值 16,767,881 和模数 17,669 取样。X 从 Y 最后一次接受的下一个字节开始，重新建立位置集合。对 C 参考的 100 组向量，子种子、公钥的每个字节以及 RTL 中 Y、X 各自的耗用字节数全部匹配。对高 240 位为零的完整子域枚举了 65,536 个主种子。Y 与 X 的最大尝试次数各为 71，同一种子下二者尝试次数之和最大为 138。该枚举只覆盖这一子域的取样过程。[验证程序](check_master.py) · [结果和 RTL 日志哈希](../../docs/seed-bound-concrete.json)

## 采样器周期

对当前候选的 Support1，接受启动后复位保持释放，随机流连续（允许 valid 停顿，rand_last 为零），以第 67 个合格且互异的位置结束。设 A 为实际消耗的 24 位候选数，W 为可组装但没有可用字的等待拍数。从接受启动到 done 的局部周期式为

```text
2A + S(A) + W + 2
S(A) = 满足 (3i mod 8) ≥ 6 的 i 的数量，0 ≤ i < A
```

每个候选需要一个组装拍和一个折叠查询拍。三个字节跨越 64 位字边界时，组装多占一拍。非末项提交与后续组装重叠，末项提交和收尾各占一拍。例如 A=202 时 S=50，对应 456+W 拍。测试覆盖 A=67…202、三种拒绝位置与两种供数日程，共 816 组，逐项核对位置、字节量和 done 周期。整机还要计入供数等待和两个采样任务的启动日程。[测试台](tb_support1_service.sv) · [候选仿真](../../build/vector_lutram_ready_sampler_refill_gflinear_widefir_short_serial_tail_scan_shared_roots_local_port/build/support1-service.log)

## 全域证明状态

符号查询使用完整 24 轮 Keccak、256 位符号主种子，以及 Y、X 动态分界。先对一个已知主种子将 1,212 个字节与 hashlib 逐字节核对，再检查是否存在 Y 或 X 超过 202 次尝试的主种子。Z3 4.13.3 在 90 秒时限返回 unknown，未得出证明或合法主种子反例。202 是待证预算。在采样器接口注入的 (202,202) 尝试组合于第 1,400 拍发布，(67,300) 于第 1,522 拍发布。后者仅说明该数据通路允许超期，尚未建立它与某个真实主种子的对应关系。[符号查询结果](../../docs/seed-bound-symbolic.json) · [接口注入日志](../../build/vector_lutram_ready_sampler_refill_gflinear_widefir_short_serial_tail_scan_shared_roots_local_port/build/combined-budget.log)

端到端验收还缺少对所有主种子的采样次数界、在该界内的整机等待与调度界，以及将各子模块的时序性质组合到完整的解封装控制器。

## 整机封装的发布边沿

对同一份 Artix-7 布线检查点，已复核以下顶层性质。从复位开始连续执行 Encaps，模式为 1，每次正确装入 277 个公钥字，在最后一个字置 key_last，并在装载完成后发出一拍 start。各字之前及最后一字和 start 之间都允许任意有限拍的空闲。在此协议下，对任意公钥、消息和盐，从接受 start 的第 0 拍到第 3,399 拍，busy/done 均为 1/0；第 3,400 拍为 0/1，下一拍回到 0/0。装载用时单独计算。此次协议从复位起保持模式 1，未覆盖先执行 KeyGen 或 Decaps 再切换模式的操作序列。[布线证明记录](../../docs/encaps-gate-proof.json)

从 routed.dcp 导出物理原语并展开层级。沿顶层 done、busy 和装载就绪信号逆向提取了 35,489 个单元。所有外部数据、所有 RAM 读口都可返回任意值，所有触发器和移位寄存器的初态也允许任意值。组合 LUT 直接展开 INIT 真值表，遇到未知选择位时取两条路径的并集。时序原语同样保留未知使能下的两种结果。全部时序单元只使用顶层时钟，按各自的触发边沿求值，异步控制另查其确定性。这样只要 busy/done 仍是确定值，它们就对被覆盖的所有二值数据相同。此检查验证发布时序，输出密钥与密文的数值由 C 向量回归核对。

装载检查分别传播“立即传输”和“至少空闲一拍再传输”的状态集合。后一种在空闲边沿取并集至不动点，涵盖任意数量的额外停顿，再于实际传输之后合并两支。若提前合并，会丢掉公钥写命令与槽位就绪位的对应关系，粗模型在第 2,475 拍会给出未知 busy。分支保留后，全部空闲闭包和发布检查均通过。比较两次作业结束后同一时钟相位的全部 13,916 个状态位，第二次结束所代表的状态集合包含于第一次结束的集合，故可归纳到任意次连续封装。[生成器与检查入口](encaps_gate_trace.py)

复现需要 Vivado 2022.2、ModelSim 和 Yosys；Python 可导入 yowasp_yosys 时也可使用该工具。运行目录由脚本在候选的 build 下创建。

```powershell
$candidate='at10/build/vector_lutram_ready_sampler_refill_gflinear_widefir_short_serial_tail_scan_shared_roots_local_port'
python at10/experiments/seed_bound/encaps_gate_trace.py $candidate --vivado E:/vivado/Vivado/2022.2/bin/vivado.bat
```

## 密文内容、译码握手与 FO

对当前整机使用的 HQC51=1 编译码器，在时钟、复位、启动、模式和输入输出握手日程相同时，改变输入的任意 128 位数据字不会改变 ready、valid、last、keep、busy 或 done 输出日程。下面的插值步时序结论和整个编译码器的依赖检查共同给出这个结果。译码后的消息和不可纠正标志均保留对输入数据的依赖。[各输出的输入依赖](../../docs/codec-control.json)

令 i 为已经完成的 Welch–Berlekamp 插值步数，范围为 0…29。两行的次数 d₀、d₁ 初始化为零，每步只给主元行加一，因此 d₀+d₁=i。记主元行次数为 p，另一行次数为 q。状态 1 开始时 age=0，状态 5 做 p+1 次更新，状态 8 到达时 age=7+p。

- 若非主元行的偏差为零且 q=0，直接到状态 10，对应 age=8+p。
- 若该偏差为零且 q>0，最后一个求值拍的 age 为 7+p+q。
- 若该偏差非零，两行偏差都非零，RTL 选择 rank 较小的行作为主元，故 p≤q。最后一个求值拍的 age 为 7+p+max(p+1,q)，至多为 8+i。

前两种情况同样在 age≤8+i 时就绪。提前完成的步骤在状态 10 等待，完成门限为 age≥i+8，故每一步恰在接受后第 i+9 个上升沿发出 step_done。终止步 i=29 的计数仍在 RTL 位宽内。step_ready、step_index、busy 和 peek_done 随公开握手及该步号演进。测试台从初始化经真实握手抵达每一种次数分配，通过外部域乘返回值指定两行偏差的四种零模式，在 1,860 类状态上核对了上述边沿。[逐步 RTL 检查](tb_wb_service.sv)

用 Yosys 展开同版编译码器，将每个单元的所有输入保守地算作每个输出的依赖，并沿寄存器反馈遍历至不动点。以该步时序结论替换插值模块的五项握手依赖后，全部六项编译码控制输出均只依赖公开握手与时钟复位。该检查同时验证 54 个输入文件与布线记录一致。[可复现检查](check_codec_control.py)

在实际整机 routed.dcp 上，从 FO 的八个分段比较标志和一个累计不匹配标志沿全部时序弧追踪到输出，并跨过遇到的寄存器继续遍历。共访问 265 个寄存器，最终只到达 k_out 的 256 位。RTL 在状态 48 选择正常密钥或拒绝密钥，两条路径都在下一拍进入状态 17。此结果核验的是比较结果与发布控制间的隔离。[布线检查](check_fo_fanout.tcl) · [检查点、脚本和输出日志哈希](../../docs/decaps-control.json)

从仓库根目录运行以下命令。符号模式需要 Python 环境可导入 z3-solver 4.13.3.0。具体模式读取对应候选已完成的百组 KeyGen 日志。

```powershell
$candidate='at10/build/vector_lutram_ready_sampler_refill_gflinear_widefir_short_serial_tail_scan_shared_roots_local_port'
python at10/experiments/seed_bound/check_master.py concrete --design $candidate
python at10/experiments/seed_bound/check_master.py symbolic --timeout-ms 90000
```
