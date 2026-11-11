// The linear accumulator occupies unused rows of the eight source banks.
// One fast edge reads sources; the other reads/writes accumulator rows.
module hqc_mul_wide_linear_banks #(
    parameter bit FAST_CAPTURE = 0,
    parameter bit PACKED_ROWS = 0,
    parameter int LANES = 8
) (
    input wire clk, clk_fast, rst_n,
    input wire load_we,
    input wire [7:0] load_addr,
    input wire [6:0] load_slot_base, source_slot_base,
    input wire [127:0] load_data,
    input wire [4:0] src_row,
    input wire [5:0] acc_row [0:LANES-1],
    output logic [127:0] src_data [0:LANES-1], acc_data [0:LANES-1],
    input wire acc_we,
    input wire [5:0] write_row [0:LANES-1],
    input wire [127:0] write_data [0:LANES-1]
);
    localparam int LB = $clog2(LANES);
    localparam int AW = PACKED_ROWS ? 8 : 7;
    localparam logic [AW-1:0] ACC_BASE = PACKED_ROWS ? 8'd128 : 8'd32;
    logic phase_q;
    logic [AW-1:0] src_addr_q;
    logic [127:0] scalar_data_q;
    logic [AW-1:0] scalar_addr_q;
    wire [127:0] masked_load = load_addr == 138 ? {123'd0,load_data[4:0]} : load_data;
    always_ff @(posedge clk_fast) begin
        if (!rst_n) phase_q <= 1'b0;
        else phase_q <= !phase_q;
    end
    always_ff @(posedge clk) begin
        src_addr_q <= AW'(src_row) + (PACKED_ROWS ? AW'(source_slot_base) : '0);
        if (PACKED_ROWS) begin
            scalar_addr_q <= AW'(load_slot_base) + AW'(load_addr >> LB);
            scalar_data_q <= masked_load;
        end
    end

    for (genvar b=0; b<LANES; b++) begin : g_bank
        logic [AW-1:0] acc_addr_q, wr_addr_q;
        logic [127:0] wr_data_q, fast_src_q;
        logic we_q, scalar_we_q;
        wire [127:0] raw;
        wire load_bank = load_we && load_addr[LB-1:0] == LB'(b);
        always_ff @(posedge clk) begin
            acc_addr_q <= ACC_BASE + AW'(acc_row[b]);
            we_q <= rst_n && (acc_we || (!PACKED_ROWS && load_bank));
            scalar_we_q <= rst_n && PACKED_ROWS && load_bank;
            wr_addr_q <= !PACKED_ROWS && load_bank ? AW'(load_addr >> LB) :
                                      ACC_BASE + AW'(write_row[b]);
            wr_data_q <= !PACKED_ROWS && load_bank ? masked_load : write_data[b];
        end
        always_ff @(posedge clk_fast)
            if (phase_q) fast_src_q <= raw;

        if (FAST_CAPTURE) begin : g_capture
            logic [127:0] src_aligned_q, acc_fast_q;
            always_ff @(posedge clk_fast) if (!phase_q) begin
                src_aligned_q <= fast_src_q;
                acc_fast_q <= raw;
            end
            always_ff @(posedge clk) begin
                src_data[b] <= src_aligned_q;
                acc_data[b] <= acc_fast_q;
            end
        end else begin : g_direct
            always_ff @(posedge clk) begin
                src_data[b] <= fast_src_q;
                acc_data[b] <= raw;
            end
        end

        hqc_bram_sdpram #(.DEPTH(1 << AW),.W(128)) u_ram (
            .clk(clk_fast), .we(rst_n && ((phase_q != FAST_CAPTURE && we_q) ||
                                          (PACKED_ROWS && phase_q && scalar_we_q))),
            .waddr(PACKED_ROWS && phase_q ? scalar_addr_q : wr_addr_q),
            .wdata(PACKED_ROWS && phase_q ? scalar_data_q : wr_data_q),
            .raddr(phase_q ? acc_addr_q : src_addr_q), .rdata(raw)
        );
    end
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n) begin
        assert (phase_q === 1'b0) else $fatal(1,"wide bank phase mismatch");
        assert (!(load_we && acc_we && (!PACKED_ROWS || load_slot_base == source_slot_base)))
            else $fatal(1,"wide bank write ownership conflict");
        if (PACKED_ROWS)
            assert (FAST_CAPTURE && load_slot_base <= 108 && source_slot_base <= 108)
                else $fatal(1,"wide packed row configuration invalid");
    end
`endif
endmodule
