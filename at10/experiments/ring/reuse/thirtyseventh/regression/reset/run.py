"""R37 row 使用主回归已编译的向量化 RTL 副本，复用 R36 的解封装中断断言。"""
from argparse import ArgumentParser
from pathlib import Path
import json
import re
import sys


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from prepare import BUILD, R37, VERIFY
from common import (BENCH, LEVELS, compile_cmd, digest, dump, identity, models, module,
                    reference, require, sha, verify_compile)
R36 = R37.parent / "thirtysixth/verification/reset"
previous = module("reset36", R36 / "run.py")


def hooked_files(src, snapshot):
    """只向测试台插入原版事件触发器，不变更加速模型的任何源文件。"""
    files = {name: (src / name).read_text() for name in snapshot["rtl"]}
    require({name: sha(text.encode()) for name, text in files.items()} == snapshot["rtl"], "model")
    text = (src / BENCH).read_text()
    hook = (R36 / "reset.svh").read_text()
    text = previous.replace(text, "    initial begin", hook + '\n    initial begin\n'
                            '        reset_file=$fopen("abort.txt","r");\n'
                            '        if(!reset_file) $fatal(1,"reset vectors");')
    text = previous.replace(text, '            $display("VECTOR ',
                            '            if(!$test$plusargs("baseline")) interrupt_decaps(n);\n'
                            '            $display("VECTOR ')
    files[BENCH] = previous.replace(text, '        $finish;', '        if($fscanf(reset_file,"%d",j)==1)'
                                    ' $fatal(1,"trailing reset vector");\n        $finish;')
    return files


def run(args):
    build = args.build.resolve()
    output = (args.out or build / "reset").resolve()
    trial = build / "row"
    src = trial / "snapshot"
    snapshot = verify_compile(trial, live=args.run)["snapshot"]
    review = json.loads((build / "review.json").read_text())
    require(snapshot == identity(build / "generated") and
            snapshot["rtl_sha256"] == review["model"] and
            digest(trial / "full/summary.json") == review["model_run"] and
            review["model_commands"] == 2100 and review["matching_commands"] == 21, "model binding")
    files = hooked_files(src, snapshot)
    records, refs = reference(R37.parent / "thirtythird")
    require(refs == json.loads((trial / "full/plan.json").read_text())["reference"], "reference")
    triplets = [previous.plan(records, i) for i in range(3)]
    if args.run:
        previous.execute(args, src, output, files, triplets)
    meta = json.loads((output / "compile.json").read_text())
    lib = Path(meta["library"])
    cmd = compile_cmd(src, lib)
    require(meta["command"] == cmd and list(meta["models"]) == models(src), "compilation")
    require(meta["models"] == json.loads((trial / "compile.json").read_text())["models"], "models")
    require(re.fullmatch("[0-9a-f]{64}", meta["simv"]), "executable receipt")
    log = (output / "compile.log").read_text()
    require("CPU time:" in log and all(s in log for s in cmd[4:-6]) and
            not re.search("^(?:Error|Fatal)", log, re.M | re.I), "compile log")
    levels = [previous.inspect(output / f"level{level}.log", i, triplets[i])
              for i, level in enumerate(LEVELS)]
    require({(e["next_level"], e["op"]) for r in levels for e in r["events"]} ==
            {(level, op) for level in LEVELS for op in ("keygen", "encaps", "decaps",
                "invalid_u", "invalid_v", "invalid_salt", "invalid_padding")}, "recovery coverage")
    require(identity(src) == snapshot, "snapshot changed")
    receipt = dict(model=review["model"], review=digest(build / "review.json"),
                   harness=digest(R36 / "run.py"), hook=digest(R36 / "reset.svh"),
                   bench=digest(src / BENCH), injected=sha(files[BENCH].encode()),
                   script=digest(Path(__file__)), reference=refs,
                   compile=digest(output / "compile.json"), log=digest(output / "compile.log"),
                   aborted=21, recovered=21, baseline=21, warmup_resets=6, levels=levels)
    if args.run:
        with (output / "receipt.json").open("x") as stream:
            stream.write(dump(receipt))
    require(receipt == json.loads((output / "receipt.json").read_text()), "reset evidence")
    for r in levels:
        print("HQC-" + str(r["level"]), [e["abort_edge"] for e in r["events"]])
    print("PASS row accelerated", review["model"], "21 interrupts, 21 cross-tier recoveries, 21 controls")


if __name__ == "__main__":
    cli = ArgumentParser(description=__doc__)
    cli.add_argument("--run", action="store_true")
    cli.add_argument("--build", type=Path, default=BUILD / "regression", help="主回归构建根")
    cli.add_argument("--out", type=Path, help="复位输出子目录，默认 build/reset")
    cli.add_argument("--jobs", type=int, choices=(1, 2, 3), default=3)
    run(cli.parse_args())
