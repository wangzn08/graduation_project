# 第 35 轮三档整机回归

在 `thirtyfifth/` 执行。工作区先按根目录说明加载 `env-pair.sh`。使用冻结设计名称替换下方的 `TAG`。

```bash
python3 -B verification/check.py TAG --run
python3 -B verification/check.py TAG --live
python3 -B verification/check.py TAG
```

- `--run` 要求 `at10/build/reuse/thirtyfifth/designs/TAG/` 中已有 `sources.sha`、`rtl/sources.f` 和全部源文件。结果写入同级的 `verification/TAG/`，已有目录不会被覆盖。可用 `--yosys` 指向本机 Yosys 0.48 或 yowasp-yosys。
- `--live` 附加检查本地 VCS 程序、UNISIM 文件、证明输入和分片向量。
- 省略选项即可用 Python 3.11 离线复核。解压包保留同层的 `thirtythird/`、`thirtyfourth/` 和 `thirtyfifth/`。若证据在其他目录，传入 `--build` 指向包含 `verification/` 的构建根，`--source33` 指向带有 `kat/` 与 `evidence/kat/` 的第 33 轮目录。

## 测量范围

复用[第 34 轮验证流程](../../thirtyfourth/verification/check.py)及其整机测试台。第 33 轮的三档官方 KAT、确定性输入和 C 回执给出参考答案。各档覆盖密钥生成、封装、有效解封装以及 u、v、salt 和 u 填充位四种翻转拒绝。每套分为 12 片，合计另测 24 次非法命令和 12 次运行中复位，奇数样本插入输入暂停及输出背压。

| 证据路径 | 核验内容 |
| --- | --- |
| `smoke/` | 正式 RTL 加 UNISIM，三档各第 0、1 组，共 42 条 |
| `fast/smoke/`、`fast/full/` | 同快照仿真副本先逐项比对 42 条，再跑三档各 100 组共 2,100 条 |
| `fast/proof/`、`fast/receipt.json` | 每个 TAG 独立执行三项 SAT 和原语真值表检查，重新核对输入及证明日志后写回执 |
| `trace/trace.json` | 正式 RTL 第 0 组，逐档记录密钥生成、封装和有效解封装中的 1、2、4 次环乘 |

`measurements.csv` 逐条列出核心拍 `core`、含传输与停顿的 `elapsed` 和仅扣除测试台停顿的 `elapsed_without_stalls`。同档同编号的核心合计只包含三条有效操作。复用脚本中的 `core33`、`saved_core` 均相对于第 33 轮并行版。

仿真副本仅向量化 Keccak 组合轮、粗细移和累加逻辑，采样器保留冻结实现。局部证明覆盖二值组合行为及指定流水深度。脚本在存在物理副本时逐文件核验 RTL 一致性。零 DSP、时钟和面积须核对同一 TAG 的物理报告。
