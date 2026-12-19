// 第十五轮：三档共享逐行乘法和快速编码器，加密两乘之间保留支撑。
// op 0 产生 s，1 自动连续产生 u、v，2 产生送译码器的残差。dense 和 addend 同拍握手。
// 加密只接收一次 r2，前 K 个 u 输入字额外携带各一个消息字节。输出不支持背压。
module hqc_tri_pke #(parameter integer PAIRED=1)(
    input wire clk,rst_n,start,input wire [1:0] mode,op,
    output wire cmd_ready, output reg second,
    input wire pos_valid, input wire [15:0] position, output wire pos_ready,
    input wire in_valid, input wire [127:0] dense,addend, input wire [7:0] message,
    output wire in_ready,
    output reg out_valid,output reg [1:0] kind,output reg [8:0] address,output reg [127:0] result,
    output reg done
);
    reg active,launch,enc,dec;
    reg [1:0] family;
    reg [7:0] weight,slot;
    reg [8:0] wa,tail;
    reg [127:0] mask;
    wire req=start && cmd_ready;
    assign cmd_ready=rst_n && !active && mode!=3 && op!=3;
    wire valid,complete;
    wire [8:0] ra;
    wire [127:0] value;
    wire next_phase=complete && enc && !second;
    wire trunc_out=dec || second;
    wire take=in_ready && in_valid;
    wire emit=valid && !(trunc_out && ra==tail);
    wire last=complete && !next_phase;
    wire enc_ready;
    wire [127:0] encoded;
    hqc_map_keep #(.PAIRED(PAIRED)) mul(
        .clk(clk),.rst_n(rst_n),.start(launch || next_phase),.keep(next_phase),
        .mode(family),.weight(weight),.position(position),.slot(slot),
        .put(pos_valid),.put_ready(pos_ready),.in_ready(in_ready),.in_valid(in_valid),.in_word(dense),
        .out_valid(valid),.out_addr(ra),.out_word(value),.done(complete),.busy()
    );
    hqc_tri_encode code(.clk(clk),.rst_n(rst_n),.start(req && op==1),.mode(mode),
        .take(take && enc && !second),.data(message),.advance(emit && second),
        .ready(enc_ready),.encoded(encoded));
    always @(posedge clk) begin
        if(!rst_n) begin
            active<=0;launch<=0;second<=0;wa<=0;slot<=0;enc<=0;dec<=0;
        end else begin
            launch<=req;
            if(req) begin
                family<=mode;
                weight<=op==1 ? (mode==0 ? 76 : mode==1 ? 114 : 150) :
                                (mode==0 ? 67 : mode==1 ? 101 : 132);
                tail<=mode==0 ? 138 : mode==1 ? 280 : 450;
                mask<=mode==0 ? 128'h1f : mode==1 ? 128'h7ff : 128'h1fffffffff;
                active<=1;second<=0;wa<=0;slot<=0;enc<=op==1;dec<=op==2;
            end else begin
                if(take) wa<=wa+1'b1;
                if(pos_valid && pos_ready) slot<=slot+1'b1;
                if(next_phase) begin second<=1;wa<=0;end
                if(done) active<=0;
            end
        end
    end
    // 第 i 个加数与第 i 个乘积对齐。两个向量阶段分时使用同一块 512×128 存储。
    (* ram_style="block" *) reg [127:0] operand[0:511];
    reg [127:0] extra_q,value_q,code_q;
    reg [8:0] index_q;
    reg [1:0] kind_q;
    reg valid_q,last_q,tail_q;
    always @(posedge clk) begin
        if(take) operand[wa]<=addend;
        extra_q<=operand[ra];
        value_q<=value;
        code_q<=second ? encoded : 0;
        tail_q<=ra==tail;
        index_q<=ra;
        kind_q<=dec ? 3 : second ? 2 : enc ? 1 : 0;
        valid_q<=rst_n && emit;
        last_q<=rst_n && last;
        result<=(value_q^extra_q^code_q)&(tail_q ? mask : {128{1'b1}});
        address<=index_q;kind<=kind_q;
        out_valid<=rst_n && valid_q;
        done<=rst_n && last_q;
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n) begin
        if(take && valid && wa==ra) $fatal(1,"addend bank collision");
        if(second && emit && !enc_ready) $fatal(1,"encoding not ready");
        if(second && pos_ready) $fatal(1,"unexpected second support load");
    end
    // synthesis translate_on
endmodule
