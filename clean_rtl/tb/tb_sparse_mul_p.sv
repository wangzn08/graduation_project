// -----------------------------------------------------------------------------
// tb_sparse_mul_p : self-checking TB for the P-lane hqc_sparse_mul_p.
// Multi-ported behavioral b/acc/o memories. Checks bit-exact vs C vectors.
// Pass signature: "SIM RESULT: ALL TESTS PASSED". +define+VARIANT/WB/PB.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
`ifndef VARIANT
 `define VARIANT 1
`endif
`ifndef WB
 `define WB 32
`endif
`ifndef PB
 `define PB 4
`endif

module tb_sparse_mul_p;
    import hqc_pkg::*;
    localparam int VARIANT = `VARIANT;
    localparam int W       = `WB;
    localparam int P       = `PB;
    localparam int N       = hqc_N(VARIANT);
    localparam int NWORDS  = (N + W - 1) / W;
    localparam int MAX_W   = hqc_OMEGA_R(VARIANT);
    localparam int LOGN    = hqc_LOGN(VARIANT);
    localparam int AW_B    = $clog2(NWORDS);
    localparam int AW_ACC  = $clog2(2*NWORDS);

    logic clk = 0; always #5 clk = ~clk;
    logic rst_n = 0;

    logic                        start, busy, done;
    logic [$clog2(MAX_W+1)-1:0]  weight;
    logic [MAX_W*LOGN-1:0]       idx_flat;

    logic [P*AW_B-1:0]   b_addr_flat;    logic [P*W-1:0] b_rdata_flat;
    logic [P*AW_ACC-1:0] acc_addr_flat;  logic [P*W-1:0] acc_rdata_flat;
    logic [P*AW_ACC-1:0] acc_waddr_flat;
    logic [P-1:0]        acc_we;         logic [P*W-1:0] acc_wdata_flat;
    logic [P*AW_B-1:0]   o_addr_flat;    logic [P-1:0]   o_we;  logic [P*W-1:0] o_wdata_flat;

    logic [W-1:0] b_mem   [0:NWORDS-1];
    logic [W-1:0] acc_mem [0:2*NWORDS-1];
    logic [W-1:0] o_mem   [0:NWORDS-1];
    logic [W-1:0] exp_o   [0:NWORDS-1];

    // P-ported async reads
    always_comb begin
        for (int p = 0; p < P; p++) begin
            b_rdata_flat[p*W +: W]   = b_mem[b_addr_flat[p*AW_B +: AW_B]];
            acc_rdata_flat[p*W +: W] = acc_mem[acc_addr_flat[p*AW_ACC +: AW_ACC]];
        end
    end
    // P-ported sync writes
    always_ff @(posedge clk) begin
        for (int p = 0; p < P; p++) begin
            if (acc_we[p]) acc_mem[acc_waddr_flat[p*AW_ACC +: AW_ACC]] <= acc_wdata_flat[p*W +: W];
            if (o_we[p])   o_mem[o_addr_flat[p*AW_B +: AW_B]]         <= o_wdata_flat[p*W +: W];
        end
    end

    hqc_sparse_mul_p #(.N(N), .NWORDS(NWORDS), .MAX_W(MAX_W), .LOGN(LOGN), .W(W), .P(P)) dut (
        .clk, .rst_n, .start, .weight, .idx_flat,
        .b_addr_flat, .b_rdata_flat,
        .acc_addr_flat, .acc_rdata_flat, .acc_waddr_flat, .acc_we, .acc_wdata_flat,
        .o_addr_flat, .o_we, .o_wdata_flat, .busy, .done);

    logic [63:0] idx_arr [0:MAX_W-1];
    logic [63:0] wgt_arr [0:0];
    string base;
    integer i, errors, cyc;
    initial begin
        base = "../tb/vectors";
        $readmemh($sformatf("%s/wgt_%0d.mem", base, N), wgt_arr);
        $readmemh($sformatf("%s/idx_%0d.mem", base, N), idx_arr);
        $readmemh($sformatf("%s/b_w%0d_%0d.mem", base, W, N), b_mem);
        $readmemh($sformatf("%s/o_w%0d_%0d.mem", base, W, N), exp_o);
        weight = wgt_arr[0][$clog2(MAX_W+1)-1:0];
        idx_flat = '0;
        for (i = 0; i < MAX_W; i++) idx_flat[i*LOGN +: LOGN] = idx_arr[i][LOGN-1:0];

        start = 0; rst_n = 0;
        repeat (4) @(posedge clk);
        rst_n = 1; @(posedge clk);
        start = 1; @(posedge clk); start = 0;

        cyc = 0;
        while (!done) begin
            @(posedge clk); cyc = cyc + 1;
            if (cyc > 40*(MAX_W+4)*(NWORDS+8)) begin
                $display("MISMATCH: TIMEOUT (N=%0d W=%0d P=%0d)", N, W, P); $fatal(1);
            end
        end
        @(posedge clk);

        errors = 0;
        for (i = 0; i < NWORDS; i++)
            if (o_mem[i] !== exp_o[i]) begin
                if (errors < 8) $display("MISMATCH word %0d: got %0h exp %0h", i, o_mem[i], exp_o[i]);
                errors = errors + 1;
            end
        if (errors == 0)
            $display("SIM RESULT: ALL TESTS PASSED  (N=%0d W=%0d P=%0d NWORDS=%0d cycles=%0d)",
                     N, W, P, NWORDS, cyc);
        else begin $display("MISMATCH: %0d/%0d words (N=%0d W=%0d P=%0d)", errors, NWORDS, N, W, P); $fatal(1); end
        $finish;
    end
endmodule
