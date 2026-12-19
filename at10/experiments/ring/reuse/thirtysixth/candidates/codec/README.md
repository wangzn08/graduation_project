# 第 36 轮三档 RM 与 RS 译码复用

以第 35 轮 `lut` 为对照，仅替换 [RM](rtl/decaps/decoding/rm/hqc_tri_rm.sv) 和 [RS](rtl/decaps/decoding/rs/hqc_rs_forward.sv)。逆元表、生成多项式及编码器沿用同级 `thirtyfifth/rtl`。端口、单时钟、复位方式和各档调度保持不变。

## 数据通路

- RM 保留 64 字 FIFO 和原有出队预约，输入仍满足任意连续 24 拍最多 6 字。原先每路装载 128 位后每拍移位 120 位。现在只在装载沿写宽寄存器，随后递增 4 位下标选出一个字节。第 i 路比第 0 路提前 i 拍装载，补 i 拍字节延迟。相邻符号装载至少隔 16 拍，最后一个字节可以在下次装载沿送进延迟链。
- RS 在 Berlekamp–Massey 更新结束后用辅助多项式存储保存 Z。Chien 求值逐点重算奇项，复用此前存放归一化分母的寄存器。Forney 修正与关键方程分时使用倒数表、点积寄存器及一个标量域乘。
- 每轮定位多项式的每行只更新一次，写回沿可直接读旧行。首轮仍选常数多项式 1。仿真时保留原三级延迟链逐行比对，并检查共用存储与域乘的访问冲突。

## 结果与边界

对照和候选分别用 Yosys 0.48 对单模块执行 `synth_xilinx -family xc7 -flatten -noiopad -noclkbuf`。逻辑 LUT 只计 LUT1 至 LUT6，存储和移位原语单列。两版均未映射出 DSP 或块 RAM。

| 模块 | 逻辑 LUT | FF | SRL16E | RAM32M | RAM64M | 最长原语链 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| RM 第 35 轮 | 1777 | 1498 | 176 | 0 | 43 | 7 |
| RM 候选 | 1458 | 1558 | 168 | 0 | 43 | 7 |
| RS 第 35 轮 | 1702 | 725 | 76 | 57 | 6 | 6 |
| RS 候选 | 1578 | 686 | 13 | 57 | 6 | 6 |

合计少 443 个逻辑 LUT、71 个 SRL16E，多 21 个 FF。最长原语链只计单元数，未计布线和实际延迟。字节选择增加 MUXF，定位式存储增加读口。整机 LUT、DSP、占用 Slice 和实际频率须另看同一快照的物理报告。

## 复核

在本目录执行。默认用 Python 3.11 对照源文件、测试输入摘要和第 35 轮逐帧记录。后两个命令分别重跑两套 Icarus 测试和两版独立映射。可用 `--yosys` 指定工具绝对路径。

```bash
python3 -B check.py
python3 -B check.py --simulate
python3 -B check.py --map
```

[回执](results.json)保留 108 帧编码和带噪译码的 FIFO 峰值、末输入、末 RM、末 RS 和编码拍数。共检查 31,248 个 128 位字及 18 次中断。另测独立 RS 582 帧、13,968 字节、31 次中断。扣除输入积压后，末符号至末消息字节分别为 499、694、1,379 拍。所有 FRAME、PASS 记录均与第 35 轮相同。

离线包读取同级 `thirtyfifth/codec/results.json` 与上述旧版 RTL，以及 `thirtyfourth/codec/{area.py,tb_codec.sv,fold/tb_rs.sv}`、`thirtyfourth/verification/accel/cells.sv` 和 `thirtyfourth/evidence/codec/compact/{streams.txt,rs/input.txt}`。
