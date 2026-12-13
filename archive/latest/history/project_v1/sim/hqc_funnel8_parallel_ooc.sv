module hqc_funnel8_parallel_ooc(
    input wire clk,rst_n,
    input wire [7:0] in_valid,
    input wire [127:0] in_low[0:7],in_high[0:7],
    input wire [6:0] in_shift[0:7],
    input wire [7:0] in_addr[0:7],
    output wire [7:0] out_valid,
    output wire [127:0] out_data[0:7],
    output wire [7:0] out_addr[0:7]
);
    wire clk_quad,clk_return,rst_quad,ready;
    wire rst=!rst_n || !ready;
    hqc_funnel_clock u_clock(.*);
    hqc_funnel8_parallel u_engine(.*);
endmodule
