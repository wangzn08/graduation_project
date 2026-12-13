// 作用：逐个稀疏指数扫描稠密数据，管理共享读口、乘积预告、流式输出及常驻读写。
// 迭代：FOLD512=0 为单时钟宽字，1 为二倍频线性累加，2 为二倍频环内累加。
module hqc_sparse_mul_b128_l8 #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1, WINDOW_MODE=1, FOLD512=2)(
    input wire clk,clk_fast,rst_n,start, input wire [6:0] weight,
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
    assign src_re=!issue || tile==18 ? 8'h00 : tile==17 ? 8'h07 : 8'hff;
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
        assign current[b*128+:128]=FOLD512==2 ? raw : tiles[2]==18 ? 0 :
            tiles[2]==17 && b>=2 ? (b==2 ? {123'b0,raw[4:0]} : 128'b0) : raw;
    end
    reg [1023:0] previous;
    wire [2047:0] pair_words={current,tiles[2]==0 ? 1024'b0 : previous};
    // First discard the unused coarse slices, then perform the remaining fine shift.
    reg [1054:0] coarse;
    reg [4:0] fine;
    reg [5:0] coarse_addr,update_addr;
    reg coarse_valid,update_valid;
    reg [1023:0] addend;
    wire [2047:0] coarse_shifted=pair_words << {shift[2][9:5],5'b0};
    reg [35:0] initialized;
    reg [7:0] fold_word;
    wire [8:0] high_word={1'b0,fold_word}+9'd138;
    wire [8:0] next_word=high_word+1'b1;
    wire [127:0] partial[8];
    if(!FOLD512) for(genvar b=0;b<8;b++) begin : g_acc
        (* ram_style="distributed" *) reg [127:0] mem[0:35];
        wire [5:0] fold_row=b==high_word[2:0] ? high_word[8:3] :
            b==next_word[2:0] ? next_word[8:3] : {1'b0,fold_word[7:3]};
        wire [5:0] read_row=state==FOLD ? fold_row : update_addr;
        wire [127:0] old=initialized[read_row] ? mem[read_row] : 0;
        always @(posedge clk) if(update_valid && rst_n)
            mem[update_addr]<=old ^ addend[b*128+:128];
        assign partial[b]=old;
    end
    wire [127:0] reduced;
    if(FOLD512==2) begin : g_ring
        hqc_ring512_accum core(.clk,.clk_fast,.rst_n,.clear_sum(state==WAIT_INDEX),
            .input_valid(valid[2]),.tile(tiles[2]),.wide_dest(dest[2]),.displacement(shift[2]),
            .current,.fold(state==FOLD),.fold_word,.reduced);
    end else if(FOLD512) begin : g_half
        hqc_fold512_accum core(.clk,.clk_fast,.rst_n,.clear_sum(state==IDLE || state==WAIT_INDEX),
            .input_valid(valid[2]),.tile(tiles[2]),.wide_dest(dest[2]),.displacement(shift[2]),
            .current,.fold(state==FOLD),.fold_word,.reduced);
    end else assign reduced=partial[fold_word[2:0]]^(partial[high_word[2:0]]>>5)
                                             ^(partial[next_word[2:0]]<<123);
    assign result_preview_valid=state==FOLD;
    assign result_preview_addr=fold_word;
    reg [3:0] output_valid;
    reg [7:0] out_addr[4];
    reg [127:0] out_data[4];
    (* ram_style="distributed" *) reg [127:0] result_mem[0:138];
    reg [127:0] user_data;
    reg user_valid;
    reg [4:0] startup;
    assign product_rvalid=user_valid || (stream_result && output_valid[3]);
    assign product_rdata=stream_result && output_valid[3] ? out_data[3] : user_data;
    always @(posedge clk) begin
        if(product_re) user_data<=result_mem[product_raddr];
        if(FOLD512==2) begin
            if(product_we || output_valid[3])
                result_mem[product_we ? product_waddr : out_addr[3]]<=product_we ? product_wdata : out_data[3];
        end else if(product_we) result_mem[product_waddr]<=product_wdata;
        else if(output_valid[3]) result_mem[out_addr[3]]<=out_data[3];
        user_valid<=rst_n && product_re;
        result_we<=rst_n && output_valid[3];
        result_waddr<=out_addr[3];
        result_wdata<=out_data[3];
        output_valid<=rst_n ? {output_valid[2:0],result_preview_valid} : 0;
        out_addr[0]<=fold_word;
        out_data[0]<=fold_word==138 ? {123'b0,reduced[4:0]} : reduced;
        for(int i=1;i<4;i++) begin out_addr[i]<=out_addr[i-1]; out_data[i]<=out_data[i-1]; end
        if(FOLD512==2) out_data[1]<=out_addr[0]==138 ? {123'b0,reduced[4:0]} : reduced;
        if(idx_re) begin return_group<=fetch_group; fetch_group<=fetch_group+1'b1; end
        if(&idx_rvalid) groups[return_group]<=idx_rdata;
        valid<=rst_n ? {valid[1:0],issue} : 0;
        tiles[0]<=tile;
        dest[0]<={1'b0,index[14:10]}+tile;
        shift[0]<=index[9:0];
        for(int i=1;i<3;i++) begin tiles[i]<=tiles[i-1]; dest[i]<=dest[i-1]; shift[i]<=shift[i-1]; end
        previous<=current;
        coarse<=coarse_shifted[2047:993];
        fine<=shift[2][4:0];
        coarse_addr<=dest[2];
        coarse_valid<=rst_n && valid[2];
        update_addr<=coarse_addr;
        addend<=(coarse << fine) >> 31;
        update_valid<=rst_n && coarse_valid;
        if(update_valid) initialized[update_addr]<=1;
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin
                count<=weight; term<=0; tile<=0; fold_word<=0; fetch_group<=0;
                initialized<=0; startup<=0; state<=weight==0 && FOLD512!=2 ? FOLD : WAIT_INDEX;
            end
            WAIT_INDEX: begin
                startup<=startup+1'b1;
                if(FOLD512==2 ? startup==19 : &idx_rvalid) state<=count==0 ? FOLD : SCAN;
            end
            SCAN: if(tile==(FOLD512 ? 17 : 18)) begin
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
