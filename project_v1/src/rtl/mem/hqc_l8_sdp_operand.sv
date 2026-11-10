// Related-clock experiment: core edge, then issue and capture fast edges.
// rst_fast release must align phase 0 with the first fast edge after clk.
module hqc_l8_sdp_operand (
    input logic clk, clk_fast, rst, rst_fast,
    input logic [7:0] mul_re,
    input wire [5:0] mul_row [0:7],
    output logic [7:0] mul_valid,
    output logic [127:0] mul_data [0:7],
    input logic we,
    input logic [7:0] write_addr,
    input logic [127:0] write_data
);
    logic [7:0] req_q;
    logic [6:0] row_q [0:7];
    logic we_q;
    logic [7:0] write_addr_q;
    logic [127:0] write_data_q;
    wire [7:0] fast_valid;
    wire [127:0] fast_data [0:7];
    wire phase;

    always_ff @(posedge clk) begin
        req_q <= rst ? '0 : mul_re;
        we_q <= !rst && we;
        if (we) begin
            write_addr_q <= write_addr;
            write_data_q <= write_data;
        end
        mul_valid <= rst ? '0 : fast_valid;
        for (int b = 0; b < 8; b++) begin
            if (mul_re[b]) row_q[b] <= {1'b0, mul_row[b]};
            if (fast_valid[b]) mul_data[b] <= fast_data[b];
        end
    end

    hqc_vec128_sdp_phase u_store (
        .clk_fast, .rst(rst_fast), .phase,
        .mul_re(req_q), .mul_row(row_q), .mul_valid(fast_valid), .mul_data(fast_data),
        .scalar_re(1'b0), .scalar_bank(3'd0), .scalar_row(7'd0),
        .scalar_valid(), .scalar_data(),
        .aux_re(1'b0), .aux_bank(3'd0), .aux_row(7'd0), .aux_valid(), .aux_data(),
        .we(we_q), .write_bank(write_addr_q[2:0]),
        .write_row({2'b0, write_addr_q[7:3]}), .write_data(write_data_q)
    );
`ifndef SYNTHESIS
    always @(posedge clk)
        if (!rst && !rst_fast)
            assert (phase === 1'b0)
                else $fatal(1, "SDP operand phases are not aligned to the core clock");
`endif
endmodule
