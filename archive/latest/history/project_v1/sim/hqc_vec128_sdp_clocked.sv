// OOC harness: exercise the same bridge with a single external reference.
module hqc_vec128_sdp_clocked (
    input  wire clk, rst,
    output wire ready,
    input  wire [7:0] mul_re,
    input  wire [6:0] mul_row [0:7],
    output wire [7:0] mul_valid,
    output wire [127:0] mul_data [0:7],
    input  wire scalar_re, scalar_we,
    input  wire [2:0] scalar_bank,
    input  wire [6:0] scalar_row,
    input  wire [127:0] scalar_wdata,
    output wire scalar_valid,
    output wire [127:0] scalar_data,
    input  wire aux_re,
    input  wire [2:0] aux_bank,
    input  wire [6:0] aux_row,
    output wire aux_valid,
    output wire [127:0] aux_data
);
    wire clk_fast, rst_fast;
    hqc_sdp_clock u_clock (.clk, .rst_n(!rst), .clk_fast, .rst_fast, .ready);
    hqc_vec128_sdp_bridge u_bridge (.rst(!ready), .*);
endmodule
