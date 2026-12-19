"""第34轮。仅在临时仿真副本中用等宽位向量表达原组合运算，保留寄存器边界。"""
from pathlib import Path
import re
import sys

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from common import BENCH, LIST, require, rtl_files


def replace(s,old,new,count=1):
    require(s.count(old)==count,old)
    return s.replace(old,new)


def packed_hash(s):
    s=replace(s,'if (PACKED_UPDATE) begin', "if (1'b0) begin",3)
    s=replace(s,'else if (FUSED_CHI) begin', "else if (1'b0) begin")
    s=replace(s,'if (!PACKED_UPDATE && (LANE == 0))','if (LANE == 0)')
    s=replace(s,'else if (!PACKED_UPDATE) begin : g_plain','else begin : g_plain')
    return replace(s,'assign state_out[64 * LANE+:64] = chi[LANE]',
                   'assign state_out[64 * LANE+:64] = (!permute && LANE<17) ? '
                   '(a[LANE] ^ absorb_data) : chi[LANE]',2)


def carry(s):
    start=s.index('    generate for(genvar g=0;g<WIDTH;g=g+2)begin: combine')
    end=s.index('    end endgenerate',start)+len('    end endgenerate')
    return s[:start]+'    assign sum=acc ^ pair_xor;'+s[end:]


def shift(s):
    begin=s.index('    reg [WINDOW-1:0] merged;')
    end=s.index('    // synthesis translate_off',begin)
    s=s[:begin]+"""
    initial if(GROUPED!=1)$fatal(1,"grouping");
    reg [756:0] merged;
    reg [753:0] partial;
    always @(posedge clk) begin
        merged <= (fix[LAST][0] ? (shifted[0] >> 6) : shifted[0]) ^
                  (fix[LAST][1] ? (shifted[1] >> 5) : shifted[1]);
        partial <= merged >> fine[10][1:0];
    end
    assign aligned = partial >> {fine[11][3:2],2'b00};
""" + s[end:]
    p=s.index('    function automatic [3:0] two_of_four')
    return s[:p]+"""
    reg [5:0] amount;
    reg active;
    reg [767:0] capture, stage;
    always @(posedge clk) begin
        amount <= turn>=48 ? turn-6'd48 : turn;
        active <= enable;
        capture <= active ? ({banks,banks} >> {amount,4'b0}) : 0;
        stage <= capture;
    end
    assign shifted=stage;
endmodule
"""


def render(src):
    """核对实例实参，避免在不同参数下误用本轮局部证明。"""
    names=rtl_files(src)
    files={name:(src/name).read_text() for name in [LIST,BENCH,*names]}
    pipeline={'hqc_keccak_round.v':packed_hash, 'hqc_six_select.sv':shift, 'hqc_six_product.sv':carry}
    for name in pipeline:
        require(sum(Path(p).name==name for p in names)==1,name)
    design='\n'.join(files[name] for name in names)
    stripped=re.sub(r'/\*.*?\*/|//[^\n]*','',design,flags=re.S)
    compact=re.sub(r'\s+','',stripped)
    require(compact.count('hqc_keccak_round')==2 and
            'hqc_keccak_round#(.FUSED_CHI(0),.PACKED_UPDATE(1))core(' in compact,
            'Keccak instance outside proof')
    require(compact.count('hqc_six_select')==2 and 'hqc_six_selectjoint(' in compact and
            'modulehqc_six_select#(parameterintegerGROUPED=1)' in compact,
            'rotation instance outside proof')
    require('defparam' not in stripped,'unsupported parameter override')
    for name in names:
        action=pipeline.get(Path(name).name)
        if action:
            files[name]=action(files[name])
    return files


def generate(src,dest):
    dest.mkdir(parents=True)
    for name,text in render(src).items():
        result=dest/name
        result.parent.mkdir(exist_ok=True,parents=True)
        result.write_text(text)
