// 第三十四轮：单域乘每拍发射一项，三阶段重叠，重复码输出前单独寄存符号。
// 第十五轮：FEED 预取首系数，COMMIT 写回同时预取下一系数，逐项保留独立乘法拍。
// 迭代 9：一套 GF(256) 乘法器分时更新三档 RS 校验字。在计算 u 时完成编码。
// 低次系数先输出。每次推进一个重复的 RM 字，按档次每个符号重复 3 或 5 次。
module hqc_tri_encode(
    input wire clk, rst_n, start, input wire [1:0] mode,
    input wire take, input wire [7:0] data,
    input wire advance, output reg ready, output wire [127:0] encoded
);
    localparam IDLE=0, LOAD=1, FEED=2, PRODUCT=3, COMMIT=4;
    reg [2:0] phase, rep, maxrep;
    reg [5:0] last, idx, dst, out_idx;
    reg [4:0] high, letter, out_msg;
    reg [1:0] sel;
    reg [7:0] gate, upper, prior, c, addend, symbol;
    reg [5:0] write_idx;
    reg commit;
    reg is_msg;
    (* ram_style="distributed" *) reg [7:0] msg[0:31];
    (* ram_style="distributed" *) reg [7:0] rem[0:63];
    wire [7:0] coeff;
    hqc_tri_generator lut(.mode(sel),.idx(idx),.coeff(coeff));
    // 第一拍完成无进位相乘，下一拍按 0x11b 约简。
    function automatic [14:0] multiply(input [7:0] a,b);
        integer i;
        begin
            multiply=0;
            for(i=0;i<8;i=i+1) multiply=multiply^({15{b[i]}}&({7'b0,a}<<i));
        end
    endfunction
    function automatic [7:0] reduce(input [14:0] raw);
        integer i;
        reg [14:0] t;
        begin
            t=raw;
            for(i=14;i>=8;i=i-1) t=t^({15{t[i]}}&(15'h11b<<(i-8)));
            reduce=t[7:0];
        end
    endfunction
    reg [14:0] product;
    wire [7:0] value=reduce(product)^addend;
    always @(posedge clk) begin
        if(!rst_n || start) begin
            phase<=!rst_n ? IDLE : LOAD;
            sel<=mode; ready<=0; commit<=0;
            high<=mode==0 ? 15 : mode==1 ? 23 : 31;
            last<=mode==0 ? 29 : mode==1 ? 31 : 57;
            maxrep<=mode==0 ? 2 : 4;
            letter<=0; upper<=0; out_idx<=1; out_msg<=0; rep<=0; is_msg<=0;
        end else begin
            // 从高项向低项预取，余数读口总在写口下方，下个字节从 last 重新开始。
            if(phase==FEED || (phase==PRODUCT && dst!=0)) begin
                c<=coeff;
                prior<=idx==0 || letter==high ? 8'b0 : rem[idx-1'b1];
                dst<=idx;
                idx<=idx==0 ? last : idx-1'b1;
            end
            commit<=phase==PRODUCT;
            product<=multiply(gate,c);
            write_idx<=dst;
            addend<=prior;
            if(commit) begin
                rem[write_idx]<=value;
                if(write_idx==last) upper<=value;
            end
            case(phase)
                LOAD: if(take) begin
                    msg[letter]<=data;
                    if(letter==high) begin idx<=last; phase<=FEED; end
                    else letter<=letter+1'b1;
                end
                FEED: begin gate<=upper^msg[letter]; phase<=PRODUCT; end
                PRODUCT: if(dst==0) phase<=COMMIT;
                COMMIT: begin
                    if(letter!=0) begin letter<=letter-1'b1; phase<=FEED; end
                    else begin ready<=1; phase<=IDLE; symbol<=value; end
                end
                default: phase<=IDLE;
            endcase
            if(advance) begin
                if(rep==maxrep) begin
                    rep<=0;
                    symbol<=is_msg ? msg[out_msg] : rem[out_idx];
                    if(is_msg) out_msg<=out_msg+1'b1;
                    else if(out_idx==last) is_msg<=1;
                    else out_idx<=out_idx+1'b1;
                end else rep<=rep+1'b1;
            end
        end
    end
    // v5.1 中最低三项的掩码为 55、33、0f，常量位并入符号最高位。
    genvar j;
    generate for(j=0;j<128;j=j+1) begin: rm
        localparam [6:0] MASK=j^7;
        assign encoded[j]=symbol[7]^(^(symbol[6:0]&MASK));
    end endgenerate
    // synthesis translate_off
    always @(posedge clk) if(rst_n && advance && !ready) $fatal(1,"encoder underflow");
    always @(posedge clk) if(rst_n && !start && phase==PRODUCT) begin
        if(dst!=0 && idx!=dst-1'b1) $fatal(1,"encoder lookahead");
        if(dst==0 && idx!=last) $fatal(1,"encoder boundary");
    end
    // synthesis translate_on
endmodule
