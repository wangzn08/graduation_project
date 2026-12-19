# 第 34 轮独立级联译码器

[`hqc_tri_decode`](rtl/decaps/hqc_tri_decode.sv) 将 gamma 的八路 RM 和 compact RS 直接串联。物理边界含输入 FIFO、逆元表、两级译码和消息输出，不含乘法器、编码器、采样器或 FO 校验。[源清单](sources.f) 使用冻结目录相对路径，`designs/decoder/sources.sha` 的 SHA‑256 为 `e449b24a28dc03cca4ae2358defea6781347a4393d6c0ccd6f76b5b6aa53d60d`。

## 计拍口径

`start` 被采样的上升沿为第 0 拍，`mode=0/1/2` 选择 HQC‑1/3/5。下一拍起允许 `take`，无反压，每个有效上升沿接收 128 位。输出在该上升沿后的下降沿核对。消息按地址 K−1 至 0 连续交付，最后一个字节同时拉高 `last`。下表为 RTL 结果，所有差值均为上升沿间隔。

| 输入 | 档位 | 首输入 | 末输入 | 首输出 | 末输出 | 首输入至末输出 | 末输入至末输出 |
|---|---:|---:|---:|---:|---:|---:|---:|
| gamma | 1 | 197 | 1030 | 1574 | 1589 | 1392 | 559 |
| gamma | 3 | 356 | 2903 | 3623 | 3646 | 3290 | 743 |
| gamma | 5 | 542 | 5847 | 7244 | 7275 | 6733 | 1428 |
| 6/24 | 1 | 1 | 534 | 1254 | 1269 | 1268 | 735 |
| 6/24 | 3 | 1 | 1108 | 1828 | 1851 | 1850 | 743 |
| 6/24 | 5 | 1 | 1782 | 3190 | 3221 | 3220 | 1439 |

- [观察器](observe.sv) 记录 gamma 第 0 组有效 Decaps 内 `pke.dec` 到 `pke.rs_last` 的每个残差和消息字节。首组及后续各组长度按 5、6、6、6 循环，末组截断，三档组间隔为 36、53、68 拍。HQC‑5 最后一组仅 2 字。[早期规划数据](../README.md)采用固定 6 字突发，末输入之后多 11 拍。
- 密集输入每 24 拍发 6 个连续字，最后一组只送所需字数。设每符号有 c 字，最后一字在 A 拍写入，则本组首读沿为 `max(A+1, 上组首读沿+16)`。从末组首读至末消息共 c+42 拍 RM、1 拍级间采样和 499/694/1379 拍 RS。
- `timing.*.*.latency` 为首输入至末输出，`tail` 为末输入至末输出。独立译码的时钟、面积和延迟不能直接加到整机数据中。整机内乘法与译码有重叠。

## 测试范围

[测试台](tb_decode.sv) 仅使用公开端口，等待 `glbl.GSR` 先置位再释放，额外保持同步低有效复位 4 拍。先复现三档整机采样，再从 [108 帧 C 对照](../check.py) 中取用每档第 2、5、6、8、9 组（从 0 计），分别覆盖递增消息、RS 纠错上界并叠加 RM 纠错上界、RS 超界一符号、RM 同峰和随机噪声。两种节奏各回放这 15 帧，超界时按 C 解码结果比较。

每次完整运行核对 33 帧、792 字节、每拍 `valid/last` 和有效时的地址、内容。每档另在收到第 5 字、末输入后 120 拍、刚交付首个字节时各中断一次，复位保持 2 拍后立即重启同一帧。末帧后检查 32 个空闲拍。门级结果 `equivalent=true` 仅表示这些输入下的输出事件逐拍一致。功能网表无 SDF，频率以独立布线时序报告为准。

## 运行与复核

在工作区执行 `source env-pair.sh`，进入 `at10/experiments/ring/reuse/thirtyfourth/` 后运行。构建根目录默认为 `at10/build/reuse/thirtyfourth`，可传 `--build 路径`。

```sh
python3 physical/prepare.py decoder --check
python3 codec/standalone/check.py --rtl
python3 codec/standalone/check.py --rtl-only
python3 codec/standalone/check.py --gate
python3 codec/standalone/check.py
```

`--rtl` 初次运行需要 VCS、`VIVADO_HOME` 下的仿真库、`designs/{gamma,decoder}/` 两份冻结设计、`verification/gamma/trace/level{1,3,5}/vectors.txt` 和 `codec/compact/streams.txt`。缺少 decoder 时可先执行 `python3 physical/prepare.py decoder`。`--gate` 在 `physical/decoder/route.log` 出现 `ROUTE_COMPLETE` 后使用同目录 `physical.v` 运行 VCS。脚本不调用 Vivado，已有仿真目录只复核，成功后分别生成 `codec/standalone/rtl.json` 和 `results.json`。

### 离线最小目录

无参复核两套记录，`--rtl-only` 只核对 RTL。Python 3.11 即可，不依赖 VCS、Vivado、原始 `designs/` 目录或可执行文件。解压后默认从与源码同级的 `evidence/` 加载证据。若证据另存，传 `--build` 指向包含 `codec/` 和 `physical/` 的目录。

| 根目录 | 需保留的文件 |
|---|---|
| 第 34 轮源码 | `codec/standalone/` 全部源文件、`codec/compact/hqc_rs_forward.sv`、`tb/tb_tri_kem.sv`、`rtl/decaps/decoding/rs/hqc_rs_inverse.sv`、`rtl/decaps/decoding/rm/hqc_tri_rm.sv` |
| 证据 | `codec/compact/streams.txt`、`codec/standalone/rtl.json`、`codec/standalone/{capture,rtl}/` 下全部日志和 `commands.json` |
| 门级追加证据 | `codec/standalone/results.json`、`codec/standalone/gate/` 下全部日志和 `commands.json`、`physical/decoder/{route.log,sources.sha}` |

离线脚本按原始输入重建逐字节事件及复位时刻，核对日志、摘要和计拍。若保留 `physical.v` 则重算网表 SHA‑256，省略网表时只核对归档回执中的摘要。保留 `designs/decoder/rtl/sources.f` 时需一并保留对应冻结源及 `sources.sha`。
