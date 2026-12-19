// 第三十五轮。双路半字乘法复用，无 DSP。
// 作用：三档共用定重采样，密钥按 y、x，加密按 r2、e、r1 顺序消费同一字节流。
// 第三十四轮第五版：候选表读地址提前寄存，首项在 DRAW 准备，后续项在 PROBE 和提交沿前移。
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
    reg [15:0] mu;
    reg [23:0] threshold;
    reg [7:0] tail_pair, addr;
    reg [7:0] count, last, penultimate, draw_idx;
    reg draw_last, complete;
    reg [1:0] group_id;
    reg [87:0] reservoir;
    reg [3:0] fill;
    // 该沿 r2 和 e 已完成，r1 尚未写完。位图读口只在 done 后恢复正常工作。
    assign early = phase==PROBE && enc && group_id==2;
    wire [3:0] need = enc ? 4 : 3;
    // 只在本批必有下一项时同步补字。末项仍严格按缺字请求。
    assign take = phase==DRAW && (fill<need || (!draw_last && fill<(enc ? 8 : 6)));
    wire [3:0] remain = fill>=need ? fill-need : fill;
    wire [87:0] retained = fill<need ? reservoir : enc ? reservoir>>32 : reservoir>>24;
    wire issue = phase==DRAW && fill>=need && (enc || reservoir[23:0]<threshold);

    // 第三十五轮双路。两条流水各分成四个 4×16 部分积，寄存后分两级合并。
    // 密钥复用另一条流水乘回 n；加密两路同拍处理同一候选的高低半字。
    function automatic [15:0] reciprocal(input [1:0] family);
        reciprocal = family==0 ? 16'd60769 : family==1 ? 16'd29950 : 16'd18629;
    endfunction
    reg [15:0] xh,xl,fh,fl;
    (* use_dsp="no" *) reg [19:0] h1[0:3],l1[0:3];
    reg [23:0] ha,hb,la,lb;
    reg [31:0] hi,lo;
    for(genvar i=0;i<4;i=i+1) begin: limb
        always @(posedge clk) begin
            h1[i] <= xh[4*i+:4]*fh;
            l1[i] <= xl[4*i+:4]*fl;
        end
    end
    reg [9:0] valid;
    reg [7:0] adr[0:9];
    reg [16:0] key_pipe[0:7];
    reg [31:0] scaled;
    reg [16:0] residue;
    reg [15:0] ep,sk;
    (* ram_style="distributed" *) reg [15:0] support[0:255], pending[0:149];
    wire write_candidate=enc ? valid[5] : valid[9];
    wire [7:0] wa=enc ? adr[5] : adr[9];
    wire [15:0] mapped=enc ? ep : sk;
    always @(posedge clk) begin
        if(!rst_n || start) valid<=0;
        else valid<={enc ? 4'b0 : valid[8:5],valid[4:0],issue};
        adr[0]<=draw_idx;
        for(integer d=1;d<10;d=d+1) adr[d]<=adr[d-1];
        key_pipe[0]<=reservoir[16:0];
        for(integer d=1;d<8;d=d+1) key_pipe[d]<=key_pipe[d-1];
        xh<=enc ? reservoir[31:16] : reservoir[23:8];
        fh<=enc ? span : mu;
        xl<=enc ? reservoir[15:0] : {6'b0,hi[31:22]};
        fl<=enc ? span : n;
        ha<=h1[0]+{h1[1],4'b0};
        hb<=h1[2]+{h1[3],4'b0};
        la<=l1[0]+{l1[1],4'b0};
        lb<=l1[2]+{l1[3],4'b0};
        hi<=ha+{hb,8'b0};
        lo<=la+{lb,8'b0};
        scaled<=hi+lo[31:16];
        ep<=scaled[31:16]+adr[4];
        // 商至多少一，x-q*n 小于 2n，仅需保留 17 位。
        residue<=key_pipe[7]-lo[16:0];
        sk<=residue>=n ? residue-n : residue;
        if(write_candidate) pending[wa]<=mapped;
    end

    // 清表时两口分别写偶、奇地址。其余时间 A 写结果，B 读候选或回退字。
    (* ram_style="block" *) reg [127:0] bitmap[0:1023];
    reg [15:0] candidate, ahead, hit_bits;
    reg [127:0] updated;
    reg forwarded;
    wire bank = group_id==2;
    wire hit = hit_bits[candidate[3:0]];
    wire patch = phase==RESOLVE && hit;
    wire [15:0] index = enc && hit ? {8'b0,count} : candidate;
    wire commit = phase==RESOLVE || phase==STORE;
    wire save = phase==RESOLVE || (phase==STORE && !hit);
    wire [127:0] prior = forwarded ? updated : vector;
    wire [9:0] wr = clearing ? {bank,addr,1'b0} : {bank,index[15:7]};
    wire [127:0] fallback_word = vector | (128'b1<<count[6:0]);
    wire [127:0] data = clearing ? 0 : enc && hit ? fallback_word : updated;
    reg has_next;
    // 不经过回退索引选择器再比较两个地址。命中只在最后选择比较结果。
    wire same_candidate = candidate[15:7]==ahead[15:7];
    wire same_fallback = {8'b0,count[7]}==ahead[15:7];
    wire bypass = has_next && (hit ? phase==RESOLVE && same_fallback : commit && same_candidate);
    wire [9:0] rd = clearing ? {bank,addr,1'b1} :
                    phase==PROBE ? {bank,candidate[15:7]} :
                    phase==CAPTURE ? {bank,8'b0,count[7]} :
                    commit ? {bank,ahead[15:7]} : vec_addr;
    always @(posedge clk) if(clearing || save) bitmap[wr] <= data;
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
    wire [7:0] first = enc ? last : count;
    reg [7:0] pending_addr;
    wire more = enc ? pending_addr!=0 : pending_addr!=last;
    // pending_addr 兼任读游标。CAPTURE 直接读寄存地址，提交沿用旧地址更新加密序号。
    always @(posedge clk) begin
        if(!rst_n || start) begin
            pending_addr <= 0;
            has_next <= 0;
        end else if(phase==DRAW) begin
            pending_addr <= first;
            has_next <= 1;
        end else if(phase==PROBE || (commit && has_next)) begin
            pending_addr <= more ? pending_addr+(enc ? 8'hff : 8'd1) : 8'd0;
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
            span <= mode==0 ? 17669 : mode==1 ? 35851 : 57637;
            mu <= reciprocal(mode);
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
            draw_idx <= 0;
            draw_last <= 0;
            phase <= DRAW;
        end else begin
            if(clearing) begin
                addr <= addr+1'b1;
                if(addr==tail_pair) clearing <= 0;
            end
            case(phase)
                DRAW: begin
                    if(take && avail) begin
                        reservoir <= retained | ({24'b0,word}<<{remain[1:0],3'b0});
                        fill <= remain+8;
                    end else begin
                        reservoir <= retained;
                        fill <= remain;
                    end
                    if(issue) begin
                        if(draw_last) phase <= DRAIN;
                        else begin
                            draw_idx <= draw_idx+1'b1;
                            draw_last <= draw_idx==penultimate;
                            if(enc) span <= span-1'b1;
                        end
                    end
                end
                DRAIN: if(!clearing && valid==0) begin
                    candidate <= pending_word;
                    count <= pending_addr;
                    phase <= PROBE;
                end
                PROBE: phase <= CAPTURE;
                CAPTURE: begin
                    ahead <= pending_word;
                    phase <= enc ? RESOLVE : STORE;
                end
                RESOLVE,STORE: begin
                    if(enc) begin
                        if(has_next) count <= pending_addr;
                    end else if(!hit) count <= count+1'b1;
                    if(has_next) begin
                        candidate <= ahead;
                        phase <= CAPTURE;
                    end else phase <= NEXT;
                end
                NEXT: if(!complete) begin
                    draw_idx <= count;
                    draw_last <= count==last;
                    phase <= DRAW;
                end else if(group_id==(enc ? 2 : 1)) begin
                    done <= 1;
                    phase <= IDLE;
                end else begin
                    group_id <= group_id+1'b1;
                    addr <= 0;
                    clearing <= 1;
                    count <= 0;
                    draw_idx <= 0;
                    draw_last <= 0;
                    span <= n;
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
        if(take && remain>=need) $fatal(1,"extra input request");
        if(write_candidate && (wa>last || mapped>=n)) $fatal(1,"mapped position");
    end
    // synthesis translate_on
endmodule
