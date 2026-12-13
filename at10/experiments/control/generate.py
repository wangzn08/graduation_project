"""Emit explicit one-hot state control while keeping encoded simulation probes."""
import pathlib
import re

HERE=pathlib.Path(__file__).resolve().parent
ROOT=HERE.parents[1]
source=ROOT/'rtl/kem/hqc_kem_seq_fast.v'
baseline=HERE/'baseline_seq.v'
if not baseline.exists():baseline.write_bytes(source.read_bytes())
text=baseline.read_text(encoding='utf8')
text=text.replace('reg [6:0] state_q;', '''// 迭代：AT10-CTRL1 显式 65 位独热控制，编码 state_q 仅供现有观测接口使用。
    (* fsm_encoding="none" *) reg [65:0] state_onehot_q;
    reg [6:0] state_q;
    integer state_probe;
    always @(*) begin
        state_q=0;
        for(state_probe=0;state_probe<66;state_probe=state_probe+1)
            if(state_onehot_q[state_probe]) state_q=state_q | state_probe[6:0];
    end''')
text=re.sub(r"(?m)(^\s*|:\s*)state_q\s*<=([^;]+);",lambda m:m[1]+"state_onehot_q <="+re.sub(r"7'd(\d+)",lambda n:f"66'd{1<<int(n[1])}",m[2])+";",text)
# State-local cases become reverse-case one-hot tests. Retain other nested cases.
start=0
while True:
    match=re.search(r'case\s*\(state_q\)',text[start:])
    if not match:break
    a=start+match.start();b=start+match.end();depth=1
    for token in re.finditer(r'\b(?:case|casex|casez|endcase)\b',text[b:]):
        depth+=-1 if token[0]=='endcase' else 1
        if depth==0:end=b+token.end();break
    segment=text[b:end]
    segment=re.sub(r"(?m)^(\s*)((?:7'd\d+\s*,\s*)*7'd\d+)\s*:",lambda m:m[1]+', '.join('state_onehot_q['+n+']' for n in re.findall(r"7'd(\d+)",m[2]))+':',segment)
    replacement="case (1'b1)"+segment
    text=text[:a]+replacement+text[end:];start=a+len(replacement)
text=re.sub(r"\bstate_q\s*(==|!=|>=|<=|>|<)\s*7'd(\d+)",lambda m:
    ('state_onehot_q['+m[2]+']' if m[1]=='==' else '!state_onehot_q['+m[2]+']' if m[1]=='!=' else
     '(|state_onehot_q['+str(65 if m[1] in ['>=','>'] else int(m[2])-(m[1]=='<'))+':'+str(int(m[2])+(m[1]=='>') if m[1] in ['>=','>'] else 0)+'])'),text)
if re.search(r'\bstate_q\s*<=',text):raise ValueError('Unconverted assignment')
text=text.replace('// 迭代：v5.1 源快照','// 迭代：AT10-CTRL1 控制状态独热化；v5.1 源快照',1)
(HERE/'onehot_seq.v').write_text(text,encoding='utf8')
print('generated onehot control; reverse cases',text.count("case (1'b1)"))
