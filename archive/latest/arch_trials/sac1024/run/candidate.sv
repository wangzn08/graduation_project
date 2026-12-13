// 作用：单时钟单路 1024 位稀疏环乘；按指数扫描外部输入，并原位异或累加。
// 迭代：SAC 架构对照，复用相邻输入行，保留 KEM 连续预告和常驻结果接口。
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
    localparam IDLE=0, LOAD=1, SCAN=2, DRAIN=3, PUBLISH=4, FLUSH=5, FINISH=6;
    reg [2:0] state;
    reg [6:0] count, term;
    reg [4:0] tile, beat;
    reg [14:0] pos;
    reg [3:0] fetch_group, return_group;
    (* ram_style="distributed" *) reg [119:0] groups[0:9];
    assign busy=state!=IDLE && state!=FINISH;
    assign done=state==FINISH;
    assign idx_re=(state==LOAD || state==SCAN) && {fetch_group,3'b0}<count;
    assign idx_group=fetch_group;
    // 下一指数从第一个不小于它的块边界开始，输入扫描从环首的第一个字起步。
    wire [6:0] next_term=state==LOAD ? 7'd0 : term+1'b1;
    wire [14:0] exponent=groups[next_term[6:3]][(7-next_term[2:0])*15+:15];
    wire [4:0] ceil_tile=exponent[14:10]+(|exponent[9:0]);
    wire [4:0] first_tile=ceil_tile==18 ? 0 : ceil_tile;
    wire [14:0] first_pos=ceil_tile==18 ? 15'd17669-exponent : {first_tile,10'b0}-exponent;
    reg load_head;
    reg [2:0] head_pending, valid;
    wire request_head=state==LOAD && !load_head;
    wire [4:0] upper_row=pos[14:10]+1'b1;
    assign src_re=request_head ? 8'hff : state!=SCAN || upper_row>=18 ? 8'h00 :
                  upper_row==17 ? 8'h07 : 8'hff;
    assign src_row={8{1'b0,(request_head ? 5'd0 : upper_row)}};
    wire [1023:0] raw;
    for(genvar b=0;b<8;b++) assign raw[b*128+:128]=src_rdata[(7-b)*128+:128];
    reg [1023:0] head, previous_upper, previous_lower;
    reg [4:0] previous_row;
    reg [14:0] positions[3];
    reg [4:0] tiles[3];
    reg [2:0] new_term, first_pass;
    wire [4:0] row=positions[2][14:10];
    wire [1023:0] upper=row==17 ? {764'd0,head[1022:763]} :
                        row==16 ? {head[762:0],raw[260:0]} : raw;
    wire [1023:0] lower=new_term[2] ? head : row==previous_row ? previous_lower : previous_upper;
    reg [1054:0] coarse;
    reg [4:0] fine;
    reg [1023:0] aligned;
    reg coarse_valid, update_valid, coarse_first, update_first;
    reg [4:0] coarse_tile, update_tile;
    reg [7:0] fold_word;
    // 八个 128 位字共用一个行地址，合成一条 1024 位原位累加通路。
    wire [1023:0] result_row;
    for(genvar b=0;b<8;b++) begin : g_sum
        (* ram_style="distributed" *) reg [127:0] mem[0:17];
        wire [4:0] addr=state==PUBLISH ? fold_word[7:3] : update_tile;
        wire [127:0] previous=mem[addr];
        always @(posedge clk) if(update_valid)
            mem[update_tile]<=aligned[b*128+:128] ^ (update_first ? 128'd0 : previous);
        assign result_row[b*128+:128]=previous;
    end
    wire [127:0] reduced=count==0 ? 128'd0 : result_row[fold_word[2:0]*128+:128];
    assign result_preview_valid=state==PUBLISH;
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
        head_pending<=rst_n ? {head_pending[1:0],request_head} : 0;
        if(request_head) load_head<=1;
        if(head_pending[2]) head<=raw;
        valid<=rst_n ? {valid[1:0],state==SCAN} : 0;
        positions[0]<=pos; tiles[0]<=tile;
        new_term<={new_term[1:0],beat==0};
        first_pass<={first_pass[1:0],term==0};
        for(int i=1;i<3;i++) begin positions[i]<=positions[i-1]; tiles[i]<=tiles[i-1]; end
        if(valid[2]) begin
            previous_upper<=upper; previous_lower<=lower; previous_row<=row;
        end
        coarse<={upper,lower} >> {positions[2][9:5],5'd0};
        fine<=positions[2][4:0];
        aligned<=coarse>>fine;
        coarse_valid<=rst_n && valid[2]; update_valid<=rst_n && coarse_valid;
        coarse_first<=first_pass[2]; update_first<=coarse_first;
        coarse_tile<=tiles[2]; update_tile<=coarse_tile;
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin
                count<=weight; term<=0; beat<=0; fold_word<=0; fetch_group<=0; load_head<=0;
                state<=weight==0 ? PUBLISH : LOAD;
            end
            LOAD: if(head_pending[2]) begin pos<=first_pos; tile<=first_tile; state<=SCAN; end
            SCAN: if(beat==17) begin
                beat<=0;
                if(term+1'b1==count) state<=DRAIN;
                else begin term<=term+1'b1; pos<=first_pos; tile<=first_tile; end
            end else begin
                beat<=beat+1'b1;
                tile<=tile==17 ? 0 : tile+1'b1;
                pos<=pos+(tile==17 ? 15'd261 : 15'd1024);
            end
            DRAIN: if(valid==0 && !coarse_valid && !update_valid) state<=PUBLISH;
            PUBLISH: if(fold_word==138) state<=FLUSH; else fold_word<=fold_word+1'b1;
            FLUSH: if(result_we && result_waddr==138) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n && ((head_pending[2] && src_rvalid!==8'hff) ||
        (valid[2] && ((row<16 && src_rvalid!==8'hff) ||
                     (row==16 && src_rvalid[2:0]!==3'b111)))))
        $fatal(1,"missing dense RAM response");
    // synthesis translate_on
endmodule
