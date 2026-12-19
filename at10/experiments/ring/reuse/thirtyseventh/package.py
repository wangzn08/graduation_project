"""输出第 37 轮实验 RTL 包。仅纳入确认过的 row 或 lean 三档整机输入及其 VCS 冒烟文件。"""
from argparse import ArgumentParser
from hashlib import sha256
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import subprocess
import sys
from kem.run import ARCHIVE, BUILD, sources

ROOT = Path(__file__).resolve().parent
TEXT = """# HQC v5.1 三档实验整机 {tag}

此包为第 37 轮实验快照。由第 36 轮 ahead 替换乘法器得到。{architecture}单时钟，零 DSP。

## 回放

从解压后的本目录运行。使用 Python 3.11，VCS 可执行文件应位于 PATH，VIVADO_HOME 指向 Vivado 2019.1。默认构建目录须未使用。测试为每档第 0 组向量，包含合法、拒绝、非法指令与复位。只核对 RTL 功能和计拍。

~~~bash
sha256sum --check --quiet SHA256SUMS
python3 -B smoke.py --jobs 3
~~~

## 接口和物理实现

编译顺序见 rtl/sources.f。顶层 hqc_tri_kem 在上升沿采样单一 clk，同步低有效复位。命令在 start 与 cmd_ready 同为高时锁存。mode 0、1、2 依次为 HQC-1、3、5，op 0、1、2 依次为 KeyGen、Encaps、Decaps。使用小端 128 位 valid/ready 接口。

build.tcl、clock.xdc、guide 绑定 XC7A200T-3 的片内独立实现。原工程中用第 37 轮 bash kem/physical.sh {tag} 执行综合、布线、重开时序复查及 cmd_ready 检查。报告未覆盖板级 I/O。此包不含厂商仿真库、网表、DCP 或测试平台私有环境。
"""


def manifest(data):
    return "".join(f"{sha256(v).hexdigest()}  {k}\n" for k,v in sorted(data.items())).encode()


def build(output, tag):
    subprocess.run([sys.executable,"-B",ROOT/"kem/score.py",tag],check=True)
    file_map=sources(ARCHIVE,tag)
    data={k:v for k,v in file_map.items() if k.startswith(("tb/","rtl/"))}
    hardware=BUILD.parent/"system"/tag
    for name in ("build.tcl","clock.xdc","guide","top","sources.sha"):
        data[name]=(hardware/name).read_bytes()
    for row in data["sources.sha"].decode().splitlines():
        value,name=row.split("  ",1)
        if sha256(data[name]).hexdigest()!=value:
            raise ValueError(name)
    with ZipFile(ARCHIVE) as z:
        data["smoke.py"]=z.read("hqc36-ahead/smoke.py")
    data["ready.py"]=(ROOT/"kem/ready.py").read_bytes()
    data["rtl.sha"]=manifest({k:v for k,v in data.items() if k.startswith("rtl/")})
    for level in (1,3,5):
        log=(BUILD/tag/f"hqc{level}/run.log").read_text()
        events=[s for s in log.splitlines() if s.startswith(("CONTROL ","VECTOR ","TIMING ","PASS ","TRI KEM "))]
        if len(events)!=23:
            raise ValueError(level)
        data[f"tb/hqc{level}/events.txt"]=("\n".join(events)+"\n").encode()
    architecture={
        "row": "稠密向量用 8 × 128 位、64 页的逻辑双读阵列，Xilinx 7 系列将 RAM64X1D 映射到两份存储位。每行 896 位，三档为 20 / 41 / 65 行。保留位置配对、粗移后修正与共享精移位。",
        "lean": "稠密主存每位用一条单读通路，六库共 768 位宽、128 页。保留 736 位行步长，每拍处理一个稀疏位置。",
    }
    text=TEXT.format(tag=tag, architecture=architecture[tag])
    data["README.md"]=text.encode()
    data["SHA256SUMS"]=manifest(data)
    output.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(output,"x") as z:
        for key,body in sorted(data.items()):
            info=ZipInfo(f"hqc37-{tag}/"+key)
            info.external_attr=0o100644<<16
            z.writestr(info,body,compress_type=ZIP_DEFLATED)
    print(output,sha256(output.read_bytes()).hexdigest())


if __name__=="__main__":
    parser=ArgumentParser(description=__doc__)
    parser.add_argument("output",type=Path)
    parser.add_argument("--tag", choices=("lean", "row"), default="row")
    args=parser.parse_args()
    build(args.output, args.tag)
