// 作用：单时钟 1024 位稀疏环乘，顺序装载稠密输入、按指数扫描并原位累加。
// 迭代：融合 FIR 输入预处理和 SAC 指数外循环，以交错窄列读取跨界窗口。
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
    reg [4:0] tile;
    reg [3:0] fetch_group, return_group;
    (* ram_style="distributed" *) reg [119:0] groups[0:9];
    assign busy=state!=IDLE && state!=FINISH;
    assign done=state==FINISH;
    assign idx_re=(state==LOAD || state==SCAN) && {fetch_group,3'b0}<count;
    assign idx_group=fetch_group;
    // 输入按 32 个物理列交错，每列存放本列和下一列，共用一次行读取。
    // 首尾列拼接在装载时形成，外部始终顺序读取 18 行。
    reg [4:0] fetch_row, return_row;
    reg [2:0] pending;
    reg append;
    wire request=state==LOAD && fetch_row<18;
    assign src_re=!request ? 0 : fetch_row==17 ? 8'h07 : 8'hff;
    assign src_row={8{1'b0,fetch_row}};
    wire [1023:0] raw;
    for(genvar b=0;b<8;b++) assign raw[b*128+:128]=src_rdata[(7-b)*128+:128];
    reg [1022:0] head;
    wire [1023:0] incoming=append ? {764'd0,head[1022:763]} :
                        return_row==17 ? {head[762:0],raw[260:0]} : raw;
    wire [4:0] load_row=append ? 5'd18 : return_row;
    wire [14:0] exponent=groups[term[6:3]][(7-term[2:0])*15+:15];
    wire [15:0] difference={1'b0,tile,10'b0}-{1'b0,exponent};
    reg [14:0] position;
    reg address_valid, local_valid;
    reg address_first, local_first;
    reg [4:0] address_tile, local_tile, local_rotation;
    wire [1023:0] local_words;
    for(genvar col=0;col<32;col++) begin : g_column
        (* ram_style="distributed" *) reg [31:0] bank[0:18];
        wire [4:0] read_row=position[14:10]+(col<position[9:5]);
        always @(posedge clk) if(pending[2] || append)
            bank[load_row]<=incoming[col*32+:32];
        wire [31:0] next_digit;
        if(col==31) begin
            (* ram_style="distributed" *) reg [31:0] next_row_head[0:17];
            always @(posedge clk) if((pending[2] || append) && load_row!=0)
                next_row_head[load_row-1'b1]<=incoming[31:0];
            assign next_digit=next_row_head[read_row];
        end else begin : g_overlap
            (* ram_style="distributed" *) reg [31:0] neighbor[0:18];
            always @(posedge clk) if(pending[2] || append)
                neighbor[load_row]<=incoming[(col+1)*32+:32];
            assign next_digit=neighbor[read_row];
        end
        reg [31:0] local_word;
        always @(posedge clk) local_word<={next_digit,bank[read_row]} >> position[4:0];
        assign local_words[col*32+:32]=local_word;
    end
    // 细移位只跨相邻 32 位列，第二级仅按整列循环置换。
    reg [1023:0] aligned;
    reg update_valid, update_first;
    reg [4:0] update_tile;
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
        pending<=rst_n ? {pending[1:0],request} : 0;
        append<=rst_n && pending[2] && return_row==17;
        if(request) fetch_row<=fetch_row+1'b1;
        if(pending[2]) begin
            if(return_row==0) head<=raw[1022:0];
            return_row<=return_row+1'b1;
        end
        position<=difference[15] ? difference+16'd17669 : difference;
        address_valid<=rst_n && state==SCAN; address_tile<=tile; address_first<=term==0;
        local_rotation<=position[9:5];
        local_valid<=rst_n && address_valid; local_tile<=address_tile; local_first<=address_first;
        aligned<={local_words,local_words} >> {local_rotation,5'b0};
        update_valid<=rst_n && local_valid; update_tile<=local_tile; update_first<=local_first;
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin
                count<=weight; term<=0; tile<=0; fold_word<=0; fetch_group<=0;
                return_row<=0; fetch_row<=0; state<=weight==0 ? PUBLISH : LOAD;
            end
            LOAD: if(append) state<=SCAN;
            SCAN: if(tile==17) begin
                tile<=0;
                if(term+1'b1==count) state<=DRAIN;
                else term<=term+1'b1;
            end else tile<=tile+1'b1;
            DRAIN: if(!address_valid && !local_valid && !update_valid) state<=PUBLISH;
            PUBLISH: if(fold_word==138) state<=FLUSH; else fold_word<=fold_word+1'b1;
            FLUSH: if(result_we && result_waddr==138) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n && pending[2] &&
            (return_row==17 ? src_rvalid[2:0]!==3'b111 : src_rvalid!==8'hff))
        $fatal(1,"missing dense RAM response");
    // synthesis translate_on
endmodule
