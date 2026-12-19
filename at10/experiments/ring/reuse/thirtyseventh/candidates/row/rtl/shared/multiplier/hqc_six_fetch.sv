// 第三十七轮 wide。八个 128 位库保存同一份稠密输入，用 64 深的分布式 RAM。
// 装载和计算错开，写地址与 A 共用，B 在计算时可独立读取另一页。
module hqc_six_fetch(
    input wire clk,rst,start,wr_valid,input wire [127:0] wr_data,
    input wire [19:0] cache_addr_a,cache_addr_b,
    output wire [1023:0] cache_data_a,cache_data_b
);
    reg [2:0] wr_part;
    (* max_fanout=16 *) reg [5:0] wr_page;
    reg [7:0] pending;
    (* max_fanout=32 *) reg [127:0] delayed;
    always @(posedge clk)begin
        if(rst || start)begin
            wr_part<=0;
            wr_page<=0;
        end else if(wr_valid)begin
            wr_part<=wr_part+1'b1;
            wr_page<=wr_page+(&wr_part);
            delayed<=wr_data;
        end
        pending<=wr_valid && !rst ? (8'b1<<wr_part) : 0;
    end

    wire [5:0] current_a,next_a,current_b,next_b;
    wire [7:0] pick_a,pick_b;
    assign {current_a,next_a,pick_a}=cache_addr_a;
    assign {current_b,next_b,pick_b}=cache_addr_b;
    for(genvar bank=0;bank<8;bank=bank+1)begin: column
        (* max_fanout=32 *) reg [5:0] page_a,page_b;
        always @(posedge clk)begin
            page_a<=wr_valid ? wr_page : pick_a[bank] ? next_a : current_a;
            page_b<=pick_b[bank] ? next_b : current_b;
        end
        (* ram_style="distributed" *) reg [127:0] mem[0:63];
        always @(posedge clk)if(pending[bank])mem[page_a]<=delayed;
        assign cache_data_a[128*bank+:128]=mem[page_a];
        assign cache_data_b[128*bank+:128]=mem[page_b];
    end
    // synthesis translate_off
    always @(posedge clk)if(!rst && wr_valid && wr_page>57)$fatal(1,"page overflow");
    // synthesis translate_on
endmodule
