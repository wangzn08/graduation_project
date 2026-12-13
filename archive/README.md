# HQC 实验源码归档

2026-12-13 从本地构建目录提取。归档基于 [d74d730](https://github.com/wangzn08/graduation_project/tree/d74d7308f7554cb6bc4a276a2ddbfca226b6c225)，保留历史源文件的原始字节、注释和目录结构。主线源码仍在仓库根目录的 `at10/`、`latest/`、`fastest/`。

## 四个完整优化版本

每版都含完整 RTL、`rtl/sources.f`、`rtl/data/`、时钟约束、测试台、仿真及综合脚本。KEM 入口为 `rtl/kem/hqc_kem_top.v`。按各版文件清单编译，目录中保留的旧版算子可能没有实例化。单个工程只需一份清单。

| 工程 | 说明 | 整机 LUT | 密钥生成 / 封装 / 解封装发布拍数 | 布线记录 |
| --- | --- | ---: | --- | --- |
| [pair384](at10/area20_pair384/rtl/sources.f) | 两万 LUT 内优先选用的双抽头版 | 19,936 | 3,220 / 6,120 / 11,100 | [报告](../at10/docs/area20-pair384-routed.json) |
| [over384](at10/area20_over384/rtl/sources.f) | 重叠写回与读出，采用编码 ROM | 19,566 | 3,110 / 5,870 / 10,640 | [报告](../at10/docs/area20-over384-routed.json) |
| [fold384](at10/area20_fold384/rtl/sources.f) | 合并尾组屏蔽，调整 GF(256) 乘法时序 | 20,075 | 3,110 / 5,870 / 10,640 | [报告](../at10/docs/area20-fold384-routed.json) |
| [quad512](at10/area20_quad512/rtl/sources.f) | 四抽头 512 位性能对照 | 34,441 | 2,110 / 4,070 / 6,830 | [报告](../at10/docs/area20-quad512-routed.json) |

归档时四版各跑一组密钥生成、封装、有效解封装、拒绝解封装，全部通过。四版的 210 项布线输入与原报告 SHA-256 一致。原百组回归、时序和全种子固定周期的限制见[实验说明](../at10/experiments/area20/parallel/README.md)。本次归档未重新布局布线。

## 从归档运行

在仓库根目录使用 Python 3.11。第一条命令检查文件哈希、74 套工程的清单依赖、四版布线输入。第二条命令会先执行相同检查，再导出一份独立副本，不调用 RTL 生成器。

```powershell
python archive/verify.py
python archive/verify.py --export area20_pair384
```

原始 Tcl 中有测量主机的绝对路径。导出工具仅在副本中更新复查时钟脚本的路径，并补齐共用测试向量。导出到 `archive/build/<工程名>`，已有同名目录时退出以避免覆盖。需要重跑时可直接使用已有副本。ModelSim、Vivado 2022.2 和仓库内的 [v5.1 测试向量](../at10/tb/vectors_v51/) 可按下面命令运行。可将 `--cases 1` 改成 `--cases 100`。

```powershell
$env:VIVADO_HOME='E:/vivado/Vivado/2022.2'
$d='archive/build/area20_pair384'
python at10/experiments/vector_store/run.py simulate --cases 1 --build-dir $d
python at10/experiments/vector_store/run.py route --build-dir $d
python at10/experiments/vector_store/report.py $d
```

## 历史版本和文件范围

- [AT10](at10/) 保留 74 个含 `rtl/sources.f` 的工程目录，包括 18 个复现或核对副本。探测版和早期实验只核对文件，不代表它们都通过仿真或时序。原实验子目录 `build/` 内的附加测试台、向量及导出脚本放在对应的 `extras/` 下。
- [乘法器与架构试验](latest/arch_trials/) 包含 23 份 `run/candidate.sv` 和其他独立试验。另见 [latest 的对齐和综合探针](latest/)、[译码压力测试](latest/decoder_stress/)、[根网格向量](latest/root_grid/) 和 [采样向量](latest/secret_sampler/)。
- [历史 project_v1](latest/history/project_v1/) 保留旧测试台、文件清单和 C 参考实现。原构建目录只有部分历史文件，完整旧工程见 [b77e05a](https://github.com/wangzn08/graduation_project/tree/b77e05aa71e1d23de656e89efdf4f28c546b72ae/project_v1)。历史清单和探针中的相对路径按当时的目录布局解释。
- [fastest 测试向量](fastest/vectors/) 保留测试数据和拒绝用例说明。
- [SHA256SUMS](SHA256SUMS) 记录 6,553 份文件。[vector_aliases.json](vector_aliases.json) 将 75 份相同内容的向量映射到各自保存的文件。未收录工具安装包、编译工作库、运行日志、波形、DCP、自动生成的物理网表及其大体积跟踪测试台。网表验证生成程序见 [seed_bound](../at10/experiments/seed_bound/)。
