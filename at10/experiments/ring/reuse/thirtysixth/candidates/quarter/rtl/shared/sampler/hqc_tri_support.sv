// 第三十六轮 quarter。r1 倒序提交满四分之一时，提前通知上层可装载 r2。
// 第三十六轮。密钥首组完整提交时给出 y_ready，供解密提前取支撑，其他端口不变。
// 第三十五轮 LUT 版。保持 burst 字节流和寄存边界，余数表改用组合逻辑。
// 作用：三档共用定重采样，密钥按 y、x，加密按 r2、e、r1 顺序消费同一字节流。
// 第三十五轮流式版：小表化简密钥余数，16×16 逻辑乘法流水分两拍处理加密候选。
module hqc_tri_support (
    input wire clk, rst_n, start, encryption, input wire [1:0] mode,
    input wire avail, input wire [63:0] word, output wire take, output reg done,
    input wire [7:0] pos_addr, output reg [15:0] position,
    input wire [9:0] vec_addr, output reg [127:0] vector, output wire early, y_ready, half_ready, quarter_ready
);
    localparam IDLE=0, DRAW=2, DRAIN=3, CAPTURE=5, PROBE=6, RESOLVE=7, STORE=8, NEXT=9;
    reg [3:0] phase;
    reg enc, clearing;
    reg [15:0] n, span;
    reg [23:0] threshold;
    reg [7:0] tail_pair, addr;
    reg [7:0] count, last, penultimate, draw_idx;
    reg draw_last, complete;
    reg [1:0] group_id;
    reg [87:0] reservoir;
    reg [3:0] fill;
    // 该沿 r2 和 e 已完成，r1 尚未写完。位图读口只在 done 后恢复正常工作。
    assign y_ready = phase==NEXT && complete && !enc && group_id==0;
    // 当前项及剩余项共 w/2 个，查重固定每两拍提交一项。
    assign half_ready = phase==CAPTURE && enc && group_id==2 && count==last[7:1];
    assign early = phase==PROBE && enc && group_id==2;
    // 密钥保持按需取字。加密每组重量均为偶数，16 项队列吸收轮置换间隔。
    reg [1:0] family;
    // 下一个索引为 w−1−ceil(w/4)。三档分别已写入 19、29、38 项。
    wire [7:0] quarter_index = family==0 ? 8'd56 : family==1 ? 8'd84 : 8'd111;
    assign quarter_ready = phase==CAPTURE && enc && group_id==2 && count==quarter_index;
    reg [7:0] wp, rp, max_words;
    reg half, producer, reverse_write;
    reg digit_no;
    (* ram_style="distributed" *) reg [63:0] fifo[0:15];
    wire full = wp[4:0]=={~rp[4],rp[3:0]};
    wire [31:0] sample = half ? fifo[rp[3:0]][63:32] : fifo[rp[3:0]][31:0];
    wire [3:0] remain = fill>=3 ? fill-3 : fill;
    wire [87:0] retained = fill<3 ? reservoir : reservoir>>24;
    assign take = enc ? phase!=IDLE && wp!=max_words && !full :
                         phase==DRAW && (fill<3 || (!draw_last && fill<6));
    wire issue = enc ? producer && digit_no==0 && wp!=rp :
                       phase==DRAW && fill>=3 && reservoir[23:0]<threshold;
    wire restart = enc ? phase==PROBE && group_id!=2 : phase==NEXT;
    always @(posedge clk) begin
        if(!rst_n || start) begin
            wp <= 0; rp <= 0; half <= 0;
            max_words <= mode==0 ? 114 : mode==1 ? 171 : 225;
            producer <= rst_n && encryption;
            reverse_write <= 0;
            digit_no <= 0;
            draw_idx <= 0; draw_last <= 0;
            span <= mode==0 ? 17669 : mode==1 ? 35851 : 57637;
        end else begin
            if(enc && take && avail) begin
                fifo[wp[3:0]] <= word;
                wp <= wp+1'b1;
            end
            if(enc && issue) begin
                half <= !half;
                if(half) rp <= rp+1'b1;
                digit_no <= 1;
            end else if(digit_no!=0) digit_no <= 0;
            if(restart) begin
                draw_idx <= !enc && !complete ? count : 0;
                draw_last <= !enc && !complete && count==last;
                span <= n;
                producer <= enc;
                reverse_write <= enc && !group_id[0];
            end else if(issue) begin
                if(draw_last) producer <= 0;
                else begin
                    draw_idx <= draw_idx+1'b1;
                    draw_last <= draw_idx==penultimate;
                    if(enc) span <= span-1'b1;
                end
            end
        end
    end

    // x = lo14 + b*2^14 + c*2^19，后两项分别查余数，和严格小于 3n。
    // 高半表的模式 2、3 与原表相同，均用 57637。每个 LUT6_2 产生两位。
    localparam [1023:0] LOW_B = {
        64'h0100200400000000, 64'h54aa955210004002, 64'h7e03c078e03f80fc, 64'h863cc198e1c3871c,
        64'h1e0f0780624d9924, 64'h99ccc66026968b48, 64'hfffffff89ccce664, 64'hfffffff8a5556aa8,
        64'h07fffff81ffffffc, 64'hf8003ff8e0007ffc, 64'hf80fc078e03f80fc, 64'h79f3c798e1c7871c,
        64'h183cf9e066499b24, 64'h9e30c798a2d2e968, 64'h87c3c1e039998ccc, 64'h663339985aaa9554
    };
    localparam [511:0] HIGH_B = {
        64'h993264ccfe007ff0, 64'h54a952aafe3f80f0, 64'he1c387001fc38700, 64'hfffffff0fe007ff0,
        64'h01fffff0fe0380f0, 64'hfe007ff01e3f8700, 64'hfe3f80f001fc07f0, 64'h1fc387001e3c78f0
    };
    wire [5:0] addr_b = {family[0],reservoir[18:14]};
    wire [15:0] low_b, high_b;
    wire [15:0] residue_b = family[1] ? high_b : low_b;
    for(genvar i=0; i<16; i=i+1) begin: low_table_b
        LUT6 #(.INIT(LOW_B[64*i+:64])) cell_low(
            .I0(addr_b[0]),.I1(addr_b[1]),.I2(addr_b[2]),.I3(addr_b[3]),
            .I4(addr_b[4]),.I5(addr_b[5]),.O(low_b[i]));
    end
    for(genvar i=0; i<8; i=i+1) begin: high_table_b
        LUT6_2 #(.INIT(HIGH_B[64*i+:64])) cell_high(
            .I0(addr_b[0]),.I1(addr_b[1]),.I2(addr_b[2]),.I3(addr_b[3]),
            .I4(addr_b[4]),.I5(1'b1),.O5(high_b[i]),.O6(high_b[i+8]));
    end
    localparam [1023:0] LOW_C = {
        64'h0101010000000000, 64'h5a5a5a5a00000000, 64'hc8ccccccb6c92492, 64'h8e8a8aaa925b6da4,
        64'h25292948db324932, 64'h6e627212405fd016, 64'h1c70e38ea95eaf56, 64'h6c936d92bc543a3c,
        64'ha5a5a4b456a54ad4, 64'h333332661c70e38e, 64'h55555c0a24936c92, 64'h0bdff6a06d2525b4,
        64'hf42b56a0d993b726, 64'h5571e3aae2e1d1e2, 64'h4924b6da5a95a95a, 64'h926d926c8e38e38e
    };
    localparam [511:0] HIGH_C = {
        64'hf81e07c06c926d92, 64'hc711c638b5b4a6b4, 64'h248db124e72e74e6, 64'hb6d924926b56b56a,
        64'hd24b6d2431c39f38, 64'h9b26c9b22d3a5cb4, 64'ha94b52d499933666, 64'h1c6e1b8eaab552aa
    };
    wire [5:0] addr_c = {family[0],reservoir[23:19]};
    wire [15:0] low_c, high_c;
    wire [15:0] residue_c = family[1] ? high_c : low_c;
    for(genvar i=0; i<16; i=i+1) begin: low_table_c
        LUT6 #(.INIT(LOW_C[64*i+:64])) cell_low(
            .I0(addr_c[0]),.I1(addr_c[1]),.I2(addr_c[2]),.I3(addr_c[3]),
            .I4(addr_c[4]),.I5(addr_c[5]),.O(low_c[i]));
    end
    for(genvar i=0; i<8; i=i+1) begin: high_table_c
        LUT6_2 #(.INIT(HIGH_C[64*i+:64])) cell_high(
            .I0(addr_c[0]),.I1(addr_c[1]),.I2(addr_c[2]),.I3(addr_c[3]),
            .I4(addr_c[4]),.I5(1'b1),.O5(high_c[i]),.O6(high_c[i+8]));
    end
    reg [15:0] b0,c0,key_map;
    reg [13:0] s0,s1;
    reg [16:0] pair, corrected;
    reg [17:0] total;
    always @(posedge clk) begin
        s0 <= reservoir[13:0];
        b0 <= residue_b;
        c0 <= residue_c;
        s1 <= s0;
        pair <= b0+c0;
        total <= pair+s1;
        corrected <= total>=n ? total-n : total;
        key_map <= corrected>=n ? corrected-n : corrected;
    end

    // 每隔两拍发射一项，先送低半字。固定四个 4×16 部分积，两级合并。
    // 由前一拍的低半字积高 16 位补入后一拍，等价于完整 48 位积右移 32。
    reg [15:0] rest,digit,factor;
    reg [6:0] valid;
    (* use_dsp="no" *) reg [19:0] parts[0:3];
    reg [23:0] ab,cd;
    reg [31:0] product,scaled;
    reg [15:0] carry,enc_map;
    reg [7:0] written;
    always @(posedge clk) begin
        if(!rst_n || start) valid <= 0;
        else valid <= {valid[5:0],issue};
        if(enc && issue) factor <= span;
        digit <= issue ? sample[15:0] : rest;
        rest <= sample[31:16];
    end
    for(genvar k=0;k<4;k=k+1) begin: partial
        always @(posedge clk) parts[k] <= digit[4*k+:4]*factor;
    end
    always @(posedge clk) begin
        ab <= parts[0]+{parts[1],4'b0};
        cd <= parts[2]+{parts[3],4'b0};
        product <= ab+{cd,8'b0};
        carry <= product[31:16];
        scaled <= product+carry;
        enc_map <= scaled[31:16]+written;
    end

    // 当前组倒序检查期间，下一组按同一物理方向写回已经取走的位置。
    (* ram_style="distributed" *) reg [15:0] support[0:255], pending[0:149];
    wire write_pending = enc ? valid[6] : valid[4];
    wire [7:0] destination = reverse_write ? last-written : written;
    wire [15:0] mapped = enc ? enc_map : key_map;
    always @(posedge clk) begin
        if(!rst_n || start) written <= 0;
        else if(restart) written <= !enc && !complete ? count : 0;
        else if(write_pending) written <= written+1'b1;
        if(write_pending) pending[destination] <= mapped;
    end

    // 清表时两口分别写偶、奇地址。其余时间 A 写结果，B 读候选或回退字。
    (* ram_style="block" *) reg [127:0] bitmap[0:1023];
    reg [15:0] candidate, ahead, hit_bits;
    reg [127:0] updated;
    reg forwarded;
    // r2 / e / r1 轮流使用高、低、高区。查重读回拍的空闲写口预清下一组前 w 字。
    wire bank = enc && !group_id[0];
    wire prune = enc && group_id!=2 && phase==CAPTURE;
    wire hit = hit_bits[candidate[3:0]];
    wire patch = phase==RESOLVE && hit;
    wire [15:0] index = enc && hit ? {8'b0,count} : candidate;
    wire commit = phase==RESOLVE || phase==STORE;
    wire save = phase==RESOLVE || (phase==STORE && !hit);
    wire [127:0] prior = forwarded ? updated : vector;
    wire [9:0] wr = clearing ? {bank,addr,1'b0} : prune ? {!bank,1'b0,count} : {bank,index[15:7]};
    wire [127:0] fallback_word = vector | (128'b1<<count[6:0]);
    wire [127:0] data = save ? (enc && hit ? fallback_word : updated) : 0;
    reg has_next;
    // 不经过回退索引选择器再比较两个地址。命中只在最后选择比较结果。
    wire same_candidate = candidate[15:7]==ahead[15:7];
    wire same_fallback = {8'b0,count[7]}==ahead[15:7];
    wire bypass = has_next && (hit ? phase==RESOLVE && same_fallback : commit && same_candidate);
    wire [9:0] rd = clearing ? {bank,addr,1'b1} :
                    phase==PROBE ? {bank,candidate[15:7]} :
                    phase==CAPTURE ? {bank,8'b0,count[7]} :
                    commit ? {bank,ahead[15:7]} : vec_addr;
    always @(posedge clk) if(clearing || prune || save) bitmap[wr] <= data;
    always @(posedge clk) begin
        if(clearing && addr!=tail_pair) bitmap[rd] <= 0;
        if(!commit || (has_next && !bypass)) vector <= bitmap[rd];
    end
    always @(posedge clk) begin
        position <= support[pos_addr];
        if(save && group_id==0) support[count] <= index;
        forwarded <= bypass;
        if(phase==CAPTURE) begin
            updated <= prior | (128'b1<<candidate[6:0]);
            hit_bits <= prior[16*candidate[6:4]+:16];
        end else if(patch) updated <= fallback_word;
    end

    // 每批只生成 [count,last] 个位置的候选。密钥正序查重，加密倒序回退。
    wire reverse_read = enc && !group_id[0];
    wire [7:0] first = enc ? (reverse_read ? last : 0) : count;
    reg [7:0] pending_addr;
    wire more = reverse_read ? pending_addr!=0 : pending_addr!=last;
    // pending_addr 兼任读游标。CAPTURE 直接读寄存地址，加密按组换向。
    always @(posedge clk) begin
        if(!rst_n || start) begin
            pending_addr <= 0;
            has_next <= 0;
        end else if(phase==DRAW) begin
            pending_addr <= first;
            has_next <= 1;
        end else if(phase==PROBE || (commit && has_next)) begin
            pending_addr <= more ? pending_addr+(reverse_read ? 8'hff : 8'd1) : 8'd0;
            has_next <= more;
        end
    end
    wire [15:0] pending_word = pending[pending_addr];
    // 末项提交沿只记本批是否完成。补抽时直接用更新后的 count。
    always @(posedge clk) begin
        penultimate <= last-1'b1;
        if(commit) complete <= enc || (count==last && !hit);
    end
    always @(posedge clk) begin
        done <= 0;
        if(!rst_n) begin
            phase <= IDLE;
            clearing <= 0;
        end else if(start) begin
            enc <= encryption;
            n <= mode==0 ? 17669 : mode==1 ? 35851 : 57637;
            family <= mode;
            threshold <= mode==0 ? 16767881 : mode==1 ? 16742417 : 16772367;
            tail_pair <= mode==0 ? 69 : mode==1 ? 140 : 225;
            last <= encryption ? (mode==0 ? 75 : mode==1 ? 113 : 149)
                               : (mode==0 ? 66 : mode==1 ? 100 : 131);
            fill <= 0;
            reservoir <= 0;
            group_id <= 0;
            addr <= 0;
            clearing <= 1;
            count <= 0;
            phase <= DRAW;
        end else begin
            if(clearing) begin
                addr <= addr+1'b1;
                if(addr==tail_pair) clearing <= 0;
            end
            case(phase)
                DRAW: if(enc) begin
                    if(!producer) phase <= DRAIN;
                end else begin
                    if(take && avail) begin
                        reservoir <= retained | ({24'b0,word}<<{remain[1:0],3'b0});
                        fill <= remain+8;
                    end else begin
                        reservoir <= retained;
                        fill <= remain;
                    end
                    if(issue && draw_last) phase <= DRAIN;
                end
                DRAIN: if(!clearing && (enc ? valid==0 : valid[4:0]==0)) begin
                    candidate <= pending_word;
                    count <= enc ? last : pending_addr;
                    phase <= PROBE;
                end
                PROBE: phase <= CAPTURE;
                CAPTURE: begin
                    ahead <= pending_word;
                    phase <= enc ? RESOLVE : STORE;
                end
                RESOLVE,STORE: begin
                    if(enc) begin
                        if(has_next) count <= count-1'b1;
                    end else if(!hit) count <= count+1'b1;
                    if(has_next) begin
                        candidate <= ahead;
                        phase <= CAPTURE;
                    end else phase <= NEXT;
                end
                NEXT: if(!complete) begin
                    phase <= DRAW;
                end else if(group_id==(enc ? 2 : 1)) begin
                    done <= 1;
                    phase <= IDLE;
                end else begin
                    group_id <= group_id+1'b1;
                    addr <= enc ? last[7:1]+1'b1 : 0;
                    clearing <= 1;
                    count <= 0;
                    phase <= DRAW;
                end
                default: phase <= IDLE;
            endcase
        end
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n) begin
        if(phase==DRAIN && pending_addr!==first) $fatal(1,"invalid first address");
        if(!has_next && pending_addr!==0) $fatal(1,"unclamped address");
        if(phase!=IDLE && pending_addr>last) $fatal(1,"invalid pending read");
        if(phase==DRAW && draw_last!==(draw_idx==last)) $fatal(1,"last candidate flag");
        if(phase==DRAW && enc && span!==(n-draw_idx)) $fatal(1,"sampling span");
        if(save && (clearing || index>=n || (patch && vector[index[6:0]]))) $fatal(1,"invalid support write");
        if(!enc && take && remain>=3) $fatal(1,"extra input request");
        if(write_pending && (written>last || mapped>=n)) $fatal(1,"mapped position");
        if(prune && (clearing || save || wr==rd || wr[9]==bank || wr[8:0]!=count || data!=0)) $fatal(1,"preclear");
        if(early && (producer || valid!=0 || wp!=max_words || rp!=max_words || half))
            $fatal(1,"stream not drained");
        if(write_pending && enc && (phase==CAPTURE || phase==RESOLVE) && written>=last-count)
            $fatal(1,"candidate overwrite");
    end
    // synthesis translate_on
endmodule
