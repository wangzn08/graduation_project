module hqc_wide_linear_timing_top #(
    parameter bit FAST_CAPTURE = 0,
    parameter bit PACKED_ROWS = 0,
    parameter int LANES = 8
) (
    input wire clk, clk_fast, rst_n, start,
    input wire [6:0] weight,
    input wire idx_we,
    input wire [6:0] idx_addr,
    input wire [14:0] idx_data,
    input wire load_we,
    input wire [7:0] load_addr,
    input wire [6:0] load_slot_base, source_slot_base,
    input wire [127:0] load_data,
    output wire result_we, busy, done,
    output wire [7:0] result_addr,
    output wire [127:0] result_data
);
    wire [4:0] src_row;
    wire [5:0] acc_row [0:LANES-1], write_row [0:LANES-1];
    wire [127:0] src_data [0:LANES-1], acc_data [0:LANES-1], write_data [0:LANES-1];
    wire acc_we;
    hqc_mul_wide_linear #(.FAST_CAPTURE(FAST_CAPTURE),.LANES(LANES)) u_mul (.*);
    hqc_mul_wide_linear_banks #(.FAST_CAPTURE(FAST_CAPTURE),.PACKED_ROWS(PACKED_ROWS),.LANES(LANES)) u_banks (.*);
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n && PACKED_ROWS && busy && load_we)
        assert (load_slot_base != source_slot_base)
            else $fatal(1,"cannot write the active wide source slot");
`endif
endmodule
