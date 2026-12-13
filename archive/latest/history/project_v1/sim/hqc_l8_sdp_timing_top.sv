// Timing harness for the full multiplier/operand recurrence, not the KEM top.
module hqc_l8_sdp_timing_top #(parameter bit FAST_STAGE = 0) (
    input logic clk, clk_fast, rst_n, rst_fast,
    input logic start,
    input logic [6:0] weight,
    output wire idx_re,
    output wire [3:0] idx_group,
    input wire [14:0] idx_rdata [0:7],
    input logic [7:0] idx_rvalid,
    input logic we,
    input logic [7:0] write_addr,
    input logic [127:0] write_data,
    output wire result_we,
    output wire [7:0] result_waddr,
    output wire [127:0] result_wdata,
    output wire busy, done
);
    wire [7:0] src_re, src_rvalid;
    wire [5:0] src_row [0:7];
    wire [127:0] src_rdata [0:7];

    hqc_l8_sdp_operand #(.FAST_STAGE(FAST_STAGE)) u_operand (
        .clk, .clk_fast, .rst(!rst_n), .rst_fast,
        .mul_re(src_re), .mul_row(src_row), .mul_valid(src_rvalid),
        .mul_data(src_rdata), .we, .write_addr, .write_data
    );
    hqc_sparse_mul_b128_l8 #(.WINDOW_MODE(1), .READ_AHEAD(FAST_STAGE ? 2 : 1)) u_mul (
        .clk, .rst_n, .start, .weight, .idx_re, .idx_group, .idx_rdata, .idx_rvalid,
        .src_re, .src_row, .src_rdata, .src_rvalid,
        .result_we, .result_waddr, .result_wdata, .busy, .done,
        .product_re(1'b0), .product_raddr(8'd0),
        .product_we(1'b0), .product_waddr(8'd0), .product_wdata(128'd0),
        .product_rdata(), .product_rvalid()
    );
endmodule
