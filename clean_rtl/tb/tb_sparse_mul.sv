// -----------------------------------------------------------------------------
// tb_sparse_mul : self-checking testbench for hqc_sparse_mul.
//
// Loads idx / b / expected-o vectors generated from the C reference vect_mul
// (gen/gen_mul_vectors.c), runs the DUT, and compares every result word.
// Prints "SIM RESULT: ALL TESTS PASSED" on success (the pass signature the
// duiker run script greps for), or "MISMATCH ..." + $fatal on failure.
//
// Variant selected at compile time:  +define+VARIANT=1|3|5  (default 1).
// Behavioral external memories model the b / acc / o SRAMs.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
`ifndef VARIANT
 `define VARIANT 1
`endif
`ifndef WB
 `define WB 64
`endif

module tb_sparse_mul;
    import hqc_pkg::*;

    localparam int VARIANT = `VARIANT;
    localparam int W       = `WB;                 // word width (64 or 32)
    localparam int N       = hqc_N(VARIANT);
    localparam int NWORDS  = (N + W - 1) / W;     // ceil(N/W) -- valid for 64 and 32
    localparam int MAX_W   = hqc_OMEGA_R(VARIANT);
    localparam int LOGN    = hqc_LOGN(VARIANT);

    // ---- clock / reset ----
    logic clk = 0;  always #5 clk = ~clk;
    logic rst_n = 0;

    // ---- DUT <-> external memories ----
    logic                        start, busy, done;
    logic [$clog2(MAX_W+1)-1:0]  weight;
    logic [MAX_W*LOGN-1:0]       idx_flat;

    logic [$clog2(NWORDS)-1:0]   b_addr;     logic [W-1:0] b_rdata;
    logic [$clog2(2*NWORDS)-1:0] acc_addr;   logic [W-1:0] acc_rdata;
    logic                        acc_we;     logic [W-1:0] acc_wdata;
    logic [$clog2(NWORDS)-1:0]   o_addr;     logic         o_we;  logic [W-1:0] o_wdata;

    logic [W-1:0] b_mem   [0:NWORDS-1];
    logic [W-1:0] acc_mem [0:2*NWORDS-1];
    logic [W-1:0] o_mem   [0:NWORDS-1];
    logic [W-1:0] exp_o   [0:NWORDS-1];

    assign b_rdata   = b_mem[b_addr];
    assign acc_rdata = acc_mem[acc_addr];
    always_ff @(posedge clk) begin
        if (acc_we) acc_mem[acc_addr] <= acc_wdata;
        if (o_we)   o_mem[o_addr]     <= o_wdata;
    end

    hqc_sparse_mul #(.N(N), .NWORDS(NWORDS), .MAX_W(MAX_W), .LOGN(LOGN), .W(W)) dut (
        .clk, .rst_n, .start, .weight, .idx_flat,
        .b_addr, .b_rdata,
        .acc_addr, .acc_rdata, .acc_we, .acc_wdata,
        .o_addr, .o_we, .o_wdata, .busy, .done
    );

    // ---- vector loading ----
    logic [63:0]     idx_arr [0:MAX_W-1];   // 64-bit .mem words (idx is W-independent), sliced
    logic [63:0]     wgt_arr [0:0];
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

        // reset + kick
        start = 0; rst_n = 0;
        repeat (4) @(posedge clk);
        rst_n = 1;
        @(posedge clk); start = 1;
        @(posedge clk); start = 0;

        // wait for done (with watchdog)
        cyc = 0;
        while (!done) begin
            @(posedge clk);
            cyc = cyc + 1;
            if (cyc > 20*(MAX_W+4)*(NWORDS+8)) begin
                $display("MISMATCH: TIMEOUT waiting for done (N=%0d)", N);
                $fatal(1);
            end
        end
        @(posedge clk);  // let last o write commit

        // compare
        errors = 0;
        for (i = 0; i < NWORDS; i++) begin
            if (o_mem[i] !== exp_o[i]) begin
                if (errors < 8)
                    $display("MISMATCH word %0d: got %016h exp %016h", i, o_mem[i], exp_o[i]);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("SIM RESULT: ALL TESTS PASSED  (N=%0d weight=%0d NWORDS=%0d cycles=%0d)",
                     N, weight, NWORDS, cyc);
        else begin
            $display("MISMATCH: %0d/%0d words wrong (N=%0d)", errors, NWORDS, N);
            $fatal(1);
        end
        $finish;
    end
endmodule
