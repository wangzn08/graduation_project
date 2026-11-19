// Core request captured at C0. Each phase stages its next request while
// issuing the previous one: phase 0 for B (aux or multiply), 1 for A.
// Registered returns: multiplier at C2, scalar and aux together at C3.
module hqc_vec128_sdp_bridge (
    input  logic clk, clk_fast, rst, rst_fast,
    input  logic [7:0] mul_re,
    input  wire [6:0] mul_row [0:7],
    output logic [7:0] mul_valid,
    output logic [127:0] mul_data [0:7],
    input  logic scalar_re, scalar_we,
    input  logic [2:0] scalar_bank,
    input  logic [6:0] scalar_row,
    input  logic [127:0] scalar_wdata,
`ifdef HQC_VECTOR_TAIL_PIPE
    input  logic scalar_tail,
`endif
    output logic scalar_valid,
    output logic [127:0] scalar_data,
    input  logic aux_re,
    input  logic [2:0] aux_bank,
    input  logic [6:0] aux_row,
    output logic aux_valid,
    output logic [127:0] aux_data
);
    typedef struct packed {
        logic re;
        logic [2:0] bank;
        logic [6:0] row;
    } single_req_t;
    single_req_t scalar_core_q, aux_core_q, scalar_fast_q, aux_fast_q;
    logic [7:0] mul_core_q, mul_fast_q;
    logic [6:0] row_core_q [0:7];
    logic [6:0] row_fast_q [0:7];
    logic we_core_q, we_fast_q;
    logic [127:0] wdata_core_q, wdata_fast_q;
    wire phase;
    wire [7:0] mul_fast_valid;
    wire [127:0] mul_fast_data [0:7];
    wire scalar_fast_valid, aux_fast_valid;
    wire [127:0] scalar_fast_data, aux_fast_data;
    logic aux_return_valid_q;

`ifdef HQC_VECTOR_TAIL_PIPE
    logic tail_core_q, tail_fast_q;
    // Carry one mask bit with the write packet across the existing stages.
    // The data registers need neither a wide pre-mask nor a reset decode.
    always_ff @(posedge clk)
        if (scalar_we) tail_core_q <= scalar_tail;
    always_ff @(posedge clk_fast)
        if (!rst_fast && phase && we_core_q) tail_fast_q <= tail_core_q;
    wire [127:0] store_wdata = tail_fast_q ? {123'd0, wdata_fast_q[4:0]} : wdata_fast_q;
`else
    wire [127:0] store_wdata = wdata_fast_q;
`endif

    always_ff @(posedge clk) begin
        scalar_core_q <= {!rst && scalar_re, scalar_bank, scalar_row};
        aux_core_q <= {!rst && aux_re, aux_bank, aux_row};
        mul_core_q <= rst ? '0 : mul_re;
        we_core_q <= !rst && scalar_we;
        if (scalar_we) wdata_core_q <= scalar_wdata;
        for (int b = 0; b < 8; b++)
            if (mul_re[b]) row_core_q[b] <= mul_row[b];

        mul_valid <= rst ? '0 : mul_fast_valid;
        scalar_valid <= !rst && scalar_fast_valid;
        aux_valid <= !rst && aux_return_valid_q;
        for (int b = 0; b < 8; b++)
            if (mul_fast_valid[b]) mul_data[b] <= mul_fast_data[b];
        if (scalar_fast_valid) scalar_data <= scalar_fast_data;
        if (aux_return_valid_q) aux_data <= aux_fast_data;
    end

    always_ff @(posedge clk_fast) begin
        if (rst_fast) begin
            scalar_fast_q <= '0;
            aux_fast_q <= '0;
            mul_fast_q <= '0;
            we_fast_q <= 1'b0;
            aux_return_valid_q <= 1'b0;
        end else if (!phase) begin
            aux_fast_q <= aux_core_q;
            mul_fast_q <= mul_core_q;
            for (int b = 0; b < 8; b++)
                if (mul_core_q[b]) row_fast_q[b] <= row_core_q[b];
        end else begin
            scalar_fast_q <= scalar_core_q;
            we_fast_q <= we_core_q;
            if (we_core_q) wdata_fast_q <= wdata_core_q;
            // Aux is produced one fast edge before scalar; hold its tag
            // through the core edge. The aux payload has its own register.
            aux_return_valid_q <= aux_fast_valid;
        end
    end

    hqc_vec128_sdp_phase u_store (
        .clk_fast, .rst(rst_fast), .phase,
        .mul_re(mul_fast_q), .mul_row(row_fast_q),
        .mul_valid(mul_fast_valid), .mul_data(mul_fast_data),
        .scalar_re(scalar_fast_q.re), .scalar_bank(scalar_fast_q.bank),
        .scalar_row(scalar_fast_q.row), .scalar_valid(scalar_fast_valid),
        .scalar_data(scalar_fast_data),
        .aux_re(aux_fast_q.re), .aux_bank(aux_fast_q.bank), .aux_row(aux_fast_q.row),
        .aux_valid(aux_fast_valid), .aux_data(aux_fast_data),
        .we(we_fast_q), .write_bank(scalar_fast_q.bank),
        .write_row(scalar_fast_q.row), .write_data(store_wdata)
    );

`ifndef SYNTHESIS
    always @(posedge clk)
        if (!rst && !rst_fast) begin
            assert (phase === 1'b0) else $fatal(1, "SDP bridge phase is misaligned");
            assert (!(aux_re && |mul_re)) else $fatal(1, "SDP bridge B-port conflict");
        end
`endif
endmodule
