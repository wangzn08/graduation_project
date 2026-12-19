# 第 34 轮 · 三档整机已知答案回归

从 `thirtyfourth/` 运行。每个 TAG 绑定一份冻结 RTL，在正式设计和仿真副本各自的目录内独立编译。每份快照的快速与完整回归共用对应的 VCS 可执行文件。分片内按档位交错发送命令，连续命令之间不复位。

## 编译与运行

示例假定已在工作区根目录执行 `source env-pair.sh`，并在 `at10/build/reuse/thirtyfourth/designs/` 准备好整机快照。目录内应有 `rtl/sources.f` 和清单列出的全部源文件。路径相对快照根目录。

```bash
cd at10/experiments/ring/reuse/thirtyfourth
tag=example
snapshot="$PWD/../../../../build/reuse/thirtyfourth/designs/$tag"
python3 -B verification/run.py "$tag" --snapshot "$snapshot" --suite smoke --jobs 12 --parts 12
# 可选。按原始 RTL 直接跑完整套件耗时较长，本轮采用下文的加速仿真
python3 -B verification/run.py "$tag" --snapshot "$snapshot" --suite full --jobs 12
```

- `smoke` 取三档各第 0、1 组，共 42 条命令，默认至多 6 个连续分片。`full` 取每档 100 组，共 2,100 条，默认沿用第 33 轮的 12 个分片。`--parts` 可独立指定分片数，`--jobs` 限制并发数。每个分片先拒绝两个非法命令，再中断一次正在采样的 HQC-5 请求。
- RTL 摘要按 `sha256sum rtl/sources.f $(cat rtl/sources.f)` 的顺序计算。若快照内有 `sources.sha`，逐字核对该文件。`--rtl-sha256` 可指定此清单的 SHA-256。修改 RTL 后改用新 TAG。
- VCS 从 `VIVADO_HOME` 读取 `glbl` 及 RTL 引用的 UNISIM 原语，支持 LUT6_2、RAM128X1S、CARRY4 等。完整测试台为 [tb_tri_kem.sv](../tb/tb_tri_kem.sv)。门级仿真用 `+define+TRI_PORTS` 编译同一文件，等待 `glbl.GSR` 释放并仅检查端口。
- 进程中断后先确认旧进程已经退出，以原有参数加 `--resume`。已通过的分片重新核对输入和日志，未完成的分片改名保留后重跑。

## 数据与计时

复用第 33 轮 `kat/campaign.py`、`kat/reference.py`、三档官方 KAT、确定性随机输入和 C 参考回执。每次从官方公钥、压缩私钥、密文和共享密钥重建参考结果。四个拒绝输入分别翻转 u 首字节、v 末字节、salt 末字节和 u 尾字节的填充位。按原始密文字节独立计算 J，重建所有答案的聚合 SHA-256，并与既有 C 回执一致后才开始检查。

奇数样本施加输入暂停和输出背压。测试台逐字核对预期输出、停顿保持、FO 判定、忙态接口和长度。复核程序按握手相位重算等待拍，并逐条核对第 33 轮并行版的采样与密文检查计数。

- `core` 是末次输入握手后、首次输出有效前的完整上升沿数。
- `elapsed` 包含命令、输入、计算、输出和停顿。`elapsed_without_stalls` 只扣除测试台主动引入的等待。
- `core_total`、`elapsed_without_stalls_total` 按同档同编号的密钥生成、封装和有效解封装求和。`saved_core` 等于第 33 轮并行版计算拍数减去本次拍数。四种拒绝分别列出，`matched_decaps` 统计五条解封装路径拍数相同的样本数。

## 独立复核

```bash
python3 -B verification/check.py "$tag" --suite smoke
python3 -B verification/check.py "$tag" --suite full --live
```

默认构建根为 `at10/build/reuse/thirtyfourth/verification/`。每个 TAG 保留 `snapshot/`、`compile.json`、`compile.log` 以及各套件目录中的 `plan.json`、`part*/run.log`、`measurements.csv` 和 `summary.json`。默认复核只读这些记录，不需要厂商工具。`--live` 还校验本地 `simv`、原语模型和各分片的 `vectors.txt`。

离线时可解压第 33 轮归档，将 `--source33` 指向其中的 `hqc33/`，将 `--build` 指向包含各 TAG 的本轮证据目录。若输入与原对照日志存放在别处，用 `--data33` 指向带有 `upstream/`、`input-*.bin` 和 `overlap/part*/run.log` 的目录。默认从上轮工作区或其离线包定位。

## 保留寄存器边界的加速仿真

本轮对正式快照运行 42 条 UNISIM 测试。另从该快照生成向量化副本，运行相同的 42 条以及完整 2,100 条。副本只用于仿真。综合、布局布线和网表仿真均使用原始设计。实测拍数须标明来自哪个版本。

```bash
# 已运行上面的 run.py --suite smoke 后，在同一 TAG 下执行
python3 -B verification/accel/launch.py "$tag" --snapshot "$snapshot" --jobs 12 --parts 12
# 仅首次建立回执，选择以下两种方法之一
python3 -B verification/accel/audit.py "$tag" --prove --yosys /path/to/yowasp-yosys
# 若 alpha 已有回执，可改用以下命令
# python3 -B verification/accel/audit.py "$tag" --reuse alpha
```

`launch.py` 先检查正式快照摘要及 42 条测试，再按相同分片核对副本中所有控制、向量、计时和通过记录。全部相同后，才提交完整套件。`audit.py` 从快照逐字重建副本和证明输入，并复查完整套件前 42 条与正式测量结果的一致性。`--reuse` 要求证明输入全文、原语摘要和工具命令与既有回执匹配。第 34 轮采用 Yosys 0.48 和 VCS O-2018.09-1。

| 替换范围 | 二值校验方法 |
| --- | --- |
| Keccak 组合轮 | 固定 `FUSED_CHI=0`、`PACKED_UPDATE=1`，Yosys SAT 比较任意 1,670 位输入下全部 1,600 位输出，含吸收和轮号 |
| 48 字粗移 | Yosys 从任意初值展开三个上升沿，允许使能、六位转量和 768 位数据每拍独立变化，比较全部输出位 |
| 合并与细移 | 固定 `GROUPED=1`，任意两路粗移结果、修正和细移控制，展开两个上升沿后比较 742 位 |
| 累加及 LUT 模型 | VCS 对原始 371 个 CARRY4 两位单元各遍历 16 种输入，逐项验证 6 个 LUT 常量的 64 种二值输入与 UNISIM 一致 |

局部证明覆盖替换逻辑的二值行为和指定流水深度。未知值传播、整机形式等价、时序收敛和抗侧信道性质均超出此证明范围。有效与四类拒绝同拍仅覆盖已跑的输入，采样重试仍会改变不同样本的拍数。

## 离线复查加速结果

```bash
python3 -B verification/accel/audit.py beta --source33 ../hqc33 --build evidence/verification
```

上例假定本轮记录根目录为 `evidence/verification/`。每个 TAG 保存原始快照的 `smoke/` 及编译记录，同时在 `fast/` 中按同样格式保存副本快照、编译记录、`smoke/` 和 `full/`。另保存 `fast/receipt.json` 和 `fast/proof/` 内的 `hash.log`、`coarse.log`、`fine.log`、`compile.log`、`run.log`。离线流程核验既有证明日志和输入摘要。重跑求解器需在新 TAG 下按上面的 `--prove` 流程操作。
