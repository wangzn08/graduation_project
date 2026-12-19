// 第三十六轮。以 inner_done 释放环乘器。独立输出 decoding 标志，RS 尾段仅允许发起密钥重建。
// 第三十四轮。三档共享六库双路环乘。
// 第十四轮：RM 输出直接送流式 RS，解密以最后一个纠正消息字节完成为准。
// 作用：在三档算术通路上增加共享 RM 译码。解密残差与译码符号同时对外可见。
// 第九轮：译码尾部未排空时不接收新命令，前两种命令的时序不变。
module hqc_tri_receive(
    input wire clk,rst_n,start,resident, output reg decoding,input wire [1:0] mode,op,
    output wire cmd_ready,second,
    input wire pos_valid, input wire [15:0] position, output wire pos_ready,
    input wire in_valid, input wire [127:0] dense,addend, output wire [8:0] add_addr, input wire [7:0] message,
    output wire in_ready,
    output wire out_valid,output wire [1:0] kind,output wire [8:0] address,output wire [127:0] result,
    output wire msg_valid,output wire [4:0] msg_addr,output wire [7:0] msg_byte,
    output wire rm_valid,output wire [7:0] rm_symbol,output wire done
);
    wire inner_ready,inner_done,last,rs_last;
    assign cmd_ready=inner_ready && (!decoding || op==0);
    wire req=start && cmd_ready;
    wire dec=req && op==2;
    always @(posedge clk) begin
        if(!rst_n || rs_last) decoding<=0;
        else if(dec) decoding<=1;
    end
    hqc_tri_pke path(
        .start(req),.cmd_ready(inner_ready),.done(inner_done),.*);
    hqc_tri_rm rm(.clk(clk),.rst_n(rst_n),.start(dec),.mode(mode),
        .take(out_valid && kind==3),.data(result),.valid(rm_valid),.symbol(rm_symbol),.last(last));
    hqc_rs_forward rs(.clk(clk),.rst_n(rst_n),.start(dec),.mode(mode),.give(rm_valid),
        .symbol(rm_symbol),.valid(msg_valid),.address(msg_addr),.octet(msg_byte),.last(rs_last));
    assign done=inner_done;
endmodule
