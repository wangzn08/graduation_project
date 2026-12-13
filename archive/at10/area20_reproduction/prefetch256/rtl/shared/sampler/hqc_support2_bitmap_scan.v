// 作用：倒序检查 Support2 候选，重复时改选当前索引。
// 迭代：四块非对称 BRAM 每拍清 64 位，每两拍查询并设置一位。
module hqc_support2_bitmap_scan #(parameter WEIGHT=76,FAST_READ=0,STREAM_RETIRE=0,
    SINGLE_PREFETCH=0,PREMAPPED=0)(
    input wire clk,rst_n,start,input wire [31:0] rand_word,input wire rand_valid,
    output wire rand_ready,busy,done,idx_valid,output wire [6:0] idx_addr,output wire [14:0] idx_data
);
    localparam IDLE=0,GATHER=1,QUERY=2,RETIRE=3,FINISH=4;
    reg [2:0] state;
    reg [6:0] issued,stored,cursor;
    reg [8:0] wipe;
    (* ram_style="block" *) reg [14:0] raw[0:WEIGHT-1];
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
    // 四库按位置低两位分配。A 口逐位查询和写入，B 口一次清连续 16 位。
    reg [14:0] current, request;
    wire [3:0] hit;
    wire duplicate=hit[current[1:0]];
    wire [14:0] selected=duplicate ? {8'b0,cursor} : current;
    wire [14:0] location=state==QUERY ? request : selected;
    wire clearing=state==GATHER && wipe<=276;
    genvar bank;
    generate for(bank=0; bank<4; bank=bank+1) begin : g_bitmap
        wire [15:0] data;
        wire set_bit=state==RETIRE && selected[1:0]==bank;
        RAMB18E1 #(
            .RAM_MODE("TDP"), .READ_WIDTH_A(1), .WRITE_WIDTH_A(1),
            .READ_WIDTH_B(0), .WRITE_WIDTH_B(18), .DOA_REG(0), .DOB_REG(0)
        ) bits (
            .CLKARDCLK(clk), .CLKBWRCLK(clk),
            .ENARDEN(state==QUERY || set_bit), .ENBWREN(clearing),
            .ADDRARDADDR({1'b0,location[14:2]}), .ADDRBWRADDR({1'b0,wipe,4'b0}),
            .WEA({2{set_bit}}), .WEBWE({2'b00,{2{clearing}}}),
            .DIADI(16'd1), .DIBDI(16'b0), .DIPADIP(2'b0), .DIPBDIP(2'b0),
            .REGCEAREGCE(1'b0), .REGCEB(1'b0), .RSTRAMARSTRAM(1'b0), .RSTRAMB(1'b0),
            .RSTREGARSTREG(1'b0), .RSTREGB(1'b0), .DOADO(data), .DOBDO(), .DOPADOP(), .DOPBDOP()
        );
        assign hit[bank]=data[0];
    end endgenerate
    // 在 RAM 之前选择预取地址，推断单个同步读口。
    wire [6:0] prefetch_address=state==RETIRE && cursor!=0 ? cursor-1'b1 : WEIGHT-1;
    always @(posedge clk) begin
        if(mapped_valid) raw[stored]<=mapped;
        if(state==QUERY) current<=request;
        if((state==GATHER && stored==WEIGHT) || (state==RETIRE && cursor!=0))
            request<=raw[prefetch_address];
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
                issued<=0;stored<=0;wipe<=0;cursor<=WEIGHT-1;state<=GATHER;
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
