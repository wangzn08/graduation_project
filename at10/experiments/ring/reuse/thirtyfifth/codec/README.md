# 第 35 轮 · LUT 表的 RS/RM 编解码回归

复用第 34 轮 compact 的 [流式测试台](../../thirtyfourth/codec/tb_codec.sv)、[独立 RS 测试台](../../thirtyfourth/codec/fold/tb_rs.sv)及相同输入。第 35 轮公共编码器、RM 和 RS 译码器的源码摘要与旧版一致。两张表直接编译 [LUT 生成多项式](../candidates/lut/rtl/shared/codec/hqc_tri_generator.sv) 和 [LUT 逆元](../candidates/lut/rtl/decaps/decoding/rs/hqc_rs_inverse.sv)。原语由 [cells.sv](../../thirtyfourth/verification/accel/cells.sv) 模拟。

## 覆盖范围

每档 36 帧，逐字比对编码结果、带噪输入的 RM 输出符号及 RS 纠正后的消息和地址。包括无错、1 个、恰好 t 个和 t+1 个符号错误、每个 RM 块翻转 32c−1 位、等峰以及随机输入。三档 t 为 15、16、29，重复数 c 为 3、5、5。超过纠错半径时按 C 译码结果判断。另测 RS 独立逐拍输入、间隔输入、排队积压、帧中复位与跨档切换。

[记录](results.json)保留输入摘要和测试台的 FRAME、PASS 行。FRAME 后依次为帧序、模式、FIFO 峰值、末输入拍、末 RM 拍、末 RS 拍和编码延迟。复核会根据每帧到达时间重算 FIFO 和输出节拍，并与第 34 轮逐行核对。

108 帧流式测试通过，包含 31,248 个 128 位字、18 次中断。三档编码延迟依次为 512、816、1,920 拍，FIFO 峰值为 36、6、6 字。独立 RS 共通过 582 帧、13,968 字节和 31 次中断，扣除输入积压后，从末个符号到末消息字节为 499、694、1,379 拍。全部记录与第 34 轮一致。

## 复核命令

在第 35 轮目录执行。默认仅需 Python 3.11。重跑需要 Icarus Verilog 和 vvp，重建流式向量另需 C11 编译器与原工作区模型。

```sh
python3 -B codec/check.py
python3 -B codec/check.py --simulate
python3 -B codec/check.py --model ../../../../../latest/c_ref/model_v51
```

离线包依赖同级 `thirtyfourth/codec/` 的 check.py、results.json、两个测试台，以及 `thirtyfourth/evidence/codec/compact/` 下的 streams.txt、run.log、rs/input.txt 和 rs/run.log。原工作区读取 `at10/build/reuse/thirtyfourth/codec/compact/`。重建命令只生成流式输入并核对摘要，独立 RS 继续读取既有的 582 组向量。编译产物在临时目录中自动清理。
