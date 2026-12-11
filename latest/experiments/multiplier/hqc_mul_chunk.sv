// 作用：按稠密块遍历稀疏项，利用多读口块缓存按地址对齐，按分块通路累加。
// 迭代：单时钟实验，将粗移位改为缓存读地址，预取与当前块计算重叠。
module hqc_mul_chunk #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1, WINDOW_MODE=1, CHUNK_BITS=64)(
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
    localparam LANES=1024/CHUNK_BITS, LANE_BITS=$clog2(LANES), FINE_BITS=$clog2(CHUNK_BITS);
    localparam IDLE=0, PREP=1, SCAN=2, WAIT_TILE=3, DRAIN=4, FOLD=5, FLUSH=6, FINISH=7;
    reg [2:0] state;
    reg [6:0] count, term;
    reg [4:0] tile;
    reg [4:0] clear_row;
    reg [3:0] fetch_group, return_group;
    reg [119:0] groups[0:9];
    wire [14:0] index=groups[term[6:3]][(7-term[2:0])*15+:15];
    assign idx_group=fetch_group;
    assign idx_re=state==PREP && {fetch_group,3'b0}<count;
    assign busy=state!=IDLE && state!=FINISH;
    assign done=state==FINISH;
    // Fetch one dense tile ahead. The shared RAM returns an accepted request after three edges.
    reg [4:0] fetch_tile;
    reg filling, fill_page;
    reg [LANE_BITS-1:0] fill_word;
    reg [1023:0] upload;
    reg [1:0] page_ready;
    reg [CHUNK_BITS-1:0] preceding[0:1];
    reg [CHUNK_BITS-1:0] last_chunk;
    reg [2:0] pending;
    wire prefetch=(state==PREP || state==SCAN || state==WAIT_TILE) && fetch_tile<18 &&
        !filling && pending==0 && !page_ready[fetch_tile[0]];
    assign src_re=prefetch ? (fetch_tile==17 ? 8'h07 : 8'hff) : 0;
    assign src_row={8{1'b0,fetch_tile}};
    // synthesis translate_off
    always @(posedge clk) if(rst_n && pending[2]) begin
        if(fetch_tile==17 ? src_rvalid[2:0]!==3'b111 : src_rvalid!==8'hff)
            $fatal(1,"missing dense tile %0d", fetch_tile);
    end
    // synthesis translate_on
    wire [1023:0] ordered;
    for(genvar b=0;b<8;b++) begin
        wire [127:0] raw=src_rdata[(7-b)*128+:128];
        assign ordered[b*128+:128]=fetch_tile!=17 || b<2 ? raw : b==2 ? {123'b0,raw[4:0]} : 0;
    end
    reg valid_read,valid_add;
    reg [FINE_BITS-1:0] fine;
    reg [7:0] fold_word;
    wire [8:0] high_word={1'b0,fold_word}+9'd138;
    wire [8:0] next_word=high_word+1'b1;
    wire [CHUNK_BITS-1:0] selected[LANES], partial[LANES];
    wire [127:0] pieces[8];
    for(genvar b=0;b<LANES;b++) assign pieces[b/(128/CHUNK_BITS)][(b%(128/CHUNK_BITS))*CHUNK_BITS+:CHUNK_BITS]=partial[b];
    wire [127:0] reduced=pieces[fold_word[2:0]]^(pieces[high_word[2:0]]>>5)
                                      ^(pieces[next_word[2:0]]<<123);
    for(genvar b=0;b<LANES;b++) begin : g_chunk
        wire [LANE_BITS-1:0] pos=b-index[9:FINE_BITS];
        reg [CHUNK_BITS-1:0] cur;
        // Upload 64 bits per clock in either width. Replicas provide independent read addresses.
        if(CHUNK_BITS==32) begin : g_pair
            (* ram_style="distributed" *) reg [31:0] low_cache[0:31], high_cache[0:31];
            always @(posedge clk) begin
                if(filling) begin
                    low_cache[{fill_page,fill_word[3:0]}]<=upload[31:0];
                    high_cache[{fill_page,fill_word[3:0]}]<=upload[543:512];
                end
                cur<=pos[4] ? high_cache[{tile[0],pos[3:0]}] : low_cache[{tile[0],pos[3:0]}];
            end
        end else begin : g_full
            (* ram_style="distributed" *) reg [63:0] cache[0:31];
            always @(posedge clk) begin
                if(filling) cache[{fill_page,fill_word[3:0]}]<=upload[63:0];
                cur<=cache[{tile[0],pos}];
            end
        end
        reg at_start;
        reg [CHUNK_BITS-1:0] before_tile;
        reg [5:0] addr_read,addr_add;
        reg [CHUNK_BITS-1:0] contribution;
        assign selected[b]=cur;
        wire [CHUNK_BITS-1:0] previous=at_start ? before_tile : selected[(b+LANES-1)%LANES];
        wire [2*CHUNK_BITS-1:0] pair={cur,previous};
        always @(posedge clk) begin
            at_start<=pos==0;
            before_tile<=preceding[tile[0]];
            addr_read<={1'b0,index[14:10]}+tile+(b<index[9:FINE_BITS]);
            addr_add<=addr_read;
            contribution<=(pair << fine)>>CHUNK_BITS;
        end
        wire [5:0] fold_row=b/(128/CHUNK_BITS)==high_word[2:0] ? high_word[8:3] :
                             b/(128/CHUNK_BITS)==next_word[2:0] ? next_word[8:3] : {1'b0,fold_word[7:3]};
        wire [5:0] read_row=state==FOLD ? fold_row : addr_add;
        wire [CHUNK_BITS-1:0] sums[2];
        assign partial[b]=sums[read_row[0]];
        for(genvar half=0;half<2;half++) begin : g_row
            (* ram_style="distributed" *) reg [CHUNK_BITS-1:0] accum[0:17];
            assign sums[half]=accum[read_row[5:1]];
            always @(posedge clk)
                if(state==PREP || (valid_add && addr_add[0]==half))
                    accum[state==PREP ? clear_row : addr_add[5:1]]<=
                        state==PREP ? {CHUNK_BITS{1'b0}} : sums[half]^contribution;
        end
    end
    assign result_preview_valid=state==FOLD;
    assign result_preview_addr=fold_word;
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
        out_addr[0]<=fold_word;
        out_data[0]<=fold_word==138 ? {123'b0,reduced[4:0]} : reduced;
        for(int i=1;i<4;i++) begin out_addr[i]<=out_addr[i-1]; out_data[i]<=out_data[i-1]; end
        if(idx_re) begin return_group<=fetch_group; fetch_group<=fetch_group+1'b1; end
        if(&idx_rvalid) groups[return_group]<=idx_rdata;
        pending<=rst_n ? {pending[1:0],prefetch} : 0;
        if(pending[2]) begin
            upload<=ordered;
            fill_page<=fetch_tile[0];
            preceding[fetch_tile[0]]<=fetch_tile==0 ? {CHUNK_BITS{1'b0}} : last_chunk;
            last_chunk<=ordered[1023-:CHUNK_BITS];
            filling<=1;
            fill_word<=0;
            fetch_tile<=fetch_tile+1'b1;
        end else if(filling) begin
            upload<=upload>>CHUNK_BITS;
            fill_word<=fill_word+1'b1;
            if(fill_word==15) begin page_ready[fill_page]<=1; filling<=0; end
        end
        fine<=index[FINE_BITS-1:0];
        valid_read<=rst_n && state==SCAN;
        valid_add<=rst_n && valid_read;
        if(!rst_n) begin state<=IDLE; filling<=0; page_ready<=0; end
        else case(state)
            IDLE: if(start) begin
                count<=weight; term<=0; tile<=0; clear_row<=0; fetch_group<=0;
                fetch_tile<=0; page_ready<=0; filling<=0; fold_word<=0; state<=PREP;
            end
            PREP: if(clear_row==17) state<=count==0 ? FOLD : WAIT_TILE;
                  else clear_row<=clear_row+1'b1;
            WAIT_TILE: if(page_ready[tile[0]]) state<=SCAN;
            SCAN: if(term+1'b1==count) begin
                term<=0; page_ready[tile[0]]<=0;
                if(tile==17) state<=DRAIN;
                else begin tile<=tile+1'b1; if(!page_ready[!tile[0]]) state<=WAIT_TILE; end
            end else term<=term+1'b1;
            DRAIN: if(!valid_read && !valid_add) state<=FOLD;
            FOLD: if(fold_word==138) state<=FLUSH; else fold_word<=fold_word+1'b1;
            FLUSH: if(result_we && result_waddr==138) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
endmodule
