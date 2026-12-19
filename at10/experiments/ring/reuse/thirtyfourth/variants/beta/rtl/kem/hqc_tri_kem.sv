// 第三十四轮。三档共享六库双路环乘。
// 作用：HQC v5.1 三档单时钟 KEM。外部提供随机字节，字段按 128 位边界小端对齐。
// 第三十四轮。H 与解密、J 与重加密并发。四个主向量各用一个同步读口和一个写口。
// 第三十三轮并行对照：解封装时将拒绝哈希 J 与重加密重叠，原密文端口优先交给逐字比较。
// 复位同时中止两路，哈希完成后等待重加密结束和最后一次比较提交，再允许握手输出。
// 二版。密钥及封装的首乘与 h 展开并行，解封装重加密继续读取保存的 h。
// 结果索引提前一拍读加数，所有运算共用位图与密文原有端口。
module hqc_tri_kem (
    input wire clk, rst_n, start, input wire [1:0] mode, op, output wire cmd_ready,
    input wire in_valid, input wire [127:0] in_word, output wire in_ready,
    output wire out_valid, output reg [127:0] out_word, input wire out_ready,
    output reg done
);
    localparam KEYGEN=0, ENCAPS=1, DECAPS=2;
    localparam IDLE=0, LOAD=1, INIT=2, PREP=3, ABSORB=4, SQUEEZE=5,
               LAUNCH=6, RUN=7, RETIRE=8, FLUSH=9, SEND=10, JOIN_J=11, JOIN_H=12;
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
    wire [9:0] mwords = kw==2 ? 1 : 2;
    wire [9:0] in_last = operation==KEYGEN ? 1 :
                         operation==ENCAPS ? d+2+mwords : 2*d+1;
    wire [9:0] out_last = operation==KEYGEN ? d+3 :
                          operation==ENCAPS ? 2*d+1 : 1;
    assign cmd_ready = rst_n && state==IDLE && mode!=3 && op!=3;
    assign in_ready = rst_n && state==LOAD;
    assign out_valid = rst_n && state==SEND;
    wire load = in_valid && in_ready;
    wire send = out_valid && out_ready;

    reg [255:0] seed, seed_pke, sigma, seed_dk, seed_ek, msg, digest, theta, candidate, fallback;
    reg [127:0] salt;
    reg [63:0] u_tail;
    (* ram_style="block" *) reg [127:0] h[0:511], s[0:511], u[0:511], v[0:511];
    reg [127:0] h_q, s_q, u_q, v_q;
    reg mismatch;
    wire [255:0] selected = (operation==DECAPS && mismatch) ? fallback : candidate;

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
    wire [8:0] p_next = p_in && feeding ? (pi==tail ? 0 : pi+1'b1) : pi;
    wire [7:0] next_slot = p_pos ? slot+1'b1 : slot;
    wire [15:0] position;
    wire [127:0] extra;
    wire [127:0] dense = p_op==DECAPS ? u_q : p_second ? s_q : stream_h ? h_stream : h_q;
    wire [127:0] addend = p_op==DECAPS ? v_q : extra;
    hqc_tri_receive pke (
        .clk(clk), .rst_n(rst_n), .start(state==LAUNCH), .mode(level), .op(p_op),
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
    wire final_word = xi==endpoint;
    wire sponge_ready, avail, sample_take, sample_done;
    wire [63:0] word;
    wire sampling = job==SECRET || job==EPHEMERAL;
    wire consume = state==SQUEEZE && (!sampling || sample_take);
    reg pending, terminal, buffered, end_q, splice;
    reg [63:0] packet, fragment, prev;
    reg [39:0] prefix;
    wire advance = !pending || sponge_ready;
    wire submit = state==ABSORB && advance;
    wire [10:0] next_s = off_s+submit;
    wire [10:0] next_u = off_u+submit;
    wire [10:0] next_v = off_v+submit;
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
            case(job)
                HASH_H: begin endpoint <= body+4; size <= tail_bytes+1'b1; end
                HASH_G: begin endpoint <= ub+2; size <= 1; end
                HASH_J: begin endpoint <= sb+2; size <= tail_bytes+1'b1; end
                default: begin endpoint <= 4; size <= job==KDF || job==SPLIT; end
            endcase
        end else if(submit) begin
            off_s <= next_s;
            off_u <= next_u;
            off_v <= next_v;
        end
    end
    // 长度比较与分段选择分离，吸收队列最多滞留两个 64 位字。
    // u 的末字已在输入口截断。后续 v、盐和域字经常量切片跨字拼接。
    wire [63:0] message_word = msg[64*xi[1:0]+:64];
    wire [63:0] salt_word = salt[64*off_u[0]+:64];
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
            KDF: payload = final_word ? kbytes : seed[64*xi[1:0]+:64];
            SPLIT: payload = final_word ? 64'd2 : seed_pke[64*xi[1:0]+:64];
            SECRET: payload = final_word ? 0 : seed_dk[64*xi[1:0]+:64];
            PUBLIC: payload = final_word ? 0 : seed_ek[64*xi[1:0]+:64];
            EPHEMERAL: payload = final_word ? 0 : theta[64*xi[1:0]+:64];
            HASH_H: begin
                if(off_s[10]) payload = seed_ek[64*xi[1:0]+:64];
                else if(final_word) payload = (s_q[63:0]&byte_mask) | domain;
                else payload = s_q[64*xi[0]+:64];
            end
            HASH_G: begin
                if(off_s[10]) payload = digest[64*xi[1:0]+:64];
                else if(off_u[10]) payload = message_word;
                else payload = final_word ? 0 : salt_word;
            end
            default: begin
                if(xi<4) payload = digest[64*xi[1:0]+:64];
                else if(xi<8 && off_u[10]) payload = sigma[64*xi[1:0]+:64];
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
        .word(word), .take(sample_take), .done(sample_done),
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
    reg check_q, u_check_q;
    reg [127:0] compare_q;
    wire [9:0] load_idx = io_idx-2;
    wire [9:0] load_v = load_idx-d;
    wire [127:0] trimmed = load_idx==tail ? {64'b0,in_word[63:0]&byte_mask} : in_word;
    wire pub = state==SQUEEZE && job==PUBLIC && avail;
    wire vector_in = load && io_idx>=2 && load_idx<d;
    wire write_h = pub && (xi==body || xi[0]);
    wire write_s = (vector_in && operation==ENCAPS) || (state==RUN && p_out && kind==0);
    wire write_u = (vector_in && operation==DECAPS) ||
                   (state==RUN && p_out && kind==1 && operation==ENCAPS);
    wire write_v = (load && load_idx>=d && load_v<tail && operation==DECAPS) ||
                   (state==RUN && p_out && kind==2 && operation==ENCAPS);
    wire [8:0] su_addr = load ? load_idx[8:0] : p_addr;
    wire [8:0] v_addr = load ? load_v[8:0] : p_addr;
    wire [127:0] su_value = load ? trimmed : result;
    always @(posedge clk) begin
        h_q <= h[p_next];
        s_q <= s[s_rd];
        u_q <= u[u_rd];
        v_q <= v[v_rd];
        if(pub && !xi[0]) lo <= word;
        h_valid <= write_h;
        h_stream <= xi[0] ? {word,lo} : {64'b0,word&bit_mask};
        if(write_h && operation==DECAPS) h[xi[9:1]] <= xi[0] ? {word,lo} : {64'b0,word&bit_mask};
        if(write_s) s[su_addr] <= su_value;
        if(write_u) u[su_addr] <= su_value;
        if(write_v) v[v_addr] <= load ? in_word : result;
        check_q <= rst_n && verify;
        compare_q <= result;
        u_check_q <= kind==1;
        if(!rst_n || state==IDLE) mismatch <= 0;
        else if(check_q) mismatch <= mismatch | (compare_q!=(u_check_q ? u_q : v_q));
    end

    // 每个对外字段各自对齐，实际参与哈希的始终是 C 接口规定的原始字节数。
    always @* begin
        out_word = 0;
        if(out_valid) case(operation)
            KEYGEN: begin
                if(io_idx<2) out_word = seed_ek[128*io_idx[0]+:128];
                else if(io_idx<d+2) out_word = s_q;
                else out_word = seed[128*(io_idx[0]^d[0])+:128];
            end
            ENCAPS: begin
                if(io_idx<d) out_word = u_q;
                else if(io_idx<2*d-1) out_word = v_q;
                else if(io_idx==2*d-1) out_word = salt;
                else out_word = selected[128*io_idx[0]+:128];
            end
            DECAPS: out_word = selected[128*io_idx[0]+:128];
        endcase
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
                if(p_msg) msg[8*msg_addr+:8] <= msg_byte;
                if(p_done) background_q <= 0;
            end
            case(state)
                IDLE: if(start && cmd_ready) begin
                    level <= mode;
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
                    if(io_idx<2) begin
                        if(operation==ENCAPS) seed_ek[128*io_idx[0]+:128] <= in_word;
                        else seed[128*io_idx[0]+:128] <= in_word;
                    end else if(io_idx==in_last) salt <= in_word;
                    else if(operation==ENCAPS && load_idx>=d) msg[128*load_v[0]+:128] <= in_word;
                    else if(operation==DECAPS && load_idx==tail) u_tail <= trimmed[63:0];
                    if(io_idx==in_last) begin
                        io_idx <= 0;
                        state <= INIT;
                        job <= operation==ENCAPS ? HASH_H : KDF;
                    end else io_idx <= io_idx+1'b1;
                end
                INIT: begin xi <= 0; state <= PREP; end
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
                    if(sample_done) begin
                        p_op <= job==SECRET ? KEYGEN : ENCAPS;
                        state <= LAUNCH;
                    end
                end else if(avail) begin
                    xi <= xi+1'b1;
                    case(job)
                        KDF: begin
                            if(xi<4) seed_pke[64*xi[1:0]+:64] <= word;
                            else sigma[64*xi[1:0]+:64] <= word;
                            if(xi==3+kw) begin job <= SPLIT; state <= INIT; end
                        end
                        SPLIT: begin
                            if(xi<4) seed_dk[64*xi[1:0]+:64] <= word;
                            else seed_ek[64*xi[1:0]+:64] <= word;
                            if(xi==7) begin job <= SECRET; state <= INIT; end
                        end
                        PUBLIC: if(xi==body) state <= RUN;
                        HASH_H: begin
                            digest[64*xi[1:0]+:64] <= word;
                            if(xi==3) state <= JOIN_H;
                        end
                        HASH_G: begin
                            if(xi<4) candidate[64*xi[1:0]+:64] <= word;
                            else theta[64*xi[1:0]+:64] <= word;
                            if(xi==7) begin job <= EPHEMERAL; state <= INIT; end
                        end
                        HASH_J: begin
                            fallback[64*xi[1:0]+:64] <= word;
                            if(xi==3) state <= JOIN_J;
                        end
                    endcase
                end
                LAUNCH: if(p_ready) begin
                    pi <= 0;
                    slot <= 0;
                    if(operation==DECAPS && p_op!=KEYGEN) begin
                        job <= p_op==DECAPS ? HASH_H : HASH_J;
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
                JOIN_H: if(!background_q) begin job <= HASH_G; state <= INIT; end
                JOIN_J: if(!background_q && !check_q) state <= FLUSH;
                RETIRE: begin
                    if(operation!=DECAPS) state <= FLUSH;
                    else begin p_op <= DECAPS; state <= LAUNCH; end
                end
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
        if(stream_h && h_valid && (!p_in || !running)) $fatal(1,"h overrun");
        if(p_out && stream_h) $fatal(1,"h ordering");
        if(p_out && kind==3 && verify) $fatal(1,"ciphertext port collision");
    end
    // synthesis translate_on
endmodule
