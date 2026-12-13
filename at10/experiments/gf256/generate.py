"""Generate a three-level Karatsuba GF(256) multiplier and linear XOR sharing."""
import collections
import pathlib

HERE=pathlib.Path(__file__).resolve().parent
terms=[]
def mul(a,b):
    if len(a)==1:
        k=len(terms);terms.append((a[0],b[0]));return [{k}]
    h=len(a)//2
    lo=mul(a[:h],b[:h]);hi=mul(a[h:],b[h:])
    mid=mul([x^y for x,y in zip(a[:h],a[h:])],[x^y for x,y in zip(b[:h],b[h:])])
    out=[set() for _ in range(2*len(a)-1)]
    for i in range(len(lo)):
        out[i]^=lo[i];out[i+2*h]^=hi[i]
        out[i+h]^=mid[i]^lo[i]^hi[i]
    return out
poly=mul([1<<i for i in range(8)],[1<<i for i in range(8)])
for i in range(14,7,-1):
    for bit in [0,2,3,4]:poly[i-8+bit]^=poly[i]
outputs=poly[:8]
extra=[]
while True:
    pairs=collections.Counter()
    for row in outputs:
        ordered=sorted(row)
        for i,x in enumerate(ordered):
            for y in ordered[i+1:]:pairs[x,y]+=1
    if not pairs:break
    pair,count=pairs.most_common(1)[0]
    if count<2:break
    index=len(terms)+len(extra);extra.append(pair)
    for row in outputs:
        if set(pair)<=row:row.difference_update(pair);row.add(index)
def expr(mask,source):return ' ^ '.join(f'{source}[{i}]' for i in range(8) if mask>>i&1)
lines=['// 作用：以三级 Karatsuba 的 27 个双线性乘积计算 GF(256)，模多项式为 0x11d。\n',
'// 迭代：AT10 第一轮有限域算子实验；线性输出网络共享重复 XOR，不改变接口或时延。\n',
'module gf256_mul(input wire [7:0] a,b, output wire [7:0] p);\n']
for k,(a,b) in enumerate(terms):lines.append(f'wire t{k}=({expr(a,"a")}) & ({expr(b,"b")});\n')
for j,(x,y) in enumerate(extra):lines.append(f'wire t{len(terms)+j}=t{x} ^ t{y};\n')
for j,row in enumerate(outputs):lines.append(f'assign p[{j}]='+' ^ '.join(f't{k}' for k in sorted(row))+';\n')
lines.append('endmodule\n');(HERE/'gf256_mul_karatsuba.v').write_text(''.join(lines),encoding='utf8')
print('nonlinear terms',len(terms),'shared XORs',len(extra))
