# 第 35 轮 · 命令握手的离线网表检查

在 `thirtyfifth/` 下执行。示例假定 `p` 指向包含各版物理证据的目录。脚本只读取指定的 `physical.v`，使用 Python 3 标准库。

~~~sh
p=$(cd ../../../../build/reuse/thirtyfifth/physical && pwd)
python3 -B physical/ready.py "$p/ram/physical.v"
python3 -B physical/ready.py "$p/fused/physical.v"
python3 -B physical/ready.py "$p/burst-unsafe/physical.v" --expect-rewire
~~~

正常候选一律使用默认模式，出现任何差异即返回非零。仅已存档的 `burst-unsafe`、`lut-unsafe`、`theta-unsafe` 使用 `--expect-rewire`。该开关要求精确复现原故障集合、重连的驱动和内部使能，健康网表或差异位置改变也会失败。

## 为什么要单独检查外部就绪信号

[顶层 RTL](../rtl/kem/hqc_tri_kem.sv) 仅允许空闲时接收合法命令。`mode` 和 `op` 均为两位，编码 3 无效。令 `legal = rst_n && mode != 3 && op != 3`，令 `idle = state == 0`。

| 检查点 | 正常实现 | 原始 burst-unsafe |
|---|---|---|
| 对外 `cmd_ready` | `idle && legal` | `legal` |
| 内部接收使能 | `start && cmd_ready` | `idle && start && cmd_ready` |

以 burst-unsafe 为例，原始证据的 `route.log` 第 692 行记录了布线前 `phys_opt_design` 的重连，阶段为 `Phase 4 Rewire`。网表 `physical.v` 第 284988–285005 行的四输入 LUT 对状态全零译码，网名为 `last_load`。重连后，`cmd_ready_INST_0_rewire` 变为 INIT 为 `32'h00707070` 的 LUT5，只读取复位与命令字段。第 296792–296799 行的片内接收使能 LUT3 才使用空闲译码。

片内仍拒绝忙时的新请求，但外部可见错误的就绪信号。门级测试在 7,635 ns 报出 `busy protocol`。原样本应保留作回归反例，不能作为通过验证的交付结果。[重布保护](policy.py) 对 `burst` 的输出驱动和网络设置 `DONT_TOUCH`，重布后仍需执行默认检查与门级测试。

## 枚举范围

[ready.py](ready.py) 从 `hqc_tri_kem` 内提取状态寄存器 Q、各 LUT 的连接及 INIT 位。按 FPGA 原语约定，I0 是地址最低位。通过连线找到空闲译码，不依赖网名或输入引脚顺序。

| 项目 | 组合数 | 健康网表的差异 | 已知反例的差异 |
|---|---:|---:|---:|
| 四位状态译码 | 16 | 0 | 0 |
| mode × op × rst_n × idle | 64 | 0 | 9 |
| mode × op × rst_n × state | 512 | 0 | 135 |
| 内部使能，再展开 start | 1,024 | 0 | 0 |

抽象检查直接给译码输出赋 0 或 1。完整检查从寄存器 Q 输入 16 种状态，包括不可达编码。反例仅在复位解除、命令合法且状态非零时出错，故有 3 × 3 × 15 = 135 行。若把与就绪无关的 `start` 也展开，则为 270/1,024。

脚本针对本轮 Vivado 功能网表的 LUT 和 FDRE 结构。各副本按同一个状态位赋值。检查不验证寄存器副本的时序一致性、未知态传播或整机其他功能。遇到无法识别的就绪逻辑时会失败，需结合新网表复核。

## 修复与复核

首次 burst 和 theta 的网表在 12 个分片中均于 7,635 ns 触发 busy protocol。lut 的首次布线由静态检查直接检出并淘汰。三张问题网表均留在原始证据中。离线包中的物理根目录为 `../../evidence/physical`。从第 35 轮目录运行 `python3 -B rejected.py` 可复核已知反例。

[物理策略](policy.py)对 burst、lut、theta 在 opt_design 后给 cmd_ready 的 LUT 驱动和网络加入 DONT_TOUCH，保留所有原始时钟约束。重新执行完整的综合、布局、布线与时序扫描。最终每个候选都要验证端口译码、内部接收逻辑、原测试台的 42 条门级命令和两份网表的一致性。首次通过的 ram、fused 沿用原始物理脚本。
