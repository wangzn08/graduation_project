// 迭代：仿真核验逐字读取严格晚于对应块提交。
// 迭代：末六块计算与结果输出重叠。
// 作用：按位置并行累加稀疏环乘，按 128 位写回，复用驻留结果端口。
// 迭代：area20 四抽头读取分布式窗口，按组预取位置，屏蔽尾组空抽头。
module hqc_mul_fir_word #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1,WINDOW_MODE=1,W=256)(
    input wire clk,rst_n,start,consumer_ready,input wire [6:0] weight,
    input wire index_we,input wire [6:0] index_address,input wire [14:0] index_data,
    output wire [7:0] src_re,output wire [47:0] src_row,input wire [1023:0] src_rdata,input wire [7:0] src_rvalid,
    output reg result_we,output reg [7:0] result_waddr,output reg [127:0] result_wdata,
    output wire result_preview_valid,output wire [7:0] result_preview_addr,
    input wire stream_result,product_re,product_we,input wire [7:0] product_raddr,product_waddr,
    input wire [127:0] product_wdata,output wire product_rvalid,output wire [127:0] product_rdata,
    output wire busy,done
);
    localparam CHUNKS=W/128, F=$clog2(W), BLOCKS=(N+W-1)/W, TAPS=4;
    localparam IDLE=0,LOAD=1,DOT=2,DRAIN=3,FINISH=4;
    reg [2:0] state;
    reg [6:0] count, tap;
    reg [7:0] block_num, issue, loaded;
    wire group_end=tap+TAPS>=count;
    wire [6:0] next_group=state==DOT && !group_end ? tap/TAPS+1 : 0;
    // synthesis translate_off
    always @(posedge clk) if(rst_n && index_we && state==DOT)
        $fatal(1,"overwriting locations during ring product");
    // synthesis translate_on
    wire request=state==LOAD && issue<WORDS;
    assign src_re=request ? 8'b1<<issue[2:0] : 0;
    assign src_row={8{1'b0,issue[7:3]}};
    wire [127:0] raw=src_rdata[127:0];
    wire write_input=state==LOAD && ((|src_rvalid) || loaded>=WORDS);
    // 作用：在装入时按 512 位步距构造相邻块，点积时按四个位置独立寻址。
    // 迭代：环尾五位与开头拼接，最后一个窗口超出有效移位范围的字补零。
    reg [511:0] head;
    reg [4:0] seam;
    reg [895:0] history;
    wire [127:0] load_word=loaded<WORDS-1 ? raw :
        {head[122:0],loaded==WORDS-1 ? raw[4:0] : seam};
    wire [1023:0] span={load_word,history};
    always @(posedge clk) if(write_input) begin
        history<=span[1023:128];
        if(loaded<4) head<={raw,head[511:128]};
        else if(loaded>=WORDS-1) begin
            seam<=head[127:123];
            head<={128'b0,head[511:128]};
        end
    end
    wire [W-1:0] aligned[0:TAPS-1];
    genvar i;
    for(i=0;i<TAPS;i=i+1) begin : g_lane
        (* ram_style="distributed" *) reg [14:0] positions[0:(MAX_W+TAPS-1)/TAPS-1];
        (* ram_style="distributed" *) reg [1023:0] windows[0:BLOCKS-1];
        reg [14:0] exponent,pos;
        wire [15:0] difference=(block_num*W)-exponent;
        reg [1023:0] window;
        reg [8:0] shift;
        reg [W+14:0] coarse;
        reg [3:0] fine;
        reg [2:0] active;
        reg [W-1:0] selected;
        assign aligned[i]=selected;
        always @(posedge clk) begin
            if(index_we && index_address%TAPS==i) positions[index_address/TAPS]<=index_data;
            if(write_input && loaded>=7 && loaded[1:0]==3)
                windows[loaded[7:2]-1'b1]<=span;
            exponent<=positions[next_group];
            pos<=difference[15] ? difference+N : difference;
            window<=windows[pos[14:9]];
            shift<=pos[8:0];
            coarse<=window>>{shift[8:4],4'b0};
            fine<=shift[3:0];
            active<={active[1:0],tap+i<count};
            selected<=active[2] ? coarse>>fine : 0;
        end
    end
    reg [W-1:0] acc;
    reg [3:0] token,first,last;
    reg [7:0] tags[0:3];
    wire [W-1:0] sum=aligned[0] ^ aligned[1] ^ aligned[2] ^ aligned[3] ^ (acc & {W{!first[3]}});
    reg [W-1:0] writeback;
    reg [7:0] write_addr, available;
    reg writing;
    reg [2:0] part;
    wire final_store=part==CHUNKS-1 || write_addr==WORDS-1;
    reg streaming,launched;
    reg [7:0] stream_addr;
    // synthesis translate_off
    always @(posedge clk) if(rst_n && streaming && count!=0 && stream_addr/CHUNKS>=available)
        $fatal(1,"FIR read before commit, word %0d",stream_addr);
    // synthesis translate_on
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
        token<=rst_n ? {token[2:0],state==DOT} : 0;
        first<={first[2:0],tap==0}; last<={last[2:0],group_end};
        tags[0]<=block_num; tags[1]<=tags[0]; tags[2]<=tags[1]; tags[3]<=tags[2];
        if(token[3]) acc<=sum;
        if(writing) begin
            part<=part+1'b1; writeback<=writeback>>128; write_addr<=write_addr+1'b1;
            if(final_store) begin writing<=0; available<=available+1'b1; end
        end
        if(token[3] && last[3]) begin
            part<=0; writing<=1; writeback<=sum; write_addr<=tags[3]*CHUNKS;
        end
        if(!launched && (state==DOT || state==DRAIN) && consumer_ready &&
           (count==0 || available>=BLOCKS-6)) begin
            streaming<=1; launched<=1;
        end
        if(streaming) begin stream_addr<=stream_addr+1'b1; if(stream_addr==WORDS-1) streaming<=0; end
        if(!rst_n) begin state<=IDLE; writing<=0; streaming<=0; launched<=0; end
        else case(state)
            IDLE: if(start) begin
                count<=weight; issue<=0; loaded<=0; block_num<=0; tap<=0;
                available<=0; launched<=0; stream_addr<=0; state<=weight==0 ? DRAIN : LOAD;
            end
            LOAD: begin
                if(request) issue<=issue+1'b1;
                if(write_input) begin
                    loaded<=loaded+1'b1;
                    if(loaded==(BLOCKS+1)*CHUNKS-1) state<=DOT;
                end
            end
            DOT: if(group_end) begin
                tap<=0; block_num<=block_num+1'b1;
                if(block_num==BLOCKS-1) state<=DRAIN;
                else if(count<=TAPS*(CHUNKS-1)) state<=5;
            end else tap<=tap+TAPS;
            // 极小权重时也给每个块的逐字写回留下足够间隔。
            5: if(!writing && token==0) state<=DOT;
            DRAIN: if(result_we && result_waddr==WORDS-1) state<=FINISH;
            default: state<=IDLE;
        endcase
    end
endmodule
