# 第二次独立布局

同一份环乘 RTL 分别使用 3.500 ns 和 3.350 ns 的布局引导周期。两次均使用 5.000 ns 的综合和布线复查约束，工具版本、器件、实现设置及复查步长见[首版说明](README.md)。`run2.sh` 从冻结的第一份设计建独立目录，三阶段均使用工程锁，并在每个阶段前后核对两份源码清单中除 `guide` 外的全部散列。

## 离线复核

从第 36 轮目录运行以下命令。先复查第一份证据，再复查第二份并交叉核对输入。

```bash
python3 -B standalone/score.py
python3 -B standalone/solo2.py
```

`solo2.py` 核验首版仿真和评分脚本的 SHA-256，从冻结脚本生成临时副本。替换内容仅涉及输出标记、目录名、引导文件及目标值。两次布局共用 36 笔完整 RTL 仿真，分别对实际布线网表运行前三笔功能仿真。对照只使用各次自己的层次资源、周期复查和门级日志。两组均不含 SDF 和板级 I/O。

## 重新实现

需要第一份 `physical/solo` 冻结输入、完整 RTL 证据和首版回执。以下命令分别新建 `physical/solo2`、`standalone/gate2` 并生成 `standalone/solo2.json`。已存在的回执仅作核对。

```bash
bash standalone/run2.sh all
python3 -B standalone/solo2.py --gate
python3 -B standalone/solo2.py --record
```

## 两份布线的实测结果

| 版本 | 引导 ns | 复查 ns | MHz | LUT | FF | 实占 Slice | 建立 / 保持 ps | HQC-1 AT | HQC-3 AT | HQC-5 AT |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| [solo](solo.json) | 3.500 | 3.725 | 268.456 | 10,054 | 11,328 | 4,687 | 30 / 69 | 9.393 | 26.699 | 54.727 |
| [solo2](solo2.json) | 3.350 | 3.575 | 279.720 | 10,055 | 11,365 | 4,607 | 17 / 51 | 9.015 | 25.624 | 52.523 |

两份设计均占 2,514 eSlice，BRAM 与 DSP 均为 0。每次布线下的三档独立测试均用 1,003 / 2,851 / 5,844 拍，两份网表分别通过 3 笔。两次布线各自的 AT 均严格低于表 III 全部同档原列与统一口径复算值，AT 单位为 eSlice·ms。

相同 RTL 收紧布局引导后，三档 AT 均下降 4.03%。对照[第 34 轮 ring2](../../thirtyfourth/physical/ring2.json)，solo 高 0.79%，solo2 低 3.27%。该结果反映两次特定布线，不能据此保证继续收紧目标仍有收益。
