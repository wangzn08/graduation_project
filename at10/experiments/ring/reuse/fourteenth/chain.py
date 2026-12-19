"""Extend the op=2 endpoint from RM bytes to the last corrected message byte."""
from pathlib import Path

def extend(inputs,edit):
    here=Path(__file__).resolve().parent
    rs=here/'rs'
    names=(rs/'rtl/sources.f').read_text()
    for f in names.splitlines():inputs[f]=(rs/f).read_text()
    inputs['rtl/sources.f']=names+inputs['rtl/sources.f']
    top='rtl/kem/hqc_tri_receive.sv'
    inputs[top]='// 第十四轮：RM 输出直接送流式 RS，解密以最后一个纠正消息字节完成为准。\n'+edit(inputs[top],
       ('output wire rm_valid,','output wire msg_valid,output wire [4:0] msg_addr,output wire [7:0] msg_byte,\n    output wire rm_valid,'),
       ('wire inner_ready,inner_done,last;', 'wire inner_ready,inner_done,last,rs_last;'),
       ('if(!rst_n || last) decoding<=0;', 'if(!rst_n || rs_last) decoding<=0;'),
       ('assign done=decoding ? last : inner_done;', '''hqc_rs_forward rs(.clk(clk),.rst_n(rst_n),.start(dec),.mode(mode),.give(rm_valid),
        .symbol(rm_symbol),.valid(msg_valid),.address(msg_addr),.octet(msg_byte),.last(rs_last));
    assign done=decoding ? rs_last : inner_done;'''))
    inputs['tb/tb_pke.sv']=edit(inputs['tb/tb_pke.sv'],
       ('wire rm_valid;', '''wire rm_valid;
    wire msg_valid;
    wire [4:0] msg_addr;
    wire [7:0] msg_byte;
    reg [255:0] recovered;
    integer nmsg,msg_len,rm_end;'''),
       ('nrm=0;last_z=0;peak=0;', 'nrm=0;last_z=0;peak=0;nmsg=0;rm_end=0;recovered=0;msg_len=level==1 ? 16 : level==3 ? 24 : 32;'),
       ('if(rm_valid)begin','''if(msg_valid)begin
                if(job!=2 || msg_addr!==msg_len-1-nmsg || ^msg_byte===1'bx)$fatal(1,"RS word");
                recovered[8*msg_addr+:8]=msg_byte;
                $display("M %0d %0d %02h",cycles,msg_addr,msg_byte);
                nmsg=nmsg+1;
            end else if(nmsg!=0)$fatal(1,"RS gap");
            if(rm_valid)begin
                rm_end=cycles;'''),
       ('if(out_valid||done||rm_valid)', 'if(out_valid||done||rm_valid||msg_valid)'),
       (' || !rm_valid)$fatal(1,"RM count");',' || nmsg!=msg_len || !msg_valid)$fatal(1,"RM/RS count");'),
       ('level,last_z,cycles,nrm);','level,last_z,rm_end,nrm);'),
       ('hard[8*i+:128]);','hard[8*i+:128]);\n                for(i=0;i<msg_len;i=i+16)$fdisplay(rp,"%032h",recovered[8*i+:128]);'))
    inputs['tb/oracle.c']=edit(inputs['tb/oracle.c'],
       ('    reed_solomon_decode(m,hard);','''    uint64_t decoded[4]={0};
    reed_solomon_decode(decoded,hard);
    receive((uint8_t*)m,PARAM_K);
    CHECK(!memcmp(m,decoded,PARAM_K));'''))
    return inputs
