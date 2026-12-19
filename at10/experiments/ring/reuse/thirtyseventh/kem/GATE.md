# 三档 KEM 布线后功能回放

从第 37 轮目录运行 [gate.py](gate.py)。使用与 [RTL 冒烟](README.md)相同的发布包、测试台、向量和 VCS，先完成该候选的 RTL 冒烟。使用[整机物理流程](physical.sh)生成的 `physical.v` 功能网表。以下命令用新的输出目录回放 `row` 并复核日志。

```bash
build=../../../../build/reuse/thirtyseventh
netlist=$build/system/row/physical.v
python3 -B kem/gate.py --netlist "$netlist" --tag row --out "$build/kem/gate-row"
python3 -B kem/gate.py --netlist "$netlist" --tag row --out "$build/kem/gate-row" --check
```

默认每档完整回放 7 条，三档共 21 条，含 12 条拒绝。每档另测 2 条非法命令和 1 次中途复位。加 `--count 3` 只取各档 KeyGen、Encaps 和有效 Decaps。复核时需使用同样的 `--count`。原版 `--tag ahead` 从第 36 轮发布包读取参考事件，其他候选从 `--rtl-root` 指向的 RTL 冒烟构建根读取对应版本的计分回执和运行日志。默认同时运行三个进程，可用 `--jobs 1` 串行。

`TRI_PORTS` 模式等待全局复位结束，仅看接口。测试台逐字核对所有返回值，脚本比较首末握手、核心拍数、端口停顿、完整拍数和控制事件。RTL 层次中的 FO 标志及采样计数器在此模式不可见。脚本核对网表散列，若旁边存在 `rtl/sources.f`，则进一步核对全部 RTL。测试使用 UNISIM 原语模型，未反标 SDF，无法替代静态时序检查。

## 脚本自检

用第 36 轮 `ahead` 的现有布线后网表和 `--count 3` 核验，三档 9 条有效命令、6 条非法命令和 3 次复位通过。对应回执位于 `at10/build/reuse/thirtyseventh/kem/gate-ahead/result.json`。该项只验证脚本与旧版网表，候选需使用各自的网表和 RTL 事件。

## 第 37 轮就绪信号

[检查脚本](ready.py) 沿用第 36 轮的空闲译码及内部接受条件，补充对 Verilog 转义总线名后跟独立位选的识别。原解析器无法读取 row 网表中的 `\rs/win_data [12]` 等信号。新的检查保留转义名与位选之间的空格，不忽略未知驱动或缺失引脚。每版分别对 `physical.v` 和 `speed.v` 检查 16 个状态码、64 个抽象组合、512 个完整组合和 1,024 个内部命令使能组合。

已使用第 35 轮的错误样本 `burst-unsafe` 做反例。正常模式下拒绝该网表，加 `--expect-rewire` 则精确复现 9 / 64、135 / 512 个错误的命令就绪组合。对第 36 轮 ahead 和第 37 轮 row、lean 均未发现错误组合。

lean 的布局把命令使能分成两级，另有地址控制 LUT 同时读取 `start` 和 `cmd_ready`。旧脚本假设只有一个这样的 LUT。现在根据 [IDLE 装载条件](../../thirtysixth/rtl/kem/hqc_tri_kem.sv) 从全部 10 个 `out_last` 状态寄存器的共同使能反向求值。逐个检查寄存器时钟、复位与使能连接，枚举所有命令、复位、状态及启动组合。对外部 `cmd_ready` 保留独立的空闲和合法性检查。
