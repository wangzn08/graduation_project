// 迭代：256 位环乘按 64 位步距将重叠窗口写入双端口 BRAM，缩小移位网络。
// 迭代：组索引在稠密字装入期间串行写入 128×15 位 BRAM，计算预读下一位置。
// 作用：逐字装入稠密多项式，以一个抽头计算 128 或 256 位输出块，结果存入共享双口 RAM。
// 迭代：20k LUT 实验，输入按偶奇块分库，按环长补齐尾部，沿用连续 139 字的结果接口。
module hqc_mul_fir_word #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1,WINDOW_MODE=1,W=256)(
    input wire clk,rst_n,start,consumer_ready,input wire [6:0] weight,
    output wire idx_re,output wire [3:0] idx_group,input wire [119:0] idx_rdata,input wire [7:0] idx_rvalid,
    output wire [7:0] src_re,output wire [47:0] src_row,input wire [1023:0] src_rdata,input wire [7:0] src_rvalid,
    output reg result_we,output reg [7:0] result_waddr,output reg [127:0] result_wdata,
    output wire result_preview_valid,output wire [7:0] result_preview_addr,
    input wire stream_result,product_re,product_we,input wire [7:0] product_raddr,product_waddr,
    input wire [127:0] product_wdata,output wire product_rvalid,output wire [127:0] product_rdata,
    output wire busy,done
);
    localparam CHUNKS=W/128, F=$clog2(W), BLOCKS=(N+W-1)/W, ROWS=(BLOCKS+3)/2;
    localparam IDLE=0,LOAD=1,DOT=2,DRAIN=3,FINISH=4;
    reg [2:0] state;
    reg [6:0] count, tap;
    reg [7:0] block_num, issue, loaded;
    reg [3:0] coeff_issue, coeff_return;
    // 装载稠密操作数期间，每八拍请求一组索引，将八个位置顺序写入窄 BRAM。
    (* ram_style="block" *) reg [14:0] positions [0:127];
    reg [119:0] incoming_positions;
    reg [2:0] request_phase, remaining;
    reg [6:0] index_write;
    reg [14:0] exponent;
    assign idx_re=state==LOAD && request_phase==0 && {coeff_issue,3'b0}<count;
    assign idx_group=coeff_issue;
    wire request=state==LOAD && issue<WORDS;
    assign src_re=request ? 8'b1<<issue[2:0] : 0;
    assign src_row={8{1'b0,issue[7:3]}};
    wire [127:0] raw=src_rdata[127:0];
    wire write_input=state==LOAD && ((|src_rvalid) || loaded>=WORDS);
    reg [W-1:0] head;
    wire [W+127:0] extension={123'b0,head,raw[4:0]};
    // 环尾的五个真实系数后面紧接向量开头，后续额外写入 CHUNKS 个字。
    wire [127:0] load_word;
    if (CHUNKS==1) assign load_word=loaded==WORDS-1 ? extension[127:0] :
                                      loaded==WORDS ? extension[255:128] : raw;
    else begin : g_padding
        wire [127:0] extended [0:CHUNKS];
        genvar n;
        for(n=0;n<=CHUNKS;n=n+1) assign extended[n]=extension[128*n+:128];
        assign load_word=loaded<WORDS-1 ? raw : extended[loaded-(WORDS-1)];
    end

    wire [15:0] difference=({8'b0,block_num}<<F)-exponent;
    reg [14:0] pos;
    // 相邻三字形成两个间隔 64 位的窗口，装入时双口同时写，计算时只需一次读。
    reg [127:0] older, previous;
    reg [5:0] shift;
    reg [319:0] window;
    wire [383:0] triple={load_word,previous,older};
    wire push_pair=write_input && loaded>=2;
    wire [8:0] left_addr={(loaded-8'd2),1'b0};
    wire [8:0] port_a=push_pair ? left_addr : pos[14:6];
    (* ram_style="block" *) reg [319:0] windows[0:511];
    always @(posedge clk) begin
        if(write_input) begin
            older<=previous;
            previous<=load_word;
            if(loaded==0) head[127:0]<=raw;
            if(loaded==1) head[255:128]<=raw;
        end
    end
    always @(posedge clk) begin
        if(push_pair) windows[port_a]<=triple[319:0];
        window<=windows[port_a];
    end
    always @(posedge clk) begin
        if(push_pair) windows[left_addr+1'b1]<=triple[383:64];
    end
    reg [W+14:0] coarse;
    reg [3:0] fine;
    reg [W-1:0] aligned,acc;
    reg [3:0] token,first,last;
    reg [7:0] tags[0:3];
    wire [W-1:0] sum=aligned ^ (acc & {W{!first[3]}});
    reg [W-1:0] writeback;
    reg [7:0] write_addr, available;
    reg writing;
    wire final_store=write_addr%CHUNKS==CHUNKS-1 || write_addr==WORDS-1;
    reg streaming,launched;
    reg [7:0] stream_addr;
    assign result_preview_valid=streaming;
    assign result_preview_addr=stream_addr;
    (* ram_style="block" *) reg [127:0] product [0:WORDS-1];
    wire zero=streaming && count==0;
    wire [7:0] wa=product_we ? product_waddr : zero ? stream_addr : write_addr;
    wire [127:0] wd=product_we ? product_wdata : zero ? 128'b0 : writeback[127:0];
    wire [7:0] ra=product_re ? product_raddr : stream_addr;
    reg [127:0] rd, pipe1,pipe2,pipe3;
    reg [7:0] addr0,addr1,addr2,addr3;
    reg [3:0] valid;
    reg resident_valid;
    assign product_rdata=stream_result && valid[3] ? pipe3 : rd;
    assign product_rvalid=resident_valid || (stream_result && valid[3]);
    assign done=state==FINISH;
    assign busy=state!=IDLE && state!=FINISH;
    always @(posedge clk) begin
        if(rst_n && (product_we || zero || writing)) product[wa]<=!product_we && wa==WORDS-1 ? {123'b0,wd[4:0]} : wd;
        rd<=product[ra];
        resident_valid<=rst_n && product_re;
        pipe1<=count==0 ? 0 : rd; pipe2<=pipe1; pipe3<=pipe2;
        valid<=rst_n ? {valid[2:0],streaming} : 0;
        addr0<=stream_addr; addr1<=addr0; addr2<=addr1; addr3<=addr2;
        result_we<=rst_n && valid[3]; result_waddr<=addr3; result_wdata<=pipe3;
        // DOT 中预读下一位置；首拍及每个块的边界均预读位置零。
        exponent<=positions[state==DOT && tap+1'b1<count ? tap+1'b1 : 7'd0];
        if(state==LOAD) request_phase<=request_phase+1'b1;
        if(idx_re) coeff_issue<=coeff_issue+1'b1;
        if(&idx_rvalid) begin
            incoming_positions<=idx_rdata;
            remaining<=7;
        end else if(remaining!=0) begin
            incoming_positions<=incoming_positions<<15;
            remaining<=remaining-1'b1;
        end
        if(remaining!=0 || (&idx_rvalid)) begin
            positions[index_write]<=(&idx_rvalid) ? idx_rdata[119:105] : incoming_positions[104:90];
            index_write<=index_write+1'b1;
        end
        pos<=difference[15] ? difference+N : difference;
        shift<=pos[5:0];
        coarse<=window>>{shift[5:4],4'b0}; fine<=shift[3:0]; aligned<=coarse>>fine;
        token<=rst_n ? {token[2:0],state==DOT} : 0;
        first<={first[2:0],tap==0}; last<={last[2:0],tap+1'b1==count};
        tags[0]<=block_num; tags[1]<=tags[0]; tags[2]<=tags[1]; tags[3]<=tags[2];
        if(token[3]) acc<=sum;
        if(writing) begin
            writeback<=writeback>>128; write_addr<=write_addr+1'b1;
            if(final_store) begin writing<=0; available<=available+1'b1; end
        end
        if(token[3] && last[3]) begin
            writing<=1; writeback<=sum; write_addr<=tags[3]*CHUNKS;
        end
        if(!launched && state==DRAIN && consumer_ready && (count==0 || available==BLOCKS)) begin
            streaming<=1; launched<=1;
        end
        if(streaming) begin stream_addr<=stream_addr+1'b1; if(stream_addr==WORDS-1) streaming<=0; end
        if(!rst_n) begin state<=IDLE; writing<=0; streaming<=0; launched<=0; end
        else case(state)
            IDLE: if(start) begin
                count<=weight; request_phase<=0; index_write<=0; remaining<=0; coeff_issue<=0; issue<=0; loaded<=0; block_num<=0; tap<=0;
                available<=0; launched<=0; stream_addr<=0; state<=weight==0 ? DRAIN : LOAD;
            end
            LOAD: begin
                if(request) issue<=issue+1'b1;
                if(write_input) begin
                    loaded<=loaded+1'b1;
                    if(loaded==WORDS-1+CHUNKS) state<=DOT;
                end
            end
            DOT: if(tap+1'b1==count) begin
                tap<=0; block_num<=block_num+1'b1;
                if(block_num==BLOCKS-1) state<=DRAIN;
                else if(count<CHUNKS) state<=5;
            end else tap<=tap+1'b1;
            // 极小权重时也给每个块的逐字写回留下足够间隔。
            5: if(!writing && token==0) state<=DOT;
            DRAIN: if(result_we && result_waddr==WORDS-1) state<=FINISH;
            default: state<=IDLE;
        endcase
    end
endmodule
