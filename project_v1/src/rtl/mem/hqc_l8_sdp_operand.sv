// Related-clock experiment: core edge, then issue and capture fast edges.
// rst_fast release must align phase 0 with the first fast edge after clk.
module hqc_l8_sdp_operand #(parameter bit FAST_STAGE = 0) (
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
    wire [7:0] store_re, store_waddr;
    wire [6:0] store_row [0:7];
    wire store_we;
    wire [127:0] store_wdata;

    if (FAST_STAGE) begin : g_fast_stage
        logic [7:0] req_fast_q, write_addr_fast_q;
        logic [6:0] row_fast_q [0:7];
        logic we_fast_q;
        logic [127:0] write_data_fast_q;
        // On phase 0 the RAM uses the previous staged address. The
        // registers accept the next request concurrently, without a bubble.
        always_ff @(posedge clk_fast) begin
            if (rst_fast) begin
                req_fast_q <= '0;
                we_fast_q <= 1'b0;
            end else if (!phase) begin
                req_fast_q <= req_q;
                we_fast_q <= we_q;
                if (we_q) begin
                    write_addr_fast_q <= write_addr_q;
                    write_data_fast_q <= write_data_q;
                end
                for (int b = 0; b < 8; b++)
                    if (req_q[b]) row_fast_q[b] <= row_q[b];
            end
        end
        assign store_re = req_fast_q;
        assign store_row = row_fast_q;
        assign store_we = we_fast_q;
        assign store_waddr = write_addr_fast_q;
        assign store_wdata = write_data_fast_q;
    end else begin : g_direct
        assign store_re = req_q;
        assign store_row = row_q;
        assign store_we = we_q;
        assign store_waddr = write_addr_q;
        assign store_wdata = write_data_q;
    end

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
        .mul_re(store_re), .mul_row(store_row), .mul_valid(fast_valid), .mul_data(fast_data),
        .scalar_re(1'b0), .scalar_bank(3'd0), .scalar_row(7'd0),
        .scalar_valid(), .scalar_data(),
        .aux_re(1'b0), .aux_bank(3'd0), .aux_row(7'd0), .aux_valid(), .aux_data(),
        .we(store_we), .write_bank(store_waddr[2:0]),
        .write_row({2'b0, store_waddr[7:3]}), .write_data(store_wdata)
    );
`ifndef SYNTHESIS
    always @(posedge clk)
        if (!rst && !rst_fast)
            assert (phase === 1'b0)
                else $fatal(1, "SDP operand phases are not aligned to the core clock");
`endif
endmodule
