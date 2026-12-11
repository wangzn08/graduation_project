// 作用：按输出块直接计算环乘积，物理 bank 按字偏移分桶异或，逐字合并。
// 迭代：先按输出块分桶，后加入 64 位分块、LUTRAM 索引表，连续输出在末块计算时启动。
module hqc_mul_gather #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1, WINDOW_MODE=1, DIGIT=128, DIRECT_RETIRE=0, COMPACT=0)(
    input wire clk,rst_n,start, input wire [6:0] weight,
    output wire idx_re, output wire [3:0] idx_group, input wire [119:0] idx_rdata,
    input wire [7:0] idx_rvalid, output wire [7:0] src_re, output wire [47:0] src_row,
    input wire [1023:0] src_rdata, input wire [7:0] src_rvalid,
    output reg result_we, output reg [7:0] result_waddr, output reg [127:0] result_wdata,
    output wire result_preview_valid, output wire [7:0] result_preview_addr,
    input wire stream_result,product_re,product_we, input wire [7:0] product_raddr,product_waddr,
    input wire [127:0] product_wdata, output wire product_rvalid, output wire [127:0] product_rdata,
    output wire busy,done
);
    localparam LANES=1024/DIGIT, LB=$clog2(LANES), FB=$clog2(DIGIT), PER_WORD=128/DIGIT;
    localparam IDLE=0,LOAD=1,SCAN=2,DRAIN=3,FINISH=4, WAIT_RETIRE=5;
    reg [2:0] state;
    reg [6:0] count,term;
    reg [4:0] tile,request_tile;
    reg [3:0] fetch_group,return_group;
    (* ram_style=COMPACT ? "distributed" : "auto" *) reg [119:0] groups[0:9];
    wire [14:0] index=groups[term[6:3]][(7-term[2:0])*15+:15];
    assign busy=state!=IDLE && state!=FINISH;
    assign done=state==FINISH;
    assign idx_group=fetch_group;
    assign idx_re=state==LOAD && {fetch_group,3'b0}<count;
    wire request=state==LOAD && request_tile<18 && count!=0;
    assign src_re=!request ? 0 : request_tile==17 ? 8'h07 : 8'hff;
    assign src_row={8{1'b0,request_tile}};
    reg [2:0] pending;
    reg [4:0] rows[3];
    // synthesis translate_off
    always @(posedge clk) if(rst_n && pending[2]) begin
        if(rows[2]==17 ? src_rvalid[2:0]!==3'b111 : src_rvalid!==8'hff)
            $fatal(1,"missing dense tile %0d", rows[2]);
    end
    // synthesis translate_on
    wire [1023:0] raw;
    for(genvar b=0;b<8;b++) assign raw[b*128+:128]=src_rdata[(7-b)*128+:128];
    reg [1023:0] head;
    reg append;
    // Word 138 has five live bits. Append the first 1023 bits contiguously at bit N.
    wire [1023:0] incoming=append ? {763'b0,head[1023:763]} :
                         rows[2]==17 ? {head[762:0],raw[260:0]} : raw;
    reg [14:0] start_bit;
    wire [15:0] diff={1'b0,tile,10'b0}-{1'b0,index};
    reg address_valid;
    reg [4:0] address_tile,read_tile,sum_tile;
    reg address_first,address_last,read_first,read_last,sum_first,sum_last;
    reg read_valid,sum_valid;
    reg [LB-1:0] read_bucket,sum_bucket;
    reg [FB-1:0] read_fine;
    reg [LANES-1:0] seen;
    reg retire;
    reg [4:0] retire_tile;
    reg [LB-1:0] retire_digit;
    reg [LANES-1:0] retire_mask;
    wire [DIGIT-1:0] bank_piece[LANES];
    for(genvar b=0;b<LANES;b++) begin : g_bank
        (* ram_style="distributed" *) reg [DIGIT-1:0] dense[0:18];
        // The next word accompanies this bank. The final bank receives digit 0 of the following tile.
        (* ram_style="distributed" *) reg [DIGIT-1:0] following[0:18];
        always @(posedge clk) if(pending[2] || append) begin
            dense[append ? 5'd18 : rows[2]]<=incoming[b*DIGIT+:DIGIT];
            if(b<LANES-1) following[append ? 5'd18 : rows[2]]<=incoming[((b+1)%LANES)*DIGIT+:DIGIT];
            else if(append || rows[2]!=0)
                following[append ? 5'd17 : rows[2]-1'b1]<=incoming[DIGIT-1:0];
        end
        wire [4:0] row=start_bit[14:10]+(b<start_bit[9:FB]);
        reg [2*DIGIT-1:0] pair;
        reg [DIGIT-1:0] aligned;
        always @(posedge clk) begin
            pair<={following[row],dense[row]};
            aligned<=pair>>read_fine;
        end
        (* ram_style="distributed" *) reg [DIGIT-1:0] sums[0:2*LANES-1];
        wire [LB:0] write_addr={sum_tile[0],sum_bucket};
        wire [DIGIT-1:0] old=sums[write_addr];
        always @(posedge clk) if(sum_valid)
            sums[write_addr]<=aligned^((!sum_first && seen[sum_bucket]) ? old : {DIGIT{1'b0}});
        wire [LB-1:0] retire_bucket=b-retire_digit;
        assign bank_piece[b]=retire_mask[retire_bucket] ? sums[{retire_tile[0],retire_bucket}] : {DIGIT{1'b0}};
    end
    wire [DIGIT-1:0] combined;
    for(genvar k=0;k<DIGIT;k++) begin : g_reduce
        wire [LANES-1:0] column;
        for(genvar b=0;b<LANES;b++) assign column[b]=bank_piece[b][k];
        assign combined[k]=^column;
    end
    wire [127:0] packed_result;
    if(PER_WORD==1) assign packed_result=combined;
    else begin : g_pack
        reg [127:0] history;
        always @(posedge clk) if(retire) history<={combined,history[127:DIGIT]};
        assign packed_result={combined,history[127:DIGIT]};
    end
    wire [2:0] retire_word=retire_digit/PER_WORD;
    reg [7:0] fold_word;
    reg streaming;
    (* ram_style="distributed" *) reg [127:0] ready_words[0:138];
    wire direct_output=DIRECT_RETIRE && count!=0;
    wire [127:0] reduced=count==0 ? 128'd0 : direct_output ? packed_result : ready_words[fold_word];
    assign result_preview_valid=direct_output ? retire && retire_digit%PER_WORD==PER_WORD-1 : streaming;
    assign result_preview_addr=direct_output ? {retire_tile,retire_word} : fold_word;
    reg [3:0] output_valid;
    reg [7:0] out_addr[4];
    reg [127:0] out_data[4];
    (* ram_style="distributed" *) reg [127:0] result_mem[0:138];
    reg [127:0] user_data;
    reg user_valid;
    assign product_rvalid=user_valid || (stream_result && output_valid[3]);
    assign product_rdata=stream_result && output_valid[3] ? out_data[3] : user_data;
    always @(posedge clk) begin
        if(product_re) user_data<=result_mem[product_raddr];
        if(product_we || output_valid[3])
            result_mem[product_we ? product_waddr : out_addr[3]]<=product_we ? product_wdata : out_data[3];
        user_valid<=rst_n && product_re;
        result_we<=rst_n && output_valid[3];
        result_waddr<=out_addr[3];
        result_wdata<=out_data[3];
        output_valid<=rst_n ? {output_valid[2:0],result_preview_valid} : 0;
        out_addr[0]<=result_preview_addr;
        out_data[0]<=result_preview_addr==138 ? {123'b0,reduced[4:0]} : reduced;
        for(int i=1;i<4;i++) begin out_addr[i]<=out_addr[i-1]; out_data[i]<=out_data[i-1]; end
        if(idx_re) begin return_group<=fetch_group; fetch_group<=fetch_group+1'b1; end
        if(&idx_rvalid) groups[return_group]<=idx_rdata;
        pending<=rst_n ? {pending[1:0],request} : 0;
        rows[0]<=request_tile; rows[1]<=rows[0]; rows[2]<=rows[1];
        if(request) request_tile<=request_tile+1'b1;
        if(pending[2] && rows[2]==0) head<=raw;
        append<=rst_n && pending[2] && rows[2]==17;
        start_bit<=diff[15] ? diff+16'd17669 : diff;
        address_valid<=rst_n && state==SCAN;
        address_first<=term==0; address_last<=term+1'b1==count; address_tile<=tile;
        read_valid<=rst_n && address_valid;
        read_first<=address_first; read_last<=address_last; read_tile<=address_tile;
        read_fine<=start_bit[FB-1:0]; read_bucket<=start_bit[9:FB];
        sum_valid<=rst_n && read_valid;
        sum_first<=read_first; sum_last<=read_last; sum_tile<=read_tile; sum_bucket<=read_bucket;
        if(sum_valid) seen<=(sum_first ? {LANES{1'b0}} : seen) | ({{(LANES-1){1'b0}},1'b1}<<sum_bucket);
        if(retire) begin
            if(retire_digit%PER_WORD==PER_WORD-1) ready_words[{retire_tile,retire_word}]<=packed_result;
            retire_digit<=retire_digit+1'b1;
            if(retire_digit==LANES-1 || (retire_tile==17 && retire_digit==3*PER_WORD-1)) retire<=0;
        end
        if(sum_valid && sum_last) begin
            retire<=1; retire_tile<=sum_tile; retire_digit<=0;
            retire_mask<=(sum_first ? {LANES{1'b0}} : seen) | ({{(LANES-1){1'b0}},1'b1}<<sum_bucket);
        end
        if(streaming) begin
            fold_word<=fold_word+1'b1;
            if(fold_word==138) streaming<=0;
        end
        if(!rst_n) begin state<=IDLE; retire<=0; streaming<=0; end
        else case(state)
            IDLE: if(start) begin
                count<=weight; tile<=0; term<=0; request_tile<=0; fold_word<=0; fetch_group<=0;
                if(weight==0) begin streaming<=1; state<=DRAIN; end
                else state<=LOAD;
            end
            LOAD: if(append) state<=SCAN;
            SCAN: begin
                if(term+1'b1==count) begin
                    term<=0;
                    if(tile==17) state<=DRAIN;
                    else tile<=tile+1'b1;
                    if(tile==16) streaming<=1;
                    // For short weights, let the previous tile finish retiring before reusing its page.
                    if(count<=LANES && tile!=17) state<=WAIT_RETIRE;
                end else term<=term+1'b1;
            end
            WAIT_RETIRE: if(!address_valid && !read_valid && !sum_valid && !retire) state<=SCAN;
            DRAIN: if(result_we && result_waddr==138) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
endmodule
