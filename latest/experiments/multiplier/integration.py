"""Create a private ModelSim library and run the production KEM tests with one candidate."""
import argparse
from pathlib import Path
import shutil
from types import SimpleNamespace
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import simulate


def run(variant,cases=1,interleave=False):
    build = ROOT / "build/arch_trials" / (variant+("_host" if interleave else "")) / "run"
    build.mkdir(parents=True, exist_ok=True)
    shutil.copytree(ROOT / "rtl/data", build.parent / "rtl/data", dirs_exist_ok=True)
    simulate.BUILD = build
    sources = simulate.sources()
    old = ROOT / "rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v"
    simulate.sources = lambda: [p for p in sources if p != old]
    if not (build / "work").exists():
        simulate.invoke("vlib", "work")
    if variant == "reference":
        simulate.sources = lambda: sources
    elif variant in {"write_window_mul","write_window_hybrid","write_window_guarded"}:
        from integrate_windows import generate
        core,seq = generate(variant)
        schedule = ROOT/"rtl/kem/hqc_kem_seq_fast.v"
        simulate.sources = lambda: [seq if p==schedule else p for p in sources if p!=old]
        simulate.invoke("vlog","-sv",HERE/"hqc_window_slot_bank.sv")
        simulate.invoke("vlog","-vlog01compat",core)
    elif variant in {"phase4","wide","single","gather","compact","burst","gather64","gather32","chunk","chunk32","fold512","ring512"}:
        module="hqc_mul_"+(variant if variant in {"phase4","single","gather","chunk"} else "wide")
        if variant=="chunk32": module="hqc_mul_chunk"
        if variant in {"compact","burst","gather64","gather32"}: module="hqc_mul_gather"
        code = (HERE / (module+".sv")).read_text("utf-8-sig")
        if variant=="compact": code=code.replace("DIGIT=128","DIGIT=64").replace("COMPACT=0","COMPACT=1")
        if variant=="burst": code=code.replace("DIRECT_RETIRE=0","DIRECT_RETIRE=1")
        if variant in {"gather64","gather32"}: code=code.replace("DIGIT=128","DIGIT="+variant[6:])
        if variant=="chunk32": code=code.replace("CHUNK_BITS=64","CHUNK_BITS=32")
        if variant in {"fold512","ring512"}:
            from integrate_windows import replace_once
            schedule = ROOT/"rtl/kem/hqc_kem_seq_fast.v"
            seq = build/"wide_seq.v"
            # Reconstruct the experimental clock only for archived two-clock variants.
            clock = ROOT/"rtl/platform/clock/hqc_sdp_clock.v"
            simulate.invoke("vlog","-vlog01compat",clock)
            history = replace_once(schedule.read_text(encoding="utf-8"),"wire vectors_ready = rst_n;",
                "wire vectors_ready, clk_fast; hqc_sdp_clock u_trial_clk(.clk(clk), .rst_n(rst_n), "
                ".clk_fast(clk_fast), .rst_fast(), .ready(vectors_ready));")
            seq.write_text(replace_once(history,".start(mul_start_q),",
                                        ".clk_fast(clk_fast), .start(mul_start_q),"),encoding="utf-8")
            simulate.sources = lambda: [seq if p==schedule else p for p in sources if p!=old]
            code=replace_once(code,"WINDOW_MODE=1, FOLD512=0)","WINDOW_MODE=1, FOLD512="+("1" if variant=="fold512" else "2")+")")
            simulate.invoke("vlog","-sv",HERE/"hqc_fold512_accum.sv",HERE/"hqc_ring512_accum.sv")
        source = build / "candidate.sv"
        source.write_bytes(code.replace("module "+module+" #", "module hqc_sparse_mul_b128_l8 #").encode())
        simulate.invoke("vlog", "-sv", *([HERE/"prealign_bank.sv"] if variant=="phase4" else []), source)
    elif variant == "coarse_first":
        simulate.invoke("vlog", "-vlog01compat", ROOT / "build/arch_trials/coarse_first.v")
    else:
        from prepare import four_adapter
        files = four_adapter()
        simulate.invoke("vlog", "-sv", "+define+HQC_SHARED_FUNNEL", HERE / "hqc_retire_ram16.sv", *files)
    if interleave:
        # Exercise ready/valid arbitration through the real host ports with the KAT key.
        from integrate_windows import replace_once
        bench = "tb_hqc51_encaps.sv"
        source = (ROOT/"tb"/bench).read_text(encoding="utf-8")
        source = replace_once(source,"logic [63:0] key_data;","logic [63:0] key_data; logic ct_valid=0; int stalls=0;")
        source = replace_once(source,".ct_valid(1'b0)",".ct_valid(ct_valid)")
        source = replace_once(source,"key_data='0;","""key_valid=0; ct_valid=1;
                do begin @(posedge clk); if(!ct_ready) stalls++; end while(!ct_ready);
                @(negedge clk); ct_valid=0;
                key_data='0;""")
        source = replace_once(source,"do @(posedge clk); while (!key_ready);","""do begin
                    @(posedge clk); if(!key_ready) stalls++;
                end while(!key_ready);""")
        source = replace_once(source,"key_valid=0; key_last=0; start=1;","""$display("INTERLEAVED HOST stalls=%0d",stalls);
            key_valid=0; key_last=0; start=1;""")
        local = build/"host_encaps.sv"
        local.write_text(source,encoding="utf-8")
        simulate.INFO["testbench_files"] = [str(local) if x==bench else x for x in simulate.INFO["testbench_files"]]
    failed = []
    for op in (("encaps",) if interleave else ("keygen", "encaps", "decaps")):
        args = SimpleNamespace(decoder_stress=False, compile_only=False, vectors=None,
                               cases=cases, first_case=0, operation=op)
        try:
            simulate.run(args)
        except SystemExit as exc:
            print(exc, flush=True)
            failed.append(op)
    if failed:
        raise SystemExit("KEM gates failed: " + ", ".join(failed))


def data_only(variant):
    """Keep data/FO checks; skip the release-cycle and commit-observation checks."""
    build = ROOT / "build/arch_trials" / variant / "run"
    simulate.BUILD = build
    defines = ["+define+" + item for item in simulate.INFO["tb_defines"]]
    for op, deadline in (("keygen",2000), ("encaps",5000), ("decaps",8000)):
        name = "tb_hqc51_" + op
        test = (ROOT/"tb"/(name+".sv")).read_text("utf-8")
        check = f"cycles!={deadline} || "
        if test.count(check) != 1:
            raise ValueError(f"Unexpected deadline check in {name}")
        if op=="encaps":
            test=test.replace("if (late_commit || commit_edge<0)", "if (late_commit)")
        if op=="decaps":
            test=test.replace(check+"commit_edge<0", check+"late_commit")
        diag = name + "_data_check"
        src = build / (diag+".sv")
        src.write_bytes(test.replace(check, "").replace("module "+name+";", "module "+diag+";").encode())
        simulate.invoke("vlog", "-sv", *defines, src)
        log = build / (diag+".log")
        simulate.invoke("vsim", "-c", "-quiet", "work."+diag, "work.glbl",
                        "+vectors="+(ROOT/"tb/vectors_v51").as_posix(), "+cases=1",
                        "-do", "run -all; quit -f", "-l", log)
        result = log.read_text(errors="replace")
        if f"HQC51 {op.upper()} PASS: cases=1 " not in result or "# Errors: 0," not in result:
            raise SystemExit(f"Data check failed: {log}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("variant", choices=("reference","four", "phase4","wide","single","gather","compact","burst","gather64","gather32","chunk","chunk32","fold512","ring512", "coarse_first","write_window_mul","write_window_hybrid","write_window_guarded"))
    parser.add_argument("--cases", type=int, choices=range(1,101),default=1)
    parser.add_argument("--interleaved-host",action="store_true",help="Encaps case with alternating host ciphertext and key beats.")
    parser.add_argument("--data-only", action="store_true", help="Requires a prior strict run.")
    args = parser.parse_args()
    if args.interleaved_host and (args.variant not in {"reference","write_window_guarded"} or args.data_only or args.cases!=1):
        parser.error("--interleaved-host requires reference or write_window_guarded with one strict case")
    if args.data_only:
        data_only(args.variant)
    else:
        run(args.variant,args.cases,args.interleaved_host)
