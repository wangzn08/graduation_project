#!/usr/bin/env python3
"""After samples.py, run python3 at10/experiments/ring/reuse/samples_pair.py.

Icarus regression of the residue pairer. Every p in all three rings, all
weights 0..150, 600 reference supports and worst-case occupancy patterns.
For optional XC7 mapping pass --map with yosys or yowasp-yosys on PATH.
"""
import argparse
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
import random
import shutil
import subprocess
from samples import HERE, OUT, PARAMETERS
from samples_model import choose, worst_support

RTL = HERE / "rtl/shared/multiplier/hqc_residue_pair.sv"
BUILD = OUT / "pair"
N_BLOCKS = {1: 19, 3: 38, 5: 61}


def expected(level, p):
    # Independent of the RTL reciprocal and the model's bisect search.
    n = PARAMETERS[level][0]
    K = N_BLOCKS[level]
    pending = {}
    pairs = []
    for x in p:
        k = x*K // n
        z, r = divmod(x - (k*n+K-1)//K, 64)
        if z in pending:
            pairs.append((z, *pending.pop(z), k, r, 1))
        else:
            pending[z] = k, r
    pairs.extend((z, *pending[z], 0, 0, 0) for z in sorted(pending))
    if len(pairs) > min(len(p), (len(p)+15)//2):
        raise ValueError("pair budget exceeded")
    for z, k0, r0, k1, r1, two in pairs:
        yield ((1 << 29) | (z << 25) | (k0 << 19) | (r0 << 13) |
               (k1 << 7) | (r1 << 1) | two)


def tests():
    rng = random.Random(0x485143)
    for level, (n, wy, wr) in PARAMETERS.items():
        for w in range(151):
            yield level, rng.sample(range(n), w), "random"
        # Consecutive same-bin hits and the boundaries of every short block.
        for start in range(0, n, 150):
            yield level, list(range(start, min(start+150, n))), "sweep"
        c, _ = choose(n, (wy, wr), 1024, "balanced")
        if c.K != N_BLOCKS[level] or c.P != 64:
            raise ValueError("geometry changed")
        for w in range(151):
            yield level, worst_support(c, c.boundaries(), w), "worst"
    for s in json.loads((OUT / "samples.json").read_text()):
        yield s["level"], s["positions"], "reference"


TB = r"""
module tb_residue_pair;
    reg clk=0, rst_n=0, put=0, start=0;
    reg [1:0] mode=0;
    reg [7:0] slot=0, weight=0;
    reg [15:0] position=0;
    reg [6:0] addr=0;
    wire [3:0] z;
    wire [5:0] k0,k1,r0,r1;
    wire two,active;
    wire [29:0] actual={active,z,k0,r0,k1,r1,two};
    hqc_residue_pair dut(.*);
    always #5 clk=~clk;
    integer f, cases, j, i, w, m, gap, wait_edges, groups, base;
    reg [29:0] wanted[0:127];
    reg [15:0] sample_pos;
    initial begin
        f=$fopen("stim.txt","r");
        if (!f || $fscanf(f,"%d",cases)!=1) $fatal(1,"stimulus");
        repeat (3) @(negedge clk);
        rst_n=1;
        for (j=0; j<cases; j=j+1) begin
            if ($fscanf(f,"%d%d%d%d",m,w,groups,wait_edges)!=4) $fatal(1,"header");
            mode=m; weight=w;
            for (i=0; i<w; i=i+1) begin
                if ($fscanf(f,"%d%d",sample_pos,gap)!=2) $fatal(1,"input");
                put=0; position='x; slot='x;
                repeat (gap) @(negedge clk);
                position=sample_pos; put=1; slot=i;
                @(negedge clk);
            end
            put=0; start=1; position='x; slot='x;
            @(negedge clk);
            start=0;
            repeat(wait_edges) @(negedge clk);
            for (i=0; i<128; i=i+1) begin
                wanted[i]=0;
                if (i<groups) if ($fscanf(f,"%h",wanted[i])!=1) $fatal(1,"expected");
            end
            for (i=0; i<128; i=i+1) begin
                // Read the last valid item first, checking the exact deadline.
                base=(i+groups+127)%128;
                addr=base; #1;
                if (actual !== wanted[base])
                    $fatal(1,"case %d w=%d addr=%d got=%h expected=%h",
                           j,w,base,actual,wanted[base]);
            end
            @(negedge clk);
        end
        $display("PAIR PASS cases=%0d", cases);
        $finish;
    end
endmodule
"""


def simulate(tag, sources, count):
    subprocess.run(["iverilog", "-g2012", "-s", "tb_residue_pair", "-o", tag+".vvp",
                    "tb.sv", *sources], cwd=BUILD, check=True)
    sim = subprocess.run(["vvp", tag+".vvp"], cwd=BUILD, text=True, stdout=subprocess.PIPE)
    (BUILD / (tag+".log")).write_text(sim.stdout)
    if sim.returncode or f"PAIR PASS cases={count}" not in sim.stdout:
        raise RuntimeError(sim.stdout)
    print(tag, sim.stdout.splitlines()[0], flush=True)


def map_pairer(cells):
    tool = shutil.which("yosys") or shutil.which("yowasp-yosys")
    if not tool:
        raise RuntimeError("Missing yosys or yowasp-yosys")
    if cells is None:
        if shutil.which("yosys-config"):
            data = subprocess.check_output(["yosys-config", "--datdir"], text=True).strip()
            cells = Path(data) / "xilinx/cells_sim.v"
        else:
            cells = next(Path(tool).parent.parent.glob(
                "lib/python*/site-packages/yowasp_yosys/share/xilinx/cells_sim.v"))
    shutil.copy(RTL, BUILD / RTL.name)
    script = (f"read_verilog -sv {RTL.name}; synth_xilinx -family xc7 "
              "-top hqc_residue_pair -noiopad -noclkbuf; check -assert; "
              "tee -o stat.json stat -json; write_verilog -noattr net.v")
    with (BUILD / "map.log").open("w") as log:
        subprocess.run([tool, "-p", script], cwd=BUILD, check=True,
                       stdout=log, stderr=subprocess.STDOUT)
    return ["net.v", cells.resolve()]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--map", action="store_true")
    parser.add_argument("--cells", type=Path)
    args = parser.parse_args()
    BUILD.mkdir(exist_ok=True, parents=True)
    out = BUILD / "stim.txt"
    cases = list(tests())
    counts = defaultdict(int)
    rng = random.Random(51)
    with out.open("w") as f:
        print(len(cases), file=f)
        for i, (level, p, kind) in enumerate(cases):
            counts[kind] += 1
            groups = list(expected(level, p))
            print(level//2, len(p), len(groups), 120 if i % 11 == 0 else 20, file=f)
            for x in p:
                print(x, rng.randrange(4) if i % 5 == 0 else 0, file=f)
            for val in groups:
                print(f"{val:08x}", file=f)
    (BUILD / "tb.sv").write_text(TB)
    simulate("pair", [RTL], len(cases))
    summary = dict(coverage=dict(counts), tests=len(cases),
                   rtl_sha256=sha256(RTL.read_bytes()).hexdigest(),
                   stimulus_sha256=sha256(out.read_bytes()).hexdigest(),
                   sweep_positions=sum(len(p) for _, p, kind in cases if kind=="sweep"))
    if args.map:
        simulate("mapped", map_pairer(args.cells), len(cases))
        stats = json.loads((BUILD / "stat.json").read_text())
        summary.update(mapped_tests=len(cases), tool=stats["creator"],
                       cells=stats["design"]["num_cells_by_type"])
    (BUILD / "result.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(summary)


if __name__ == "__main__":
    main()
