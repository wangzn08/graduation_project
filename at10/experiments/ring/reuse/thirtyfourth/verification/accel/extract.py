"""从实际编译的两份快照中提取原样逻辑，构造组合与有限流水线比较。"""
from pathlib import Path
from common import require,rtl_files
from vector import replace


HERE=Path(__file__).resolve().parent
PROOFS=('hash','coarse','fine')


def cut(s,begin,end):
    a=s.index(begin)
    return s[a:s.index(end,a)]


def fine(s,kind):
    params=cut(s,'    localparam integer LOW=', '    wire [15:0] pos')
    start='    reg [WINDOW-1:0] merged;' if kind=='original' else '    reg [756:0] merged;'
    body=cut(s,start,'    // synthesis translate_off')
    return f"""module {kind}_fine(
    input wire clk,input wire [767:0] x,y,input wire [1:0] ctrl,
    input wire [3:0] first,last,output wire [741:0] aligned
);
    localparam integer GROUPED=1;
{params}
    wire [767:0] shifted[0:1];
    wire [1:0] fix[5:LAST];
    wire [3:0] fine[5:11];
    assign shifted[0]=x;
    assign shifted[1]=y;
    assign fix[LAST]=ctrl;
    assign fine[10]=first;
    assign fine[11]=last;
{body}
endmodule
"""


def inputs(trial):
    files={name:(HERE/name).read_text() for name in
           ['cells.sv',*[p+e for p in PROOFS for e in ('.sv','.ys')]]}
    for kind,src in [('original',trial/'snapshot'),('vector',trial/'fast/snapshot')]:
        rtl={Path(name).name:(src/name).read_text() for name in rtl_files(src)}
        s=rtl['hqc_six_select.sv']
        r=rtl['hqc_keccak_round.v']
        c=s[s.index('module hqc_six_coarse('):]
        if kind=='vector':
            c=replace(c,'module hqc_six_coarse(','module vector_coarse(')
            r=replace(r,'module hqc_keccak_round (','module vector_round (')
        files[kind+'.v']=r
        files[kind+'_fine.sv']=fine(s,kind)
        files[kind+'_coarse.sv']=c
        files[kind+"_carry.sv"]=accumulator(rtl["hqc_six_product.sv"],kind)
    files["tb_cells.sv"]=unisim(files)
    return files


def accumulator(s,kind):
    require('localparam integer WIDTH=742;' in s,'carry width')
    start=('    generate for(genvar g=0;g<WIDTH;g=g+2)begin: combine' if kind=='original'
           else '    assign sum=acc ^ pair_xor;')
    end='    end endgenerate' if kind=='original' else start
    i=s.index(start)
    body=s[i:s.index(end,i)+len(end)]
    return f"""module {kind}_carry(
    input wire [741:0] acc,pair_xor,output wire [741:0] sum
);
    localparam integer WIDTH=742;
{body}
endmodule
"""


def unisim(files):
    import re
    text='\n'.join(files[s] for s in ['original.v','original_coarse.sv'])
    masks=re.findall(r"(LUT6(?:_2)?)\s*#\(\.INIT\((64'h[0-9A-Fa-f]{16})\)\)",text)
    require(len(masks)==len(re.findall(r'\bLUT6(?:_2)?\s*#',text)), 'nonliteral INIT')
    combos=sorted(set(masks))
    wires=[]
    checks=[]
    for n,(name,mask) in enumerate(combos):
        width=1 if name=='LUT6' else 2
        wires.append(f'wire [{width-1}:0] real{n},model{n};')
        for prefix,out in [('','real'),('model_','model')]:
            pins=','.join(f'.I{j}(bits[{j}])' for j in range(6))
            tail=f'.O({out}{n})' if width==1 else f'.O5({out}{n}[0]),.O6({out}{n}[1])'
            wires.append(f'{prefix}{name} #(.INIT({mask})) {out}_{n}({pins},{tail});')
        checks.append(f'if((^real{n})===1\'bx||real{n}!==model{n})$fatal(1,"LUT {n} %d",i);')
    model=files['cells.sv'].replace('module LUT6','module model_LUT6')
    bench=(HERE/'cells_test.sv').read_text()
    bench=replace(bench,'// LUTS','\n    '.join(wires))
    bench=replace(bench,'// CHECKS','\n            '.join(checks))
    bench=replace(bench,'COUNT',str(len(combos)))
    return model+bench
