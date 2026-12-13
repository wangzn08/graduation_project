// 作用：单时钟双 512 位通路并行计算稀疏环乘积，偶数和奇数半行分别累加。
// 迭代：每个指数用 18 拍完成扫描，末拍的高半通路同时计算移位进位。
module hqc_sparse_mul_b128_l8 #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1, WINDOW_MODE=1)(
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
    localparam IDLE=0, WAIT_INDEX=1, SCAN=2, DRAIN=3, FOLD=4, FLUSH=5, FINISH=6;
    reg [2:0] state;
    reg [6:0] count,term;
    reg [4:0] tile;
    reg [3:0] fetch_group,return_group;
    reg [119:0] groups[0:9];
    wire [14:0] index=groups[term[6:3]][(7-term[2:0])*15+:15];
    assign idx_group=fetch_group;
    assign idx_re=(state==WAIT_INDEX || state==SCAN) && {fetch_group,3'b0}<count;
    assign busy=state!=IDLE && state!=FINISH;
    assign done=state==FINISH;
    wire issue=state==SCAN;
    assign src_re=!issue ? 8'h00 : tile==17 ? 8'h07 : 8'hff;
    assign src_row={8{1'b0,tile}};
    // Metadata follows the registered three-clock response of the shared operand RAM.
    reg [2:0] valid;
    reg [4:0] tiles[3];
    reg [5:0] dest[3];
    reg [9:0] shift[3];
    wire [1023:0] current;
    // synthesis translate_off
    // The release memory bridge returns a requested bank word after three core edges.
    always @(posedge clk) if(rst_n && valid[2] && tiles[2]<18) begin
        if(tiles[2]==17 ? src_rvalid[2:0]!==3'b111 : src_rvalid!==8'hff)
            $fatal(1,"missing fixed-latency operand response, tile=%0d",tiles[2]);
    end
    // synthesis translate_on
    for(genvar b=0;b<8;b++) begin : g_word
        wire [127:0] raw=src_rdata[(7-b)*128+:128];
        assign current[b*128+:128]=
            tiles[2]==17 && b>=2 ? (b==2 ? {123'b0,raw[4:0]} : 128'b0) : raw;
    end
    reg [511:0] previous_high;
    wire [1023:0] lower_pair={current[511:0],tiles[2]==0 ? 512'd0 : previous_high};
    wire [1023:0] upper_pair=current;
    wire [1023:0] lower_coarse=lower_pair << {shift[2][8:5],5'b0};
    wire [1023:0] upper_coarse=upper_pair << {shift[2][8:5],5'b0};
    reg [542:0] lower_q,upper_q;
    reg [4:0] fine;
    reg coarse_valid,update_valid,swap_q;
    reg [5:0] even_addr_q,odd_addr_q,even_addr,odd_addr;
    reg [511:0] even_data,odd_data;
    reg [35:0] even_initialized,odd_initialized;
    reg [7:0] fold_word;
    wire [8:0] high_word={1'b0,fold_word}+9'd138;
    wire [8:0] next_word=high_word+1'b1;
    wire [127:0] partial[8];
    for(genvar b=0;b<8;b++) begin : g_acc
        (* ram_style="distributed" *) reg [127:0] mem[0:35];
        wire [5:0] addr=b<4 ? even_addr : odd_addr;
        wire [35:0] initialized=b<4 ? even_initialized : odd_initialized;
        wire [511:0] addend=b<4 ? even_data : odd_data;
        wire [5:0] fold_row=b==high_word[2:0] ? high_word[8:3] :
            b==next_word[2:0] ? next_word[8:3] : {1'b0,fold_word[7:3]};
        wire [5:0] read_row=state==FOLD ? fold_row : addr;
        wire [127:0] old=initialized[read_row] ? mem[read_row] : 0;
        always @(posedge clk) if(update_valid && rst_n)
            mem[addr]<=old ^ addend[(b%4)*128+:128];
        assign partial[b]=old;
    end
    wire [127:0] reduced=partial[fold_word[2:0]]^(partial[high_word[2:0]]>>5)
                                             ^(partial[next_word[2:0]]<<123);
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
        valid<=rst_n ? {valid[1:0],issue} : 0;
        tiles[0]<=tile;
        dest[0]<={1'b0,index[14:10]}+tile;
        shift[0]<=index[9:0];
        for(int i=1;i<3;i++) begin tiles[i]<=tiles[i-1]; dest[i]<=dest[i-1]; shift[i]<=shift[i-1]; end
        previous_high<=current[1023:512];
        lower_q<=lower_coarse[1023:481];
        upper_q<=upper_coarse[1023:481];
        fine<=shift[2][4:0];
        swap_q<=shift[2][9];
        even_addr_q<=dest[2]+shift[2][9];
        odd_addr_q<=dest[2];
        coarse_valid<=rst_n && valid[2];
        even_addr<=even_addr_q;
        odd_addr<=odd_addr_q;
        even_data<=((swap_q ? upper_q : lower_q) << fine) >> 31;
        odd_data<=((swap_q ? lower_q : upper_q) << fine) >> 31;
        update_valid<=rst_n && coarse_valid;
        if(update_valid) begin
            even_initialized[even_addr]<=1;
            odd_initialized[odd_addr]<=1;
        end
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin
                count<=weight; term<=0; tile<=0; fold_word<=0; fetch_group<=0;
                even_initialized<=0; odd_initialized<=0; state<=weight==0 ? FOLD : WAIT_INDEX;
            end
            WAIT_INDEX: begin
                if(&idx_rvalid) state<=count==0 ? FOLD : SCAN;
            end
            SCAN: if(tile==17) begin
                tile<=0;
                if(term+1'b1==count) state<=DRAIN;
                else term<=term+1'b1;
            end else tile<=tile+1'b1;
            DRAIN: if(valid==0 && !coarse_valid && !update_valid) state<=FOLD;
            FOLD: if(fold_word==138) state<=FLUSH; else fold_word<=fold_word+1'b1;
            FLUSH: if(result_we && result_waddr==138) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
endmodule
