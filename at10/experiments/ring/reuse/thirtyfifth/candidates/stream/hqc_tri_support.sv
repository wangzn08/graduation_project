// 作用：三档共用定重采样，密钥按 y、x，加密按 r2、e、r1 顺序消费同一字节流。
// 第三十五轮流式版：小表化简密钥余数，11×16 逻辑乘法流水分三拍处理加密候选。
module hqc_tri_support (
    input wire clk, rst_n, start, encryption, input wire [1:0] mode,
    input wire avail, input wire [63:0] word, output wire take, output reg done,
    input wire [7:0] pos_addr, output reg [15:0] position,
    input wire [9:0] vec_addr, output reg [127:0] vector, output wire early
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
    assign early = phase==PROBE && enc && group_id==2;
    // 密钥保持按需取字。加密每组重量均为偶数，16 项队列吸收轮置换间隔。
    reg [1:0] family;
    reg [7:0] wp, rp, max_words;
    reg half, producer, reverse_write;
    reg [1:0] digit_no;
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
            end else if(digit_no!=0) digit_no <= digit_no==1 ? 2 : 0;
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
    wire [15:0] table_b[0:127], table_c[0:127];
    for(genvar g=0; g<128; g=g+1) begin: residues
        localparam integer MODULUS=g<32 ? 17669 : g<64 ? 35851 : 57637;
        assign table_b[g]=((g%32)<<14)%MODULUS;
        assign table_c[g]=((g%32)<<19)%MODULUS;
    end
    reg [15:0] b0,c0,key_map;
    reg [13:0] s0,s1;
    reg [16:0] pair, corrected;
    reg [17:0] total;
    always @(posedge clk) begin
        s0 <= reservoir[13:0];
        b0 <= table_b[{family,reservoir[18:14]}];
        c0 <= table_c[{family,reservoir[23:19]}];
        s1 <= s0;
        pair <= b0+c0;
        total <= pair+s1;
        corrected <= total>=n ? total-n : total;
        key_map <= corrected>=n ? corrected-n : corrected;
    end

    // 每候选按低 11、中 11、高 10 位发射。逐段只保留向高位传递的整数。
    reg [20:0] rest;
    reg [10:0] digit;
    reg [15:0] factor;
    reg [8:0] valid;
    always @(posedge clk) begin
        if(!rst_n || start) valid <= 0;
        else valid <= {valid[7:0],issue};
        if(enc && issue) factor <= span;
        digit <= issue ? sample[10:0] : rest[10:0];
        rest <= issue ? sample[31:11] : {11'd0,rest[20:11]};
    end
    wire [11:0] d = {1'b0,digit};
    reg [17:0] parts[0:5];
    reg [19:0] sums[0:2];
    for(genvar k=0;k<6;k=k+1) begin: partial
        always @(posedge clk) parts[k] <= (d[2*k] ? factor : 16'd0)+
                                           (d[2*k+1] ? {factor,1'b0} : 17'd0);
    end
    for(genvar j=0;j<3;j=j+1) begin: partial_sum
        always @(posedge clk) sums[j] <= parts[2*j]+(parts[2*j+1]<<2);
    end
    reg [23:0] octet;
    reg [18:0] high;
    reg [26:0] product, accum;
    reg [7:0] written;
    reg [15:0] enc_map;
    always @(posedge clk) begin
        octet <= sums[0]+(sums[1]<<4);
        high <= sums[2];
        product <= octet+(high<<8);
        accum <= product+(valid[4] ? 16'd0 : accum[26:11]);
        enc_map <= accum[25:10]+written;
    end

    // 当前组倒序检查期间，下一组按同一物理方向写回已经取走的位置。
    (* ram_style="distributed" *) reg [15:0] support[0:255], pending[0:149];
    wire write_pending = enc ? valid[8] : valid[4];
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
