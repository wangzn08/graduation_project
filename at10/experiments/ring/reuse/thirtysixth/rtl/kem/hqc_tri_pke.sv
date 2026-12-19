// 第三十六轮。重加密首乘保留 h，仅经握手装入消息字节。第二乘仍使用 s 和原 r2。
// 第三十四轮。三档共享六库双路环乘。
// 第十五轮：三档共享逐行乘法和快速编码器，加密两乘之间保留支撑。
// op 0 产生 s，1 自动连续产生 u、v，2 产生送译码器的残差。加数由外部同步读口按结果索引提供。
// 加密只接收一次 r2，前 K 个 u 输入字额外携带各一个消息字节。输出不支持背压。
module hqc_tri_pke(
    input wire clk,rst_n,start,resident,input wire [1:0] mode,op,
    output wire cmd_ready, output reg second,
    input wire pos_valid, input wire [15:0] position, output wire pos_ready,
    input wire in_valid, input wire [127:0] dense,addend, output wire [8:0] add_addr, input wire [7:0] message,
    output wire in_ready,
    output reg out_valid,output reg [1:0] kind,output reg [8:0] address,output reg [127:0] result,
    output reg done
);
    reg active,launch,enc,dec;
    reg [1:0] family;
    reg [7:0] weight;
    reg [8:0] tail;
    reg [127:0] mask;
    wire req=start && cmd_ready;
    assign cmd_ready=rst_n && !active && mode!=3 && op!=3;
    wire valid,complete;
    wire [8:0] ra;
    wire [127:0] value;
    wire next_phase=complete && enc && !second;
    wire trunc_out=dec || second;
    // 第四版。给主向量一个流水寄存器，阻断块 RAM 至六库写口的组合路径。
    wire take=in_ready && in_valid;
    wire ready;
    reg [8:0] accepted;
    reg end_input, buffered;
    reg [127:0] block;
    reg reuse_h;
    reg [4:0] last_msg;
    // 先前的 h 仍在六库中。首乘只经原输入握手取 K 个消息字节，不再发送稠密字。
    wire message_only = reuse_h && !second && active;
    assign in_ready=(ready || message_only) && !end_input;
    always @(posedge clk) begin
        buffered <= rst_n && take && !message_only;
        if(!rst_n || req || next_phase) begin
            accepted<=0;
            end_input<=0;
        end else if(take) begin
            end_input<=message_only ? accepted[4:0]==last_msg : accepted==tail;
            accepted<=accepted+1'b1;
        end
        block<=dense;
    end
    wire emit=valid && !(trunc_out && ra==tail);
    wire last=complete && !next_phase;
    wire enc_ready;
    wire [127:0] encoded;
    (* keep_hierarchy="yes" *) hqc_six_product mul(
        .clk(clk),.rst_n(rst_n),.start(launch || next_phase),.keep(next_phase),.resident(reuse_h && !next_phase),
        .mode(family),.weight(weight),.position(position),
        .put(pos_valid),.put_ready(pos_ready),.in_ready(ready),.in_valid(buffered),.in_word(block),
        .out_valid(valid),.out_addr(ra),.out_word(value),.done(complete),.busy()
    );
    hqc_tri_encode code(.clk(clk),.rst_n(rst_n),.start(req && op==1),.mode(mode),
        .take(take && enc && !second),.data(message),.advance(emit && second),
        .ready(enc_ready),.encoded(encoded));
    always @(posedge clk) begin
        if(!rst_n) begin
            active<=0;launch<=0;second<=0;enc<=0;dec<=0;
        end else begin
            launch<=req;
            if(req) begin
                family<=mode;
                reuse_h<=resident;
                last_msg<=mode==0 ? 15 : mode==1 ? 23 : 31;
                weight<=op==1 ? (mode==0 ? 76 : mode==1 ? 114 : 150) :
                                (mode==0 ? 67 : mode==1 ? 101 : 132);
                tail<=mode==0 ? 138 : mode==1 ? 280 : 450;
                mask<=mode==0 ? 128'h1f : mode==1 ? 128'h7ff : 128'h1fffffffff;
                active<=1;second<=0;enc<=op==1;dec<=op==2;
            end else begin
                if(next_phase) begin second<=1;end
                if(done) active<=0;
            end
        end
    end
    // 二版。乘积输出索引直接读原位图或密文，复用外部同步读口。
    assign add_addr=ra;
    reg [127:0] value_q,code_q;
    reg [8:0] index_q;
    reg [1:0] kind_q;
    reg valid_q,last_q,tail_q;
    always @(posedge clk) begin
        value_q<=value;
        code_q<=second ? encoded : 0;
        tail_q<=ra==tail;
        index_q<=ra;
        kind_q<=dec ? 3 : second ? 2 : enc ? 1 : 0;
        valid_q<=rst_n && emit;
        last_q<=rst_n && last;
        result<=(value_q^addend^code_q)&(tail_q ? mask : {128{1'b1}});
        address<=index_q;kind<=kind_q;
        out_valid<=rst_n && valid_q;
        done<=rst_n && last_q;
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n) begin
        if(next_phase && reuse_h && !end_input) $fatal(1,"message incomplete");
        if(message_only && buffered) $fatal(1,"resident h write");
        if(buffered && !ready) $fatal(1,"stalled dense pipe");
        if(second && emit && !enc_ready) $fatal(1,"encoding not ready");
        if(second && pos_ready) $fatal(1,"unexpected second support load");
    end
    // synthesis translate_on
endmodule
