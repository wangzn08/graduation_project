// 第 37 轮。单份逻辑数组的双读 LUTRAM。装载只占 A 地址，B 永远按取窗地址选择。
// 作用：读窗仍按 32 列独立跨页，写入和计算不重叠，读地址延迟与第 36 轮相同。
module hqc_six_fetch(
    input wire clk,rst,start,wr_valid,input wire [127:0] wr_data,
    input wire [45:0] cache_addr_a,cache_addr_b,
    output wire [767:0] cache_data_a,cache_data_b
);
    reg [2:0] wr_part;
    (* max_fanout=8 *) reg [6:0] wr_page;
    reg [5:0] pending;
    reg [127:0] delayed;
    always @(posedge clk)begin
        if(rst || start)begin
            wr_part<=0;
            wr_page<=0;
        end else if(wr_valid)begin
            wr_part<=wr_part==5 ? 0 : wr_part+1'b1;
            wr_page<=wr_part==5 ? wr_page+1'b1 : wr_page;
            delayed<=wr_data;
        end
        pending<=wr_valid && !rst ? (6'b1<<wr_part) : 0;
    end
    wire [6:0] current_a=wr_valid ? wr_page : cache_addr_a[45:39];
    wire [6:0] next_a=wr_valid ? wr_page : cache_addr_a[38:32];
    for(genvar col=0;col<32;col=col+1)begin: column
        (* max_fanout=24 *) reg [6:0] pa,pb;
        always @(posedge clk)begin
            pa<=cache_addr_a[col] && !wr_valid ? next_a : current_a;
            pb<=cache_addr_b[col] ? cache_addr_b[38:32] : cache_addr_b[45:39];
        end
        for(genvar lane=0;lane<3;lane=lane+1)begin: octet
            localparam integer BYTE=col*3+lane;
            localparam integer BANK=BYTE/16;
            localparam integer LO=8*(BYTE%16);
            (* ram_style="distributed" *) reg [7:0] mem [0:127];
            always @(posedge clk)if(pending[BANK])mem[pa]<=delayed[LO+:8];
            assign cache_data_a[8*BYTE+:8]=mem[pa];
            assign cache_data_b[8*BYTE+:8]=mem[pb];
        end
    end
endmodule
