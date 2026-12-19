// 第 37 轮。真单副本。每列一份同步块 RAM。装入期间 A 口写，计算时两口独立读。
// 作用：保持 24 位页边界、装载时序和两路数据可见沿，读写不重叠。
module hqc_six_fetch(
    input wire clk,rst,start,wr_valid,input wire [127:0] wr_data,
    input wire [45:0] cache_addr_a,cache_addr_b,
    output wire [767:0] cache_data_a,cache_data_b
);
    reg [2:0] wr_part;
    (* max_fanout=8 *) reg [6:0] wr_page;
    always @(posedge clk)begin
        if(rst || start)begin
            wr_part<=0;
            wr_page<=0;
        end else if(wr_valid)begin
            wr_part<=wr_part==5 ? 0 : wr_part+1'b1;
            wr_page<=wr_part==5 ? wr_page+1'b1 : wr_page;
        end
    end
    for(genvar col=0;col<32;col=col+1)begin: column
        wire [6:0] ra=cache_addr_a[col] ? cache_addr_a[38:32] : cache_addr_a[45:39];
        wire [6:0] rb=cache_addr_b[col] ? cache_addr_b[38:32] : cache_addr_b[45:39];
        wire [6:0] pa=wr_valid ? wr_page : ra;
        // 7 系列块 RAM 的真双口每侧最多 36 位。此处使用三个字节和独立字节写使能。
        wire [31:0] qa,qb;
        wire [23:0] packed_input;
        wire [2:0] store;
        for(genvar k=0;k<3;k=k+1)begin: byte_in
            localparam integer BYTE=3*col+k;
            assign store[k]=wr_valid && wr_part==BYTE/16;
            assign packed_input[8*k+:8]=wr_data[8*(BYTE%16)+:8];
        end
        RAMB36E1 #(
            .RAM_MODE("TDP"),.DOA_REG(0),.DOB_REG(0),.READ_WIDTH_A(36),.READ_WIDTH_B(36),
            .WRITE_WIDTH_A(36),.WRITE_WIDTH_B(36),.WRITE_MODE_A("NO_CHANGE"),
            .WRITE_MODE_B("NO_CHANGE"),.RDADDR_COLLISION_HWCONFIG("DELAYED_WRITE")
        ) bank(
            .CLKARDCLK(clk),.CLKBWRCLK(clk),.ENARDEN(1'b1),.ENBWREN(!wr_valid),
            .ADDRARDADDR({4'b1000,pa,5'b11111}),.ADDRBWRADDR({4'b1000,rb,5'b11111}),
            .WEA({1'b0,store}),.WEBWE(8'b0),.DIADI({8'b0,packed_input}),.DIBDI(32'b0),
            .DIPADIP(4'b0),.DIPBDIP(4'b0),.DOADO(qa),.DOBDO(qb),
            .INJECTDBITERR(1'b0),.INJECTSBITERR(1'b0),.REGCEAREGCE(1'b0),.REGCEB(1'b0),
            .RSTRAMARSTRAM(1'b0),.RSTRAMB(1'b0),.RSTREGARSTREG(1'b0),.RSTREGB(1'b0),
            .CASCADEINA(1'b0),.CASCADEINB(1'b0)
        );
        assign cache_data_a[col*24+:24]=qa[23:0];
        assign cache_data_b[col*24+:24]=qb[23:0];
    end
endmodule
