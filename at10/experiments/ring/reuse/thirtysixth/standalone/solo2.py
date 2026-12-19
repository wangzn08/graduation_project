"""第 36 轮。复用冻结的 solo 评估脚本，仅替换布局目标和第二份独立证据的路径。"""
import argparse
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from sim import HERE, default_build, digest, require

FROZEN = {
    "sim.py":"ac9f788e46daa35fb804d2f5d4dc6a969aeddae2e568879c1fe1faa61a6fc6be",
    "score.py":"d0f2b727126fcf445168fa06dba8ef39c934570ffb94bf15edff1aa801c4eb2f",
}


def generate(folder):
    for name,value in FROZEN.items():
        original = HERE/name
        require(digest(original)==value,("changed solo template",name))
        code = original.read_text()
        # 本地路径通过 Path 连接，报告中的逻辑名单独改为 solo2。RTL 仿真保持不变。
        code = code.replace('Path(__file__).resolve().parent', f'Path({str(HERE)!r})')
        code = code.replace('build/"standalone"/kind','build/"standalone"/("gate2" if kind=="gate" else "rtl")')
        code = code.replace('physical/solo','physical/solo2')
        code = code.replace('HERE/"guide"','HERE/"guide2"')
        code = code.replace('"3.500"','"3.350"').replace('==3500','==3350')
        code = code.replace('solo.json','solo2.json').replace('tag="solo"','tag="solo2"')
        code = code.replace('PASS solo |','PASS solo2 |')
        (folder/name).write_text(code)


def compare_inputs(build):
    manifests = []
    for tag,period in (("solo","3.500"),("solo2","3.350")):
        work = build/"physical"/tag
        pairs = [line.split() for line in (work/"sources.sha").read_text().splitlines()]
        require(len(pairs)==9 and (work/"guide").read_text().strip()==period,tag)
        for sha,name in pairs:
            require(sha==digest(work/name),(tag,name))
        manifests.append([(sha,name) for sha,name in pairs if name!="guide"])
    require(manifests[0]==manifests[1],"source divergence beyond guide")


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--build",type=Path,default=default_build())
    cli.add_argument("--gate",action="store_true",help="仅新建 gate2 并仿真第二份布线网表")
    cli.add_argument("--record",action="store_true",help="本地重算并创建 solo2.json")
    cli.add_argument("--live",action="store_true",help="复核本地 VCS 与原语")
    args = cli.parse_args()
    build = args.build.resolve()
    compare_inputs(build)
    mode = ["--record"] if args.record else ["--live"] if args.live else []
    with TemporaryDirectory() as tmp:
        folder = Path(tmp)
        generate(folder)
        command = [folder/"sim.py","gate"] if args.gate else [folder/"score.py",*mode]
        subprocess.run([sys.executable,"-B",*command,"--build",build],check=True)
    if not args.gate:
        base,current = [json.loads((HERE/f"{tag}.json").read_text()) for tag in ("solo","solo2")]
        require(base["rtl"]==current["rtl"] and base["reference"]==current["reference"]
                and base["testbench"]==current["testbench"],"shared RTL, bench and reference")
        require(base["gate"]["vectors"]==current["gate"]["vectors"] and
                base["gate"]["bench"]==current["gate"]["bench"],"gate stimulus")
        for level in ("1","3","5"):
            for key in ("weight","first","cycles"):
                require(base["levels"][level][key]==current["levels"][level][key],(level,key))
        print("PASS identical sources except guide, same 36 RTL trials, two independent gate runs")


if __name__=="__main__":
    main()
