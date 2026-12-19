"""Generate the field inverse lookup for modulus 0x11b, with zero mapped to zero."""
from pathlib import Path
import sys

def times(a,b):
    value=0
    for i in range(8):
        if b>>i&1:value^=a
        a=(a<<1)^(283 if a&128 else 0)
    return value

def model():
    lines=['// 第十四轮：GF(256) 逆元表。零分母对应零修正。','module hqc_rs_inverse(input wire [7:0] value,output reg [7:0] result);',
           '    always @* case(value)']
    for a in range(1,256):
        b,=(b for b in range(1,256) if times(a,b)==1)
        lines.append(f"        8\'h{a:02x}: result=8\'h{b:02x};")
    return '\n'.join(lines+['        default: result=0;','    endcase','endmodule',''])
if __name__=='__main__':
    path=Path(__file__).resolve().parent/'rtl/decaps/decoding/rs/hqc_rs_inverse.sv'
    if '--write' in sys.argv:path.write_text(model())
    if path.read_text()!=model():raise ValueError('inverse LUT')
