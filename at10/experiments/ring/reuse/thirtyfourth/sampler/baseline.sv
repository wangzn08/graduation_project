// 作用：三档共用的定重采样与向量写回。密钥按 y、x 取样，加密按 r2、e、r1 取样。
// 第三十三轮：同一份取字缓冲、定重映射、去重位图和位置表，顺序执行两种采样算法。
module hqc_tri_support (
    input wire clk, rst_n, start, encryption, input wire [1:0] mode,
    input wire avail, input wire [63:0] word, output wire take, output reg done,
    input wire [7:0] pos_addr, output reg [15:0] position,
    input wire [9:0] vec_addr, output reg [127:0] vector
);
    localparam IDLE=0, CLEAR=1, DRAW=2, SCALE=3, REDUCE=4, REVERSE=5,
               PROBE=6, RESOLVE=7, STORE=8;
    reg [3:0] phase;
    reg enc;
    reg [15:0] n;
    reg [17:0] mu;
    reg [23:0] threshold;
    reg [8:0] tail, addr;
    reg [7:0] count, last;
    reg [1:0] group_id;
    reg [87:0] reservoir;
    reg [3:0] fill;
    wire [3:0] need = enc ? 4 : 3;
    assign take = phase==DRAW && fill<need;
    reg [31:0] sample;
    wire [17:0] factor = enc ? n-count : mu;
    wire [49:0] prod = sample * factor;
    reg [9:0] quotient;
    wire [25:0] remn = sample[23:0] - quotient*n;
    reg [15:0] index;
    // 低半区在 y/r2 去重之后清空并存 x/e，高半区仅存 r1。
    (* ram_style="block" *) reg [127:0] bitmap[0:1023];
    (* ram_style="distributed" *) reg [15:0] support[0:255], pending[0:149];
    wire bank = group_id==2;
    wire hit = vector[index[6:0]];
    wire [15:0] chosen = hit ? {8'b0,count} : index;
    wire [9:0] rd = phase==PROBE ? {bank,index[15:7]} :
                    phase==RESOLVE ? {bank,chosen[15:7]} : vec_addr;
    wire save = phase==STORE && (enc || !hit);
    always @(posedge clk) begin
        vector <= bitmap[rd];
        position <= support[pos_addr];
        if(phase==CLEAR) bitmap[{bank,addr}] <= 0;
        else if(save) bitmap[{bank,index[15:7]}] <= vector | (128'b1<<index[6:0]);
        if(save && group_id==0) support[count] <= index;
        if(phase==SCALE && enc) pending[count] <= count+prod[47:32];
    end
    always @(posedge clk) begin
        done <= 0;
        if(!rst_n) phase <= IDLE;
        else if(start) begin
            enc <= encryption;
            n <= mode==0 ? 17669 : mode==1 ? 35851 : 57637;
            mu <= mode==0 ? 243079 : mode==1 ? 119800 : 74517;
            threshold <= mode==0 ? 16767881 : mode==1 ? 16742417 : 16772367;
            tail <= mode==0 ? 138 : mode==1 ? 280 : 450;
            last <= encryption ? (mode==0 ? 75 : mode==1 ? 113 : 149)
                               : (mode==0 ? 66 : mode==1 ? 100 : 131);
            fill <= 0;
            reservoir <= 0;
            group_id <= 0;
            addr <= 0;
            phase <= CLEAR;
        end else case(phase)
            CLEAR: begin
                count <= 0;
                addr <= addr+1'b1;
                if(addr==tail) phase <= DRAW;
            end
            DRAW: if(fill>=need) begin
                sample <= enc ? reservoir[31:0] : {8'b0,reservoir[23:0]};
                reservoir <= enc ? reservoir>>32 : reservoir>>24;
                fill <= fill-need;
                if(enc || reservoir[23:0]<threshold) phase <= SCALE;
            end else if(avail) begin
                reservoir <= reservoir | ({24'b0,word}<<{fill,3'b0});
                fill <= fill+8;
            end
            SCALE: if(enc) begin
                if(count==last) phase <= REVERSE;
                else begin count <= count+1'b1; phase <= DRAW; end
            end else begin
                quotient <= prod[41:32];
                phase <= REDUCE;
            end
            REDUCE: begin
                index <= remn>=n ? remn-n : remn;
                phase <= PROBE;
            end
            REVERSE: begin index <= pending[count]; phase <= PROBE; end
            PROBE: phase <= enc ? RESOLVE : STORE;
            // 支撑二倒序处理，冲突时回退到 i。两种情况都再读一次目标字。
            RESOLVE: begin index <= chosen; phase <= STORE; end
            STORE: if(!save) phase <= DRAW;
            else if(enc ? count==0 : count==last) begin
                if(group_id==(enc ? 2 : 1)) begin done <= 1; phase <= IDLE; end
                else begin group_id <= group_id+1'b1; addr <= 0; phase <= CLEAR; end
            end else begin
                count <= enc ? count-1'b1 : count+1'b1;
                phase <= enc ? REVERSE : DRAW;
            end
            default: phase <= IDLE;
        endcase
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n && save && (index>=n || hit)) $fatal(1,"sampler range or duplicate");
    // synthesis translate_on
endmodule
