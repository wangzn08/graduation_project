# HQC Verilog RTL

| 目录 | 原始提交 | 配置 |
| --- | --- | --- |
| [fastest/](fastest/) | `4e2ab7b` | HQC-128，125 MHz OOC 的 `pkanc` 配置 |
| [latest/](latest/) | `b77e05a` 与本地 Join 更新 | HQC v5.1，CommitOverlap / PublicRelease / SharedJoin KEM 和独立的固定工作量采样器实验 |

两套工程各自包含 `rtl/`、`tb/`、`c_ref/`、`scripts/`、`constraints/` 和 `docs/`。`rtl/` 中的设计源文件使用 Verilog，译码 ROM 数据在 `rtl/data/`。`tb/` 保存 SystemVerilog testbench、仿真专用 package 和固定向量。

## 运行验证

需要 Python 3.10+、ModelSim/Questa 和 Vivado 2022.2 的 UNISIM/XPM 仿真库。最快版编译 C 参考程序需要 PowerShell 7 和 GCC。把 ModelSim 加入 PATH 或设置 `MODELSIM_BIN`，许可证使用本机 `LM_LICENSE_FILE` 配置。

```powershell
$env:VIVADO_HOME = 'E:/vivado/Vivado/2022.2'
python .\fastest\scripts\simulate.py
python .\latest\scripts\simulate.py
python .\latest\scripts\simulate_secret_sampler.py
```

最快版默认生成一组 C 向量，可用 `--cases 10` 运行十组，验证 KeyGen、Encaps、Decaps 和 FO reject。最新版默认跑一组 C KAT 向量，`--operation` 可单独运行 KeyGen、Encaps 或 Decaps。Decaps 可用 `--first-case` 选择起点。`--compile-only` 只编译 Verilog RTL。仿真产物写入各工程的 `build/`。最新版第 29 组有效密文的 Decaps 差异见[验证记录](docs/verification.md)。

## C 模型和 Git 历史

- [最快版 C 参考模型和向量生成](fastest/c_ref/README.md)
- [最新版官方 C 模型、KAT 和压力向量](latest/c_ref/README.md)
- [本次验证记录](docs/verification.md)
- [原始提交索引](docs/upstream-commits.tsv)

`history/` 下的 Git 分支保留原提交 ID 和文件内容。`history/local-hqc51-join` 另外记录了整理最新版时用到的本地工作树文件。`git log --branches='history/*' --oneline` 可查看历史。各工程的 `docs/source.json` 记录原始提交、源文件和宏配置。OOC 时序和资源数据沿用原工程的历史报告，当前整理版的验证范围见验证记录。
