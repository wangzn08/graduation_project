// Experimental 2x-clock vector store. Requests are synchronous to clk_fast:
// phase 0 issues all eight multiplier reads; phase 1 issues one scalar read.
// Writes use the independent SDP port on phase 1. A same-edge read sees old data.
module hqc_vec128_sdp_phase (
    input  logic clk_fast,
    input  logic rst,
    output logic phase,
    input  logic [7:0] mul_re,
    input  wire [6:0] mul_row [0:7],
    output logic [7:0] mul_valid,
    output logic [127:0] mul_data [0:7],
    input  logic scalar_re,
    input  logic [2:0] scalar_bank,
    input  logic [6:0] scalar_row,
    output logic scalar_valid,
    output logic [127:0] scalar_data,
    input  logic we,
    input  logic [2:0] write_bank,
    input  logic [6:0] write_row,
    input  logic [127:0] write_data
);
    wire [127:0] raw [0:7];
    logic [7:0] mul_pending_q;
    logic scalar_pending_q, scalar_stage_q;
    logic [2:0] scalar_bank_q;
    logic scalar_half_q;
    logic [127:0] scalar_lo_q, scalar_hi_q;

    for (genvar b = 0; b < 8; b++) begin : g_bank
        hqc_bram_sdpram #(.DEPTH(128), .W(128)) u_ram (
            .clk(clk_fast),
            .we(!rst && phase && we && write_bank == 3'(b)),
            .waddr(write_row), .wdata(write_data),
            .raddr(phase ? scalar_row : mul_row[b]),
            .rdata(raw[b])
        );
        always_ff @(posedge clk_fast)
            if (mul_pending_q[b]) mul_data[b] <= raw[b];
    end

    // Capture the wide scalar select in two stages, not a bank-to-core mux.
    always_ff @(posedge clk_fast) begin
        if (scalar_pending_q) begin
            scalar_lo_q <= raw[{1'b0, scalar_bank_q[1:0]}];
            scalar_hi_q <= raw[{1'b1, scalar_bank_q[1:0]}];
            scalar_half_q <= scalar_bank_q[2];
        end
        if (scalar_stage_q)
            scalar_data <= scalar_half_q ? scalar_hi_q : scalar_lo_q;
    end

    always_ff @(posedge clk_fast) begin
        if (rst) begin
            phase <= 1'b0;
            mul_pending_q <= '0;
            mul_valid <= '0;
            scalar_pending_q <= 1'b0;
            scalar_stage_q <= 1'b0;
            scalar_valid <= 1'b0;
        end else begin
            phase <= !phase;
            mul_pending_q <= phase ? '0 : mul_re;
            mul_valid <= mul_pending_q;
            scalar_pending_q <= phase && scalar_re;
            if (phase && scalar_re) scalar_bank_q <= scalar_bank;
            scalar_stage_q <= scalar_pending_q;
            scalar_valid <= scalar_stage_q;
        end
    end
endmodule
