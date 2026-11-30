// Experimental 2x-clock vector store. Requests are synchronous to clk_fast:
// phase 0 issues all eight multiplier reads or one auxiliary read;
// phase 1 issues one scalar read.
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
    input  logic aux_re,
    input  logic [2:0] aux_bank,
    input  logic [6:0] aux_row,
    output logic aux_valid,
    output logic [127:0] aux_data,
    input  logic we,
    input  logic [2:0] write_bank,
    input  logic [6:0] write_row,
    input  logic [127:0] write_data
);
    wire [127:0] raw [0:7];
    logic [7:0] mul_pending_q;
    logic single_pending_q, single_stage_q;
    logic single_aux_q, stage_aux_q;
    logic [2:0] single_bank_q;
    logic scalar_half_q;
    logic [127:0] scalar_lo_q, scalar_hi_q;
    wire aux_issue = !phase && aux_re;
    wire single_issue = phase ? scalar_re : aux_re;

    for (genvar b = 0; b < 8; b++) begin : g_bank
        wire bank_we=!rst && phase && we && write_bank == 3'(b);
        wire [6:0] bank_raddr=phase ? scalar_row : (aux_re ? aux_row : mul_row[b]);
`ifdef HQC_VECTOR_SPLIT_BRAM
        hqc_bram_sdpram #(.DEPTH(128), .W(72)) u_lo (
            .clk(clk_fast),.we(bank_we),.waddr(write_row),.wdata(write_data[71:0]),
            .raddr(bank_raddr),.rdata(raw[b][71:0]));
        hqc_bram_sdpram #(.DEPTH(128), .W(36)) u_mid (
            .clk(clk_fast),.we(bank_we),.waddr(write_row),.wdata(write_data[107:72]),
            .raddr(bank_raddr),.rdata(raw[b][107:72]));
        (* ram_style="distributed" *) logic [19:0] high_mem[0:127];
        logic [19:0] high_q;
        always_ff @(posedge clk_fast) begin
            if (bank_we) high_mem[write_row]<=write_data[127:108];
            high_q<=high_mem[bank_raddr];
        end
        assign raw[b][127:108]=high_q;
`else
        hqc_bram_sdpram #(.DEPTH(128), .W(128)) u_ram (
            .clk(clk_fast),
            .we(bank_we),
            .waddr(write_row), .wdata(write_data),
            .raddr(bank_raddr),
            .rdata(raw[b])
        );
`endif
        always_ff @(posedge clk_fast)
            if (mul_pending_q[b]) mul_data[b] <= raw[b];
    end

    // Capture the wide scalar select in two stages, not a bank-to-core mux.
    always_ff @(posedge clk_fast) begin
        if (single_pending_q) begin
            scalar_lo_q <= raw[{1'b0, single_bank_q[1:0]}];
            scalar_hi_q <= raw[{1'b1, single_bank_q[1:0]}];
            scalar_half_q <= single_bank_q[2];
            stage_aux_q <= single_aux_q;
        end
        if (single_stage_q) begin
            if (stage_aux_q) aux_data <= scalar_half_q ? scalar_hi_q : scalar_lo_q;
            else scalar_data <= scalar_half_q ? scalar_hi_q : scalar_lo_q;
        end
    end

    always_ff @(posedge clk_fast) begin
        if (rst) begin
            phase <= 1'b0;
            mul_pending_q <= '0;
            mul_valid <= '0;
            single_pending_q <= 1'b0;
            single_stage_q <= 1'b0;
            scalar_valid <= 1'b0;
            aux_valid <= 1'b0;
        end else begin
            phase <= !phase;
            mul_pending_q <= (phase || aux_re) ? '0 : mul_re;
            mul_valid <= mul_pending_q;
            single_pending_q <= single_issue;
            if (single_issue) begin
                single_bank_q <= phase ? scalar_bank : aux_bank;
                single_aux_q <= aux_issue;
            end
            single_stage_q <= single_pending_q;
            scalar_valid <= single_stage_q && !stage_aux_q;
            aux_valid <= single_stage_q && stage_aux_q;
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk_fast)
        if (!rst && !phase && aux_re)
            assert (mul_re == '0) else $fatal(1, "auxiliary/multiplier ownership conflict");
`endif
endmodule
