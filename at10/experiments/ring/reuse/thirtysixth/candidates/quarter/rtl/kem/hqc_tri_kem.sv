// 第三十六轮。r1 已提交四分之一时提前读取 r2，稠密 h 沿用重建结果。
// 第三十六轮。哈希地址保留当前与下一半字位置，吸收停顿只选择寄存值。
// 第三十六轮。先解密后重建，解码与公钥展开并行。重加密直接使用乘法器保留的 h。
// 第三十六轮。吸收与发送分时预取字段地址，去掉状态译码到 RAM 读口的组合选择。
// 第三十五轮。输入、摘要与输出分时使用双半字小存储，保持端口和交付时刻。
// 第三十四轮。三档共享六库双路环乘。
// 作用：HQC v5.1 三档单时钟 KEM。外部提供随机字节，字段按 128 位边界小端对齐。
// 第三十四轮。H 与解密、J 与重加密并发。四个主向量各用一个同步读口和一个写口。
// 第三十三轮并行对照：解封装时将拒绝哈希 J 与重加密重叠，原密文端口优先交给逐字比较。
// 复位同时中止两路，哈希完成后等待重加密结束和最后一次比较提交，再允许握手输出。
// 二版。密钥及封装的首乘与 h 展开并行，解封装重加密继续读取保存的 h。
// 结果索引提前一拍读加数，所有运算共用位图与密文原有端口。
// 三版。五组海绵输出共用小型分布式 RAM。输入界限预译码，分段比较原密文。
// 四版。r1 最后一批进入位图检查时，r2 与 e 已经提交，提前启动首乘与下一次哈希。
// 公共向量写回和吸收计数器提前登记终点，避免多级比较扇出到状态和存储器。
module hqc_tri_kem (
    input wire clk, rst_n, start, input wire [1:0] mode, op, output wire cmd_ready,
    input wire in_valid, input wire [127:0] in_word, output wire in_ready,
    output wire out_valid, output reg [127:0] out_word, input wire out_ready,
    output reg done
);
    localparam KEYGEN=0, ENCAPS=1, DECAPS=2;
    localparam IDLE=0, LOAD=1, INIT=2, PREP=3, ABSORB=4, SQUEEZE=5,
               LAUNCH=6, RUN=7, RETIRE=8, FLUSH=9, SEND=10, JOIN_J=11, JOIN_H=12, JOIN_DEC=13;
    localparam KDF=0, SPLIT=1, SECRET=2, PUBLIC=3, HASH_H=4, HASH_G=5, EPHEMERAL=6, HASH_J=7;
    reg [3:0] state;
    reg [2:0] job;
    reg [1:0] level, operation, p_op;
    reg [9:0] io_idx;
    reg [10:0] xi;
    reg [8:0] tail;
    reg [2:0] kw, tail_bytes;
    reg [63:0] bit_mask, byte_mask;
    wire [9:0] d = tail+10'd1;
    reg [9:0] in_last, out_last, tail_in;
    wire [9:0] encrypted_last = mode==0 ? 279 : mode==1 ? 563 : 903;
    wire [9:0] public_last = mode==0 ? 142 : mode==1 ? 285 : 455;
    assign cmd_ready = rst_n && state==IDLE && mode!=3 && op!=3;
    assign in_ready = rst_n && state==LOAD;
    assign out_valid = rst_n && state==SEND;
    wire load = in_valid && in_ready;
    wire send = out_valid && out_ready;

    reg [255:0] input_msg, recovered;
    wire [255:0] msg = operation==ENCAPS ? input_msg : recovered;
    reg [63:0] u_tail;
    (* ram_style="block" *) reg [127:0] s[0:511], u[0:511], v[0:511];
    reg [127:0] s_q, u_q, v_q;
    reg mismatch;

    // PKE 两个输入端口独立预取。加密第二乘重用 r2，改用低半区 e 和 s。
    wire p_ready, p_second, p_pos, p_in, p_out, p_msg, p_done;
    wire [1:0] kind;
    wire [8:0] p_addr;
    wire [127:0] result;
    wire [4:0] msg_addr;
    wire [7:0] msg_byte;
    reg [8:0] pi;
    reg [7:0] slot;
    reg second_q;
    always @(posedge clk) second_q <= p_second;
    reg background_q, stream_h, h_valid;
    reg [127:0] h_stream;
    wire [8:0] add_addr;
    wire running = state==RUN || background_q;
    wire feeding = running && (!p_second || second_q) && (!stream_h || h_valid);
    // 重加密首乘只取消息，pi 未自动回绕。利用第二乘的预取拍将 s 读指针归零。
    wire [8:0] p_next = p_second && !second_q ? 0 : p_in && feeding ? (pi==tail ? 0 : pi+1'b1) : pi;
    wire [7:0] next_slot = p_pos ? slot+1'b1 : slot;
    wire [15:0] position;
    wire [127:0] extra;
    wire [127:0] dense = p_op==DECAPS ? u_q : p_second ? s_q : h_stream;
    wire [127:0] addend = p_op==DECAPS ? v_q : extra;
    // y 的位置表提交后即可开始解密。下一批 x 只写位图，不会再写位置表。
    wire y_ready, quarter_ready, decoding;
    wire early_dec = state==SQUEEZE && job==SECRET && operation==DECAPS && y_ready;
    wire resident = operation==DECAPS && p_op==ENCAPS;
    hqc_tri_receive pke (
        .clk(clk), .rst_n(rst_n), .start(state==LAUNCH || early_dec), .resident(resident), .decoding(decoding), .mode(level), .op(p_op),
        .cmd_ready(p_ready), .second(p_second), .pos_valid(running),
        .position(position), .pos_ready(p_pos), .in_valid(feeding), .dense(dense),
        .addend(addend), .add_addr(add_addr), .message(msg[8*pi[4:0]+:8]), .in_ready(p_in),
        .out_valid(p_out), .kind(kind), .address(p_addr), .result(result),
        .msg_valid(p_msg), .msg_addr(msg_addr), .msg_byte(msg_byte),
        .rm_valid(), .rm_symbol(), .done(p_done)
    );

    // H、G 和 J 的域字节分别为 1、0 和 3。J 中 u 尾字节和后续 v、salt 紧密拼接。
    wire [10:0] body = {1'b0,tail,1'b0};
    // 每个任务的端点提前登记。各流独立计数，读口地址不经过长度减法。
    reg [10:0] ub,vb,sb,endpoint;
    reg [10:0] off_s,off_u,off_v;
    reg [2:0] size;
    reg [63:0] domain;
    reg final_word, squeeze_last;
    reg [10:0] before_end;
    reg is_tail, past_tail, last_load;
    wire sample_early;
    wire sponge_ready, avail, sample_take, sample_done;
    wire [63:0] word;
    wire sampling = job==SECRET || job==EPHEMERAL;
    wire consume = state==SQUEEZE && (!sampling || sample_take);
    reg pending, terminal, buffered, end_q, splice;
    reg [63:0] packet, fragment, prev;
    reg [39:0] prefix;
    wire advance = !pending || sponge_ready;
    // H 可在 s 产生期间吸收。未写入的字保持读地址，写后至少隔一拍再读。
    reg [8:0] written_s;
    reg s_fetched;
    wire await_s = operation==DECAPS && job==HASH_H && !off_s[10] && !s_fetched;
    wire submit = state==ABSORB && advance && !await_s;
    always @(posedge clk) begin
        if(state==IDLE) begin
            is_tail <= 0;
            past_tail <= 0;
            last_load <= 0;
        end else if(load) begin
            last_load <= (io_idx+10'd1)==in_last;
            is_tail <= (io_idx+10'd1)==tail_in;
            if(is_tail) past_tail <= 1;
        end
        if(state==INIT) begin
            final_word <= 0;
            squeeze_last <= 0;
            case(job)
                KDF: before_end <= kw+2;
                PUBLIC: before_end <= body-1'b1;
                HASH_H,HASH_J: before_end <= 2;
                default: before_end <= 6;
            endcase
        end else begin
            if(submit) final_word <= (xi+11'd1)==endpoint;
            if(state==SQUEEZE && avail) squeeze_last <= xi==before_end;
        end
    end
    // J 的 u/v 读口只在 HASH_J 使用，不经过 H 的 s 数据可用判断。
    reg [10:0] ahead_s, ahead_u, ahead_v;
    wire take_j = state==ABSORB && advance;
    wire [10:0] next_s = submit ? ahead_s : off_s;
    wire [10:0] next_u = take_j ? ahead_u : off_u;
    wire [10:0] next_v = take_j ? ahead_v : off_v;
    always @(posedge clk) begin
        if(state==LOAD) begin
            ub <= level==0 ? 6 : level==1 ? 7 : 8;
            vb <= level==0 ? 282 : level==1 ? 567 : 908;
            sb <= level==0 ? 558 : level==1 ? 1127 : 1808;
            domain <= level==0 ? 64'h100 : level==1 ? 64'h10000 : 64'h10000000000;
        end
        if(state==INIT) begin
            off_s <= -11'd4;
            off_u <= -ub;
            off_v <= -vb;
            ahead_s <= -11'd3;
            ahead_u <= 11'd1-ub;
            ahead_v <= 11'd1-vb;
            case(job)
                HASH_H: begin endpoint <= body+4; size <= tail_bytes+1'b1; end
                HASH_G: begin endpoint <= ub+2; size <= 1; end
                HASH_J: begin endpoint <= sb+2; size <= tail_bytes+1'b1; end
                default: begin endpoint <= 4; size <= job==KDF || job==SPLIT; end
            endcase
        end else if(submit) begin
            off_s <= ahead_s;
            off_u <= ahead_u;
            off_v <= ahead_v;
            ahead_s <= ahead_s+1'b1;
            ahead_u <= ahead_u+1'b1;
            ahead_v <= ahead_v+1'b1;
        end
    end
    // 长度比较与分段选择分离，吸收队列最多滞留两个 64 位字。
    // u 的末字已在输入口截断。后续 v、盐和域字经常量切片跨字拼接。
    // KDF 输出两组、SPLIT 前四字、H 摘要、G 的后四字。读写按任务互斥。
    (* ram_style="distributed" *) reg [63:0] cache[0:31];
    wire cache_write = state==SQUEEZE && avail &&
        (job==KDF || (job==SPLIT && !xi[2]) || job==HASH_H || (job==HASH_G && xi[2]));
    wire [2:0] write_page = job==KDF ? {2'b0,xi[2]} : job==SPLIT ? 2 : job==HASH_H ? 3 : 4;
    reg [2:0] page;
    always @(posedge clk) begin
        if(cache_write) cache[{write_page,xi[1:0]}] <= word;
        if(state==INIT)
            page <= job==SPLIT ? 0 : job==SECRET ? 2 : job==EPHEMERAL ? 4 : 3;
        else if(submit && job==HASH_J && xi==3) page <= 1;
    end
    wire [63:0] cached = cache[{page,xi[1:0]}];
    wire [63:0] message_word = msg[64*xi[1:0]+:64];
    // 0/1 私钥种子，2/3 公钥种子，4/5 G 密钥，6/7 J 密钥，8 盐。
    // LOAD 同写两半，SQUEEZE 按 xi[0] 单写一半。读只在 ABSORB 或 SEND 消费。
    (* ram_style="distributed" *) reg [63:0] field_lo[0:15], field_hi[0:15];
    wire field_load = load && (io_idx<2 || last_load);
    wire field_hash = state==SQUEEZE && avail &&
        ((job==SPLIT && xi>=4) || (job==HASH_G && xi<4) || job==HASH_J);
    wire [3:0] field_wr = field_load ?
        (io_idx<2 ? {2'b00,operation==ENCAPS,io_idx[0]} : 4'd8) :
        {job==SPLIT ? 3'd1 : job==HASH_G ? 3'd2 : 3'd3,xi[1]};
    always @(posedge clk) begin
        if(field_load || (field_hash && !xi[0])) field_lo[field_wr] <= field_load ? in_word[63:0] : word;
        if(field_load || (field_hash &&  xi[0])) field_hi[field_wr] <= field_load ? in_word[127:64] : word;
    end
    // FLUSH 准备首字，之后仅在握手时预取下一地址。三档 d 均为奇数。
    reg [3:0] field_rd;
    // INIT 预取第 0 个半字。握手推进时提前准备下一个半字，停顿或重读时保持。
    wire seed_page = job==PUBLIC || job==HASH_H;
    wire [3:0] field_first = job==KDF || seed_page ? {2'b00,seed_page,1'b0} : 4'd8;
    wire [9:0] reply_idx = state==FLUSH ? 0 : io_idx+10'd1;
    always @(posedge clk) begin
        if(state==INIT) field_rd <= field_first;
        else if(submit) field_rd[0] <= !field_rd[3] && (xi[1]^xi[0]);
        else if(state==FLUSH || send) begin
            if(operation==KEYGEN)
                field_rd <= reply_idx<2 ? {3'd1,reply_idx[0]} : {3'd0,reply_idx[0]^d[0]};
            else if(operation==ENCAPS && reply_idx==2*d-1) field_rd <= 4'd8;
            else field_rd <= {2'b01,operation==DECAPS && mismatch,reply_idx[0]};
        end
    end
    wire [127:0] field_value = {field_hi[field_rd],field_lo[field_rd]};
    wire [63:0] seed_word = field_value[64*xi[0]+:64];
    wire [63:0] salt_word = field_value[64*off_u[0]+:64];
    wire [63:0] stream = off_v<body ? v_q[64*off_v[0]+:64] :
                         final_word ? 64'd3 : salt_word;
    wire [63:0] joined = level==0 ? {fragment[55:0],prefix[7:0]} :
                         level==1 ? {fragment[47:0],prefix[15:0]} : {fragment[23:0],prefix};
    wire [39:0] residue = level==0 ? {32'd0,prev[63:56]} :
                          level==1 ? {24'd0,prev[63:48]} : prev[63:24];
    wire [7:0] kbytes = {2'b0,kw,3'b0};
    reg [63:0] payload;
    always @* begin
        case(job)
            KDF: payload = final_word ? kbytes : seed_word;
            SPLIT: payload = final_word ? 64'd2 : cached;
            SECRET: payload = final_word ? 0 : cached;
            PUBLIC: payload = final_word ? 0 : seed_word;
            EPHEMERAL: payload = final_word ? 0 : cached;
            HASH_H: begin
                if(off_s[10]) payload = seed_word;
                else if(final_word) payload = (s_q[63:0]&byte_mask) | domain;
                else payload = s_q[64*xi[0]+:64];
            end
            HASH_G: begin
                if(off_s[10]) payload = cached;
                else if(off_u[10]) payload = message_word;
                else payload = final_word ? 0 : salt_word;
            end
            default: begin
                if(xi<4) payload = cached;
                else if(xi<8 && off_u[10]) payload = cached;
                else if(off_v[10]) payload = u_q[64*off_u[0]+:64];
                else payload = stream;
            end
        endcase
    end
    always @(posedge clk) begin
        if(!rst_n || state==INIT) begin
            pending <= 0;
            buffered <= 0;
        end else if(advance) begin
            pending <= buffered;
            terminal <= end_q;
            packet <= splice ? joined : fragment;
            buffered <= submit;
            if(submit) begin
                fragment <= payload;
                end_q <= final_word;
                splice <= job==HASH_J && !off_v[10];
                prefix <= off_v==0 ? u_tail[39:0] : residue;
                prev <= stream;
            end
        end
    end
    hqc_tri_sponge sponge (
        .clk(clk), .rst_n(rst_n), .start(state==INIT),
        .shake(job==KDF || job==PUBLIC || sampling), .wide(job==SPLIT || job==HASH_G),
        .valid(pending), .last(terminal), .size(size), .data(packet),
        .ready(sponge_ready), .avail(avail), .word(word), .take(consume)
    );
    hqc_tri_support sampler (
        .clk(clk), .rst_n(rst_n), .start(state==INIT && sampling),
        .encryption(job==EPHEMERAL), .mode(level), .avail(state==SQUEEZE && avail),
        .word(word), .take(sample_take), .done(sample_done), .early(sample_early), .y_ready(y_ready), .half_ready(), .quarter_ready(quarter_ready),
        .pos_addr(next_slot), .position(position),
        .vec_addr({p_op==ENCAPS && !p_second,add_addr}), .vector(extra)
    );

    // 同步读口按状态分时。重加密输出和原密文延迟一拍比较，所有字都参与，不提前退出。
    wire [9:0] io_next = send ? io_idx+1'b1 : io_idx;
    wire [9:0] so = io_next-2;
    wire [9:0] vo = io_next-d;
    wire outputting = state==FLUSH || state==SEND;
    wire verify = operation==DECAPS && p_op==ENCAPS && running && p_out;
    // J 仅需原 u、v，s 的同步读口继续为重加密第二乘预取。
    wire hash_read = state==PREP || state==ABSORB;
    wire [8:0] s_rd = outputting ? so[8:0] : hash_read && job==HASH_H ? next_s[9:1] : p_next;
    wire [8:0] u_rd = outputting ? io_next[8:0] : verify ? p_addr : hash_read && job==HASH_J ? next_u[9:1] : p_next;
    wire [8:0] v_rd = outputting ? vo[8:0] : verify ? p_addr : hash_read && job==HASH_J ? next_v[9:1] : add_addr;
    reg [63:0] lo;
    reg [127:0] compare_q;
    reg check_q, check_qq, u_check_q;
    reg [15:0] different;
    for(genvar a=0;a<16;a=a+1) begin: mismatch_lane
        always @(posedge clk)
            different[a] <= compare_q[a*8+:8] != (u_check_q ? u_q[a*8+:8] : v_q[a*8+:8]);
    end
    wire [9:0] load_idx = io_idx-2;
    wire [9:0] load_v = load_idx-d;
    wire [127:0] trimmed = is_tail ? {64'b0,in_word[63:0]&byte_mask} : in_word;
    wire pub = state==SQUEEZE && job==PUBLIC && avail;
    wire vector_in = load && io_idx>=2 && !past_tail;
    wire write_h = pub && (squeeze_last || xi[0]);
    wire write_s = (vector_in && operation==ENCAPS) || (running && p_out && kind==0);
    wire write_u = (vector_in && operation==DECAPS) ||
                   (state==RUN && p_out && kind==1 && operation==ENCAPS);
    wire write_v = (load && past_tail && !last_load && operation==DECAPS) ||
                   (state==RUN && p_out && kind==2 && operation==ENCAPS);
    wire [8:0] su_addr = load ? load_idx[8:0] : p_addr;
    wire [8:0] v_addr = load ? load_v[8:0] : p_addr;
    wire [127:0] su_value = load ? trimmed : result;
    always @(posedge clk) begin
        if(state==LAUNCH) written_s <= 0;
        else if(write_s) written_s <= p_addr+1'b1;
        s_fetched <= submit ? (ahead_s[9:1] < written_s) : (off_s[9:1] < written_s);
        s_q <= s[s_rd];
        u_q <= u[u_rd];
        v_q <= v[v_rd];
        if(pub && !xi[0]) lo <= word;
        h_valid <= write_h;
        h_stream <= xi[0] ? {word,lo} : {64'b0,word&bit_mask};
        if(write_s) s[su_addr] <= su_value;
        if(write_u) u[su_addr] <= su_value;
        if(write_v) v[v_addr] <= load ? in_word : result;
        check_q <= rst_n && verify;
        check_qq <= rst_n && check_q;
        compare_q <= result;
        u_check_q <= kind==1;
        if(!rst_n || state==IDLE) mismatch <= 0;
        else if(check_qq) mismatch <= mismatch | (|different);
    end

    // 每个对外字段各自对齐，实际参与哈希的始终是 C 接口规定的原始字节数。
    always @* begin
        out_word = 0;
        if(out_valid) begin
            if(operation==KEYGEN && io_idx>=2 && io_idx<d+2) out_word = s_q;
            else if(operation==ENCAPS && io_idx<d) out_word = u_q;
            else if(operation==ENCAPS && io_idx<2*d-1) out_word = v_q;
            else out_word = field_value;
        end
    end

    always @(posedge clk) begin
        done <= 0;
        if(!rst_n) begin
            state <= IDLE;
            pi <= 0;
            slot <= 0;
            background_q <= 0;
            stream_h <= 0;
        end else begin
            // 重加密与 J 各自前进，发射表和输入指针不受海绵等待影响。
            if(running) begin
                pi <= p_next;
                if(stream_h && h_valid && pi==tail) stream_h <= 0;
                slot <= next_slot;

                if(p_done) background_q <= 0;
            end
            if(p_msg) recovered <= {recovered[247:0],msg_byte};
            if(early_dec) begin
                pi <= 0;
                slot <= 0;
                background_q <= 1;
            end
            case(state)
                IDLE: if(start && cmd_ready) begin
                    level <= mode;
                    tail_in <= mode==0 ? 140 : mode==1 ? 282 : 452;
                    in_last <= op==KEYGEN ? 1 : op==ENCAPS ? public_last : encrypted_last;
                    out_last <= op==KEYGEN ? (mode==0 ? 142 : mode==1 ? 284 : 454) :
                                op==ENCAPS ? encrypted_last : 1;
                    operation <= op;
                    tail <= mode==0 ? 138 : mode==1 ? 280 : 450;
                    kw <= mode==0 ? 2 : mode==1 ? 3 : 4;
                    tail_bytes <= mode==0 ? 1 : mode==1 ? 2 : 5;
                    bit_mask <= mode==0 ? 64'h1f : mode==1 ? 64'h7ff : 64'h1fffffffff;
                    byte_mask <= mode==0 ? 64'hff : mode==1 ? 64'hffff : 64'hffffffffff;
                    io_idx <= 0;
                    state <= LOAD;
                end
                LOAD: if(load) begin
                    if(!field_load && operation==ENCAPS && past_tail)
                        input_msg[128*(io_idx[0]^1'b1)+:128] <= in_word;
                    if(!field_load && operation==DECAPS && is_tail)
                        u_tail <= in_word[63:0]&byte_mask;
                    if(last_load) begin
                        io_idx <= 0;
                        state <= INIT;
                        job <= operation==ENCAPS ? HASH_H : KDF;
                    end else io_idx <= io_idx+1'b1;
                end
                INIT: begin
                    xi <= 0;
                    if(job==SECRET && operation==DECAPS) p_op <= DECAPS;
                    state <= PREP;
                end
                // 吸收使用上一拍读回的字。比较抢占准备拍时，保持 xi 并重读。
                PREP: if(!verify) state <= ABSORB;
                ABSORB: begin
                    if(verify) state <= PREP;
                    if(submit) begin
                        xi <= final_word ? 0 : xi+1'b1;
                        if(final_word) state <= SQUEEZE;
                    end
                end
                SQUEEZE: if(sampling) begin
                    // 复用 h 后不再等待稠密装载。r1 提交四分之一时即可加载预排表。
                    if(sample_done || (operation==DECAPS ? quarter_ready : sample_early)) begin
                        if(job==SECRET && operation==DECAPS) state <= JOIN_DEC;
                        else begin
                            p_op <= job==SECRET ? KEYGEN : ENCAPS;
                            state <= LAUNCH;
                        end
                    end
                end else if(avail) begin
                    xi <= xi+1'b1;
                    case(job)
                        KDF: begin
                            if(squeeze_last) begin job <= SPLIT; state <= INIT; end
                        end
                        SPLIT: begin
                            if(squeeze_last) begin job <= SECRET; state <= INIT; end
                        end
                        PUBLIC: if(squeeze_last) begin
                            if(operation==DECAPS) begin job <= HASH_H; state <= INIT; end
                            else state <= RUN;
                        end
                        HASH_H: begin
                            if(squeeze_last) state <= JOIN_H;
                        end
                        HASH_G: begin
                            if(squeeze_last) begin job <= EPHEMERAL; state <= INIT; end
                        end
                        HASH_J: begin
                            if(squeeze_last) state <= JOIN_J;
                        end
                    endcase
                end
                LAUNCH: if(p_ready) begin
                    pi <= 0;
                    slot <= 0;
                    if(resident) begin
                        job <= HASH_J;
                        state <= INIT;
                        background_q <= 1;
                    end else begin
                        stream_h <= 1;
                        background_q <= 1;
                        job <= PUBLIC;
                        state <= INIT;
                    end
                end
                RUN: if(p_done) state <= RETIRE;
                // 解码尾段与 h 展开、s 重建并行。G 同时依赖消息与 H 的摘要。
                JOIN_DEC: if(!background_q) begin p_op <= KEYGEN; state <= LAUNCH; end
                JOIN_H: if(!background_q && !decoding) begin job <= HASH_G; state <= INIT; end
                JOIN_J: if(!background_q && !check_q && !check_qq) state <= FLUSH;
                RETIRE: state <= FLUSH;
                FLUSH: state <= SEND;
                SEND: if(send) begin
                    io_idx <= io_idx+1'b1;
                    if(io_idx==out_last) begin done <= 1; state <= IDLE; end
                end
                default: state <= IDLE;
            endcase
        end
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n) begin
        if(hash_read && (ahead_s!==off_s+11'd1 || ahead_u!==off_u+11'd1 || ahead_v!==off_v+11'd1))
            $fatal(1,"stream address prediction");
        if(hash_read && job==HASH_J && take_j!==submit) $fatal(1,"J wait");
        if(submit && field_rd!== (job==KDF ? {3'd0,xi[1]} : seed_page ? {3'd1,xi[1]} : 4'd8))
            $fatal(1,"field lookahead");
        if(load && (is_tail!==(io_idx==tail_in) || past_tail!==(io_idx>tail_in) ||
                    last_load!==(io_idx==in_last))) $fatal(1,"load boundary");
        if(submit && final_word!==(xi==endpoint)) $fatal(1,"absorb boundary");
        if(state==SQUEEZE && !sampling && avail && squeeze_last!==(xi==before_end+1'b1))
            $fatal(1,"squeeze boundary");
        if(early_dec && (!p_ready || p_op!=DECAPS || background_q)) $fatal(1,"early decrypt");
        if(p_op==DECAPS && running && sampler.save && sampler.group_id==0)
            $fatal(1,"position overwritten");
        if(submit && job==HASH_H && !off_s[10] && operation==DECAPS && off_s[9:1]>=written_s)
            $fatal(1,"s consumed before write");
        if(pke.path.valid && p_op!=DECAPS && sampler.phase!=0) $fatal(1,"sampler not drained");
        if(quarter_ready && operation==DECAPS && (state!=SQUEEZE || job!=EPHEMERAL || !p_ready))
            $fatal(1,"quarter launch");
        if(sample_early && (job!=EPHEMERAL || state!=SQUEEZE)) $fatal(1,"early");
        if(stream_h && h_valid && (!p_in || !running)) $fatal(1,"h overrun");
        if(p_out && stream_h) $fatal(1,"h ordering");
        if(p_out && kind==3 && verify) $fatal(1,"ciphertext port collision");
    end
    // synthesis translate_on
endmodule
