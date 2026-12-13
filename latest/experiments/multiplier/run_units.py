"""Run each experiment in its own ModelSim library, independent of the production KEM."""
import os
from pathlib import Path
import subprocess
import sys

from prepare import BUILD, ROOT, four_adapter

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "scripts"))
from simulate import tool


def call(name, args, cwd):
    subprocess.run([str(tool(name)), *map(str, args)], cwd=cwd, check=True)


def run_test(variant, top, files, marker, defines=(), generics=(), fixture=None):
    cwd = BUILD / ("unit_" + variant)
    cwd.mkdir(exist_ok=True)
    if not (cwd / "work").exists():
        call("vlib", ["work"], cwd)
    vivado = Path(os.environ["VIVADO_HOME"])
    ram = vivado / "data/verilog/src/unisims/RAM32M.v"
    call("vlog", [ram], cwd)
    verilog = [p for p in files if p.suffix == ".v"]
    if verilog:
        call("vlog", ["-vlog01compat", "-timescale","1ns/1ps", *verilog], cwd)
    call("vlog", ["-sv","-timescale","1ns/1ps","-svinputport=compat", *defines,
                  *(p for p in files if p not in verilog)], cwd)
    if top != "tb_sparse_mul_b128_l8":
        import shutil
        shutil.copyfile(fixture or BUILD/"phase_products.txt", cwd / "phase_products.txt")
    log = cwd / "results.log"
    call("vsim", ["-c", "-quiet", *generics, "work."+top, "-do","run -all; quit -f","-l", log], cwd)
    result = log.read_text(errors="replace")
    if marker not in result or "# Errors: 0," not in result:
        raise SystemExit(f"Failed {variant}: {log}")


if __name__ == "__main__":
    variants={"fused1024":("fused1024",[]), "sac1024":("sac1024",[]), "firserial":("fir",["+define+TEST_SERIAL","+define+TEST_ONE_STORE","+define+TEST_NATIVE","+define+TEST_TWO_TAPS"]), "fir9x3":("fir",["+define+TEST_TRIPLE","+define+TEST_NINE","+define+TEST_ONE_STORE","+define+TEST_TWO_TAPS"]), "fir9":("fir",["+define+TEST_NINE","+define+TEST_ONE_STORE","+define+TEST_TWO_TAPS"]), "firmem":("fir",["+define+TEST_ONE_STORE","+define+TEST_NATIVE","+define+TEST_TWO_TAPS"]), "firnative":("fir",["+define+TEST_NATIVE","+define+TEST_TWO_TAPS"]), "firsplice":("fir",["+define+TEST_SPLICE","+define+TEST_TWO_TAPS"]), "fir":("fir",[]), "fir2":("fir",["+define+TEST_TWO_TAPS"]), "compact":("gather",["+define+TEST_COMPACT","+define+TEST_GATHER_DIGIT=64"]),
              "burst":("gather",["+define+TEST_BURST"]), "single":("single",[]), "chunk":("chunk",[]),
              "chunk32":("chunk",["+define+TEST_CHUNK_BITS=32"]), "gather":("gather",[]),
              "gather32":("gather",["+define+TEST_GATHER_DIGIT=32"]),
              "gather64":("gather",["+define+TEST_GATHER_DIGIT=64"])}
    name=sys.argv[1] if len(sys.argv)>1 else ""
    if name in variants:
        top, options=variants[name]
        core=ROOT/"rtl/shared/multiplier/hqc_mul_fir.v" if top=="fir" else HERE/f"hqc_mul_{top}.sv"
        if top in {"sac1024","fused1024"}:
            core=ROOT/f"rtl/shared/multiplier/experiments/hqc_mul_{top}.sv"
            options=["+define+TEST_SAC1024"]
        files=([ROOT/"rtl/shared/multiplier/hqc_fir9_window.v"] if top=="fir" else [])+[core,HERE/"tb_mul_phase4.sv"]
        defines=[f"+define+EXPERIMENT_MUL=hqc_mul_{top}",*options]
        if len(sys.argv)==2:
            run_test(name,"tb_mul_phase4",files,"MULTIPLIER PASS cases=400",defines)
            sys.exit(0)
    if sys.argv[2:]==["--edges"] and (name in variants or name=="ring512"):
        from prepare import N, MASK, write_product
        import random
        bits=random.Random(512).getrandbits(N)
        positions=[0,1,4,5,127,128,250,251,260,261,511,512,1023,1024,17407,17408,N-2,N-1]
        tests=[(bits,[]), (MASK,positions), (0,positions), (bits,[0,N-1,512,N-512]),
               *((bits,[index]) for index in positions)]
        if name in {"fused1024","sac1024","compact","fir","fir2","firnative","firmem","firserial","fir9","fir9x3","firsplice"}:
            # Exercise a single bucket, collisions, and the short-weight retire boundary.
            tests.extend((bits,[(i*128+31)%N for i in range(w)]) for w in (15,16,17,66,67,75,76))
            tests.extend([(bits,[1024+i for i in range(76)]),(bits,[N-1-i for i in range(76)])])
        if name in {"sac1024","fused1024"}:
            tests.extend((bits, indices) for indices in ([260,261,262], [763,764,765],
                         [17407,17408,17409], [17668,0,1024,1023], [0,1023,2046,3069]))
        fixture=BUILD/f"{name}_edges_vectors.txt"
        with fixture.open("w") as out:
            for operand,indices in tests:
                write_product(out,operand,indices)
        if name in variants:
            run_test(name+"_edges","tb_mul_phase4",files,f"MULTIPLIER PASS cases={len(tests)}",
                     [*defines,f"+define+EDGE_CASE_COUNT={len(tests)}"],fixture=fixture)
            sys.exit(0)
        run_test("ring512_edges","tb_mul_phase4",[HERE/"hqc_ring512_accum.sv",HERE/"hqc_fold512_accum.sv",
                 HERE/"hqc_mul_wide.sv",HERE/"tb_mul_phase4.sv"],f"MULTIPLIER PASS cases={len(tests)}",
                 ["+define+EXPERIMENT_MUL=hqc_mul_wide","+define+TEST_FOLD512=2",
                  f"+define+EDGE_CASE_COUNT={len(tests)}"],fixture=fixture)
        sys.exit(0)
    if sys.argv[1:] in (["wide"],["fold512"],["ring512"]):
        mode=sys.argv[1]
        run_test(mode,"tb_mul_phase4",[HERE/"hqc_ring512_accum.sv",HERE/"hqc_fold512_accum.sv",HERE/"hqc_mul_wide.sv",HERE/"tb_mul_phase4.sv"],
                 "MULTIPLIER PASS cases=400",["+define+EXPERIMENT_MUL=hqc_mul_wide"]+
                 ([f"+define+TEST_FOLD512={1 if mode=='fold512' else 2}"] if mode!="wide" else []))
        sys.exit(0)
    if sys.argv[1:] in (["write_window_mul"],["write_window_hybrid"],["write_window_guarded"]):
        from integrate_windows import generate
        variant=sys.argv[1]
        candidate,_ = generate(variant)
        run_test(variant,"tb_mul_phase4",
                 [candidate,HERE/"hqc_window_slot_bank.sv",HERE/"tb_mul_phase4.sv"],
                 "MULTIPLIER PASS cases=400",
                 ["+define+TEST_WRITE_WINDOWS","+define+EXPERIMENT_MUL=hqc_sparse_mul_b128_l8"]
                 + (["+define+TEST_INTERLEAVE"] if variant=="write_window_guarded" else []))
        sys.exit(0)
    core = ROOT / "rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v"
    phase = HERE / "prealign_bank.sv"
    four = HERE / "hqc_retire_ram16.sv"
    bench = HERE / "tb_mul_phase4.sv"
    old = BUILD / "project_v1/src/rtl"
    for name, files, module in (
        ("reference",[core],core.stem),
        ("phase4",[phase,HERE/"hqc_mul_phase4.sv"],"hqc_mul_phase4"),
        ("four",[four,*four_adapter()],core.stem)):
        run_test(name,"tb_mul_phase4",[*files,bench],"MULTIPLIER PASS cases=400",
                 ["+define+HQC_SHARED_FUNNEL","+define+EXPERIMENT_MUL="+module])
    run_test("banks","tb_prealign_bank",[phase,HERE/"tb_prealign_bank.sv"],"PREALIGN BANK PASS: 400")
    run_test("four_directed","tb_sparse_mul_b128_l8",
             [four,old/"core/hqc_sparse_mul_b128_l4_screen.sv",
              old/"mem/hqc_mul_idx_store8.sv", BUILD/"tb_four.sv"],
             "PASSED (120 cases)", ["+define+HQC_SHARED_FUNNEL"], ["-gWINDOW_MODE=1","-gREAD_AHEAD=2"])
