// 作用：倒序处理 Support2 候选，用位图判断已经选过的位置，低 128 位单独保存。
// 迭代：20k LUT 版改为一个 BRAM 查表端口，逐次清空高位图，固定两拍处理一个候选。
module hqc_support2_bitmap_scan #(parameter WEIGHT=76,FAST_READ=0,STREAM_RETIRE=0,
    SINGLE_PREFETCH=0,PREMAPPED=0)(
    input wire clk,rst_n,start,input wire [31:0] rand_word,input wire rand_valid,
    output wire rand_ready,busy,done,idx_valid,output wire [6:0] idx_addr,output wire [14:0] idx_data
);
    localparam IDLE=0,GATHER=1,QUERY=2,RETIRE=3,FINISH=4;
    reg [2:0] state;
    reg [6:0] issued,stored,cursor;
    reg [8:0] wipe;
    (* ram_style="distributed" *) reg [14:0] raw[0:WEIGHT-1];
    wire [14:0] mapped;
    wire mapped_valid;
    assign rand_ready=state==GATHER && issued<WEIGHT;
    generate if(PREMAPPED) begin
        assign mapped=rand_word[14:0];
        assign mapped_valid=rand_ready && rand_valid;
    end else begin
        hqc_fast_range_const mapper(.clk(clk),.rst_n(rst_n),.in_valid(rand_ready && rand_valid),
            .random_word(rand_word),.index(issued),.out_valid(mapped_valid),.candidate(mapped));
    end endgenerate
    (* ram_style="distributed" *) reg low[0:127];
    (* ram_style="block" *) reg [63:0] high[0:276];
    reg [63:0] word_q;
    reg [14:0] current;
    wire [14:0] request=raw[cursor];
    wire duplicate=current<128 ? low[current[6:0]] : word_q[current[5:0]];
    wire [14:0] selected=duplicate ? {8'b0,cursor} : current;
    wire clearing=state==GATHER && wipe<=276;
    wire high_write=state==RETIRE && selected>=128;
    always @(posedge clk) begin
        if(clearing || high_write) high[clearing ? wipe : current[14:6]] <=
                clearing ? 64'b0 : word_q | (64'b1<<current[5:0]);
        if(state==QUERY) begin word_q<=high[request[14:6]]; current<=request; end
        // 清高位图时同时清低位 128 个地址，复用同一个 LUTRAM 写口。
        if((clearing && wipe<130) || (state==RETIRE && selected<128))
            low[clearing ? wipe[6:0] : selected[6:0]]<=!clearing;
        if(mapped_valid) raw[stored]<=mapped;
    end
    assign busy=state!=IDLE;
    assign done=state==FINISH;
    assign idx_valid=state==RETIRE;
    assign idx_addr=cursor;
    assign idx_data=selected;
    always @(posedge clk) begin
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin
                issued<=0;stored<=0;wipe<=2;cursor<=WEIGHT-1;state<=GATHER;
            end
            GATHER: begin
                if(rand_ready && rand_valid) issued<=issued+1'b1;
                if(mapped_valid) stored<=stored+1'b1;
                if(clearing) wipe<=wipe+1'b1;
                if(wipe>276 && stored==WEIGHT) state<=QUERY;
            end
            QUERY: state<=RETIRE;
            RETIRE: begin
                if(cursor==0) state<=FINISH;
                else begin cursor<=cursor-1'b1; state<=QUERY; end
            end
            default: state<=IDLE;
        endcase
    end
endmodule
