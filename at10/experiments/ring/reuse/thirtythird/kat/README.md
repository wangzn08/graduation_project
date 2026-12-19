# HQC v5.1.0 三档已知答案回归

[官方 KAT](https://gitlab.com/pqc-hqc/hqc/-/tree/v5.1.0/kats/ref) · [C 回执](reference.json) · [原版 RTL 回执](hardware.json) · [并行版 RTL 回执](parallel.json)

## 测试内容

按档位读取标签 `v5.1.0` 下 `kats/ref/hqc-{1,3,5}/PQCkemKAT_32.rsp`，每个文件固定 SHA‑256，要求编号 0 至 99 连续。每组用公开的 48 字节测试种子按参考库 NIST DRBG 的请求边界恢复密钥种子、消息与盐。所有数据限回归用途。项目 v5.1 C 程序重新计算压缩私钥、公钥、密文和共享密钥，校验输入长度。对密文构造四种单比特翻转。

| 类型 | 修改 |
|---|---|
| invalid_u | u 首字节最低位 |
| invalid_v | v 末字节最高位 |
| invalid_salt | 盐末字节最低位 |
| invalid_padding | u 末字节未使用的最高位 |

逐个将 C 拒绝结果与 Python 对原始密文字节复算的 J 对照。拒绝向量由本轮生成。RTL 逐字核对三项有效操作及上述四类拒绝输出，检查解封装比较字数、采样位置数和 FO 判定。字段内字节按小端排列。接口上的字对齐补零与密文字节内的未使用位分开处理。

## 覆盖范围与计时

原版和并行版各编译一次，各自使用同一份 VCS 可执行程序分成 12 个进程运行。每个进程在开始时拒绝两条非法命令并中止一次正在采样的请求，随后在同一实例上交错切换三档。奇数编号插入输入等待及输出背压。按实际握手核对每个输入输出字、停顿时输出稳定性、长度和核心周期。

`core` 为末次输入握手与首次有效输出之间的完整上升沿数。`elapsed_without_stalls` 从启动到最后输出，含接口，扣除测试台施加的停顿。合计以同一编号的三项有效操作配对相加。拒绝路径单列，分布和同拍计数只描述这些样本。

## 复核

在第 33 轮目录运行。依赖 Python 3.11、GCC 和 OpenSSL 命令行。默认复核使用已经保存的原文件，离线包无需联网或厂商仿真器。

```bash
python3 -B kat/reference.py
python3 -B kat/summarize.py
python3 -B kat/parallel.py
```

若在新的工作区重建，先加载 `env-pair.sh` 并确保构建区 `at10/build/reuse/thirtythird/external/` 可写。需要网络获取官方文件，并已配置 VCS 和 Vivado 的 UNISIM 路径。使用新的构建区和未登记结果的源码副本。

```bash
python3 -B kat/reference.py --fetch --record
python3 -B kat/campaign.py --jobs 4
python3 -B kat/summarize.py --record
python3 -B kat/parallel.py --run --jobs 4
```

`--jobs` 只改变并发数。独立重跑时 VCS 日志包含时间和本机路径，文件摘要会改变，应按用例计数、输入与结果判定。离线包从官方文件和保存的随机输入复算测试向量，并核对向量摘要和执行记录。仿真程序和临时向量文件仅在原工作区保留。
