// 作用：三档共用定重采样，密钥按 y、x，加密按 r2、e、r1 顺序消费同一字节流。
// 第三十四轮：分段乘法流水与清位图重叠，先选址后单写。密钥遇重复时仅补抽缺额。
module hqc_tri_support (
    input wire clk, rst_n, start, encryption, input wire [1:0] mode,
    input wire avail, input wire [63:0] word, output wire take, output reg done,
    input wire [7:0] pos_addr, output reg [15:0] position,
    input wire [9:0] vec_addr, output reg [127:0] vector
);
    localparam IDLE=0, DRAW=2, DRAIN=3, CAPTURE=5, PROBE=6, RESOLVE=7, STORE=8;
    reg [3:0] phase;
    reg enc, clearing, patch;
    reg [15:0] n;
    reg [17:0] mu;
    reg [23:0] threshold;
    reg [8:0] tail, addr;
    reg [7:0] count, last, draw_idx, cursor;
    reg [1:0] group_id;
    reg [87:0] reservoir;
    reg [3:0] fill;
    wire [3:0] need = enc ? 4 : 3;
    assign take = phase==DRAW && fill<need;
    wire issue = phase==DRAW && fill>=need && (enc || reservoir[23:0]<threshold);

    // x = x_lo + 2^16 x_hi。两路无符号 16×18 各有输入、输出寄存器。
    // floor(x*f/2^32) = floor((x_hi*f + floor(x_lo*f/2^16))/2^16)。
    reg [31:0] x0;
    reg [17:0] factor;
    (* use_dsp="yes" *) reg [33:0] low1, high1;
    (* use_dsp="no" *) wire [33:0] combined;
    assign combined = high1 + low1[33:16];
    reg [17:0] scale2;
    reg [23:0] x1, x2, x3;
    (* use_dsp="yes" *) reg [25:0] qn3;
    reg [16:0] rem4;
    reg [15:0] enc3, enc4, mapped5;
    reg [7:0] a0, a1, a2, a3, a4, a5;
    reg [5:0] valid;
    (* ram_style="distributed" *) reg [15:0] support[0:255], pending[0:149];
    always @(posedge clk) begin
        if(!rst_n || start) valid <= 0;
        else valid <= {valid[4:0],issue};
        a0 <= draw_idx;
        a1 <= a0;
        a2 <= a1;
        a3 <= a2;
        a4 <= a3;
        a5 <= a4;
        x0 <= enc ? reservoir[31:0] : {8'b0,reservoir[23:0]};
        factor <= enc ? n-draw_idx : mu;
        low1 <= x0[15:0]*factor;
        high1 <= x0[31:16]*factor;
        scale2 <= combined[33:16];
        x1 <= x0[23:0];
        x2 <= x1;
        x3 <= x2;
        qn3 <= scale2[9:0]*n;
        rem4 <= x3-qn3;
        enc3 <= a2+scale2[15:0];
        enc4 <= enc3;
        mapped5 <= enc ? enc4 : rem4>=n ? rem4-n : rem4;
        if(valid[5]) pending[a5] <= mapped5;
    end

    // PROBE 读候选。在 CAPTURE 和 RESOLVE 预读回退位置，冲突时直接使用旧字。
    // 单一写赋值使 CLEAR 与 STORE 共用一处同步块 RAM 写口。
    (* ram_style="block" *) reg [127:0] bitmap[0:1023];
    reg [15:0] index, hit_bits;
    reg [127:0] original;
    wire bank = group_id==2;
    wire hit = hit_bits[index[3:0]];
    wire save = phase==STORE && (enc || !hit);
    wire [9:0] rd = phase==PROBE ? {bank,index[15:7]} :
                    (phase==CAPTURE || phase==RESOLVE) ? {bank,8'b0,count[7]} : vec_addr;
    wire [9:0] wr = {bank,clearing ? addr : index[15:7]};
    wire [127:0] prior = patch ? vector : original;
    wire [127:0] data = clearing ? 0 : prior | (128'b1<<index[6:0]);
    always @(posedge clk) begin
        vector <= bitmap[rd];
        position <= support[pos_addr];
        if(clearing || save) bitmap[wr] <= data;
        if(save && group_id==0) support[count] <= index;
        if(phase==CAPTURE) begin
            original <= vector;
            hit_bits <= vector[16*index[6:4]+:16];
        end
    end

    // 每批只生成 [count,last] 个位置的候选。密钥正序查重，加密倒序回退。
    wire [7:0] next_cursor = enc ? cursor-1'b1 : cursor+1'b1;
    wire [7:0] first = enc ? last : count;
    wire [7:0] after_save = count + save;
    wire [7:0] pending_addr = phase==DRAIN ? first : next_cursor;
    wire [15:0] pending_word = pending[pending_addr];
    always @(posedge clk) begin
        done <= 0;
        if(!rst_n) begin
            phase <= IDLE;
            clearing <= 0;
        end else if(start) begin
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
            clearing <= 1;
            count <= 0;
            draw_idx <= 0;
            phase <= DRAW;
        end else begin
            if(clearing) begin
                addr <= addr+1'b1;
                if(addr==tail) clearing <= 0;
            end
            case(phase)
                DRAW: if(fill>=need) begin
                    reservoir <= enc ? reservoir>>32 : reservoir>>24;
                    fill <= fill-need;
                    if(issue) begin
                        if(draw_idx==last) phase <= DRAIN;
                        else draw_idx <= draw_idx+1'b1;
                    end
                end else if(avail) begin
                    reservoir <= reservoir | ({24'b0,word}<<{fill,3'b0});
                    fill <= fill+8;
                end
                DRAIN: if(!clearing && valid==0) begin
                    index <= pending_word;
                    cursor <= first;
                    count <= first;
                    phase <= PROBE;
                end
                PROBE: begin patch <= 0; phase <= CAPTURE; end
                CAPTURE: phase <= enc ? RESOLVE : STORE;
                RESOLVE: begin
                    patch <= hit;
                    if(hit) index <= {8'b0,count};
                    phase <= STORE;
                end
                STORE: if(enc ? count==0 : count==last && save) begin
                    if(group_id==(enc ? 2 : 1)) begin done <= 1; phase <= IDLE; end
                    else begin
                        group_id <= group_id+1'b1;
                        addr <= 0;
                        clearing <= 1;
                        count <= 0;
                        draw_idx <= 0;
                        phase <= DRAW;
                    end
                end else if(!enc && cursor==last) begin
                    count <= after_save;
                    draw_idx <= after_save;
                    phase <= DRAW;
                end else begin
                    index <= pending_word;
                    cursor <= next_cursor;
                    count <= enc ? next_cursor : after_save;
                    phase <= PROBE;
                end
                default: phase <= IDLE;
            endcase
        end
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n) begin
        if(save && (clearing || index>=n || prior[index[6:0]])) $fatal(1,"invalid support write");
        if(valid[5] && (a5>last || mapped5>=n)) $fatal(1,"mapped position");
    end
    // synthesis translate_on
endmodule
