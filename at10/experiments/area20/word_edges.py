"""Run the existing independent ring-product oracle with the one-word BRAM loader."""
import argparse
import random
from pathlib import Path
import subprocess

cli=argparse.ArgumentParser(description=__doc__)
cli.add_argument('candidate',type=Path)
cli.add_argument('width',type=int,choices=(128,256,384,512,1024))
args=cli.parse_args()
build=args.candidate.resolve()/'build/word_edges'
build.mkdir(parents=True,exist_ok=True)
repo=Path(__file__).resolve().parents[3]
source=repo/'latest/experiments/multiplier/tb_mul_phase4.sv'
tb=source.read_text(encoding='utf8').replace('.MAX_W(76),',f'.W({args.width}),.MAX_W(76),')
tb=tb.replace(' dut(.clk,.rst_n,.start,.weight,'," dut(.consumer_ready(1'b1),.clk,.rst_n,.start,.weight,")
tb=tb.replace('data_pipe[0][(7-b)*128+:128]<=operand[8*rows[(7-b)*6+:6]+b];',
              'data_pipe[0]<={8{operand[8*rows[(7-b)*6+:6]+b]}};').replace('cycles<4000','cycles<20000')
rtl=args.candidate.resolve()/'rtl/shared/multiplier/hqc_mul_fir_word.v'
if "input wire index_we" in rtl.read_text(encoding="utf8"):
    tb=tb.replace("wire [3:0] idx_group;", """reg index_we=0;
    reg [6:0] index_address;
    reg [14:0] index_data;""")
    tb=tb.replace(".idx_re,.idx_group,.idx_rdata(indices_word),",".index_we,.index_address,.index_data,")
    tb=tb.replace(".idx_rvalid(idx_valid),","")
    tb=tb.replace("idx_valid<={8{idx_re}};","")
    tb=tb.replace("if(idx_re) indices_word[(7-b)*15+:15]<=indices[8*idx_group+b];","")
    tb=tb.replace("operand[138][127:5]='1;", """operand[138][127:5]='1;
            for(int loc=w-1;loc>=0;loc--) begin
                @(negedge clk); index_we=1; index_address=loc; index_data=indices[loc];
            end
            @(negedge clk); index_we=0;""")
(build/'tb.sv').write_text(tb,encoding='utf8')
# Independent integer rotation (x^17669=1), including every eligible weight.
rng=random.Random(17669)
N=17669
mask=(1<<N)-1
def words(n):
    return ' '.join(format((n>>(128*i))&((1<<128)-1),'032x') for i in range(139))
with (build/'phase_products.txt').open('w',encoding='ascii') as out:
    for weight in range(77):
        n=rng.getrandbits(N)
        positions=[0,N-1,127,128,255,256,511,512][:weight]
        while len(positions)<weight:
            p=rng.randrange(N)
            if p not in positions: positions.append(p)
        rng.shuffle(positions)
        product=0
        for p in positions:
            product^=((n<<p)|(n>>(N-p)))&mask
        print(weight,words(n),*(format(p,'x') for p in positions),words(product),file=out)
if not (build/'work').exists():
    subprocess.run(['vlib','work'],cwd=build,check=True)
subprocess.run(['vlog','-sv','+define+EXPERIMENT_MUL=hqc_mul_fir_word','+define+EDGE_CASE_COUNT=77',
                '+define+CHECK_RESIDENT_WRITE',str(rtl),'tb.sv'],cwd=build,check=True)
subprocess.run(['vsim','-quiet','-c','work.tb_mul_phase4','-l','edges.log','-do','run -all; quit -f'],
               cwd=build,check=True)
log=(build/'edges.log').read_text(errors='replace')
if '# MULTIPLIER PASS cases=77' not in log or '# Errors: 0,' not in log:
    raise SystemExit('Incomplete word multiplier regression')
