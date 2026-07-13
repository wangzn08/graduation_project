`timescale 1ns/1ps
// Smoke test for hqc_kem_mem: sequencer read/write, multiplier b-alias reads,
// multiplier o-write-then-readback, and acc scratch RMW. Verifies the shared
// storage mechanics (one bank set serving both the multiplier and the sequencer).
module tb_kem_mem;
    localparam int NWORDS=277, W=64, P=4, NBANK=16;
    localparam int AWB=$clog2(NWORDS), AWA=$clog2(2*NWORDS), BSW=$clog2(NBANK);

    logic clk=0; always #5 clk=~clk;
    logic rst_n;
    integer errors=0, i;

    logic [P*AWB-1:0] b_addr, o_addr;  logic [P*W-1:0] b_rd, o_wd;
    logic [P*AWA-1:0] acc_addr;        logic [P*W-1:0] acc_rd, acc_wd;
    logic [P-1:0] acc_we, o_we;
    logic [BSW-1:0] b_sel, o_sel, seq_bank;
    logic [AWB-1:0] seq_addr; logic seq_we; logic [W-1:0] seq_wd, seq_rd;

    hqc_kem_mem #(.N(17669),.NWORDS(NWORDS),.W(W),.P(P),.NBANK(NBANK)) dut(
        .clk,.rst_n,
        .b_addr_flat(b_addr),.b_rdata_flat(b_rd),
        .acc_addr_flat(acc_addr),.acc_rdata_flat(acc_rd),.acc_we(acc_we),.acc_wdata_flat(acc_wd),
        .o_addr_flat(o_addr),.o_we(o_we),.o_wdata_flat(o_wd),
        .b_bank_sel(b_sel),.o_bank_sel(o_sel),
        .seq_bank(seq_bank),.seq_addr(seq_addr),.seq_we(seq_we),.seq_wdata(seq_wd),.seq_rdata(seq_rd));

    task automatic seq_write(input [BSW-1:0] bk, input [AWB-1:0] ad, input [W-1:0] d);
        @(posedge clk); seq_bank=bk; seq_addr=ad; seq_wd=d; seq_we=1; @(posedge clk); seq_we=0;
    endtask
    task automatic seq_check(input [BSW-1:0] bk, input [AWB-1:0] ad, input [W-1:0] exp);
        @(posedge clk); seq_bank=bk; seq_addr=ad; #1;
        if (seq_rd !== exp) begin $display("MISMATCH seq bank%0d addr%0d got %h exp %h",bk,ad,seq_rd,exp); errors++; end
    endtask

    initial begin
        rst_n=0; acc_we=0; o_we=0; seq_we=0; b_sel=0; o_sel=0;
        b_addr=0; o_addr=0; acc_addr=0;
        repeat(3) @(posedge clk); rst_n=1; @(posedge clk);

        // 1) seq write then read back, two banks
        seq_write(5'd3, 9'd10, 64'hA1A1_0000_0000_0010);
        seq_write(5'd3, 9'd11, 64'hA1A1_0000_0000_0011);
        seq_write(5'd7, 9'd10, 64'h7777_0000_0000_0010);
        seq_check(5'd3, 9'd10, 64'hA1A1_0000_0000_0010);
        seq_check(5'd3, 9'd11, 64'hA1A1_0000_0000_0011);
        seq_check(5'd7, 9'd10, 64'h7777_0000_0000_0010);

        // 2) b-alias: point b at bank 3, read P lanes (addr 10,11,10,11) async
        b_sel = 5'd3;
        for (i=0;i<P;i++) b_addr[i*AWB +: AWB] = (i%2==0)? 9'd10 : 9'd11;
        #1;
        if (b_rd[0*W +: W] !== 64'hA1A1_0000_0000_0010) begin $display("MISMATCH b lane0"); errors++; end
        if (b_rd[1*W +: W] !== 64'hA1A1_0000_0000_0011) begin $display("MISMATCH b lane1"); errors++; end
        if (b_rd[2*W +: W] !== 64'hA1A1_0000_0000_0010) begin $display("MISMATCH b lane2"); errors++; end

        // 3) o-write into bank 9 (P lanes), then seq read back
        o_sel = 5'd9;
        @(posedge clk);
        for (i=0;i<P;i++) begin o_addr[i*AWB +: AWB]=i[AWB-1:0]; o_wd[i*W +: W]=64'hB000_0000_0000_0000 | i; end
        o_we = '1; @(posedge clk); o_we = '0;
        for (i=0;i<P;i++) seq_check(5'd9, i[AWB-1:0], 64'hB000_0000_0000_0000 | i);

        // 4) acc scratch RMW
        @(posedge clk);
        acc_addr[0 +: AWA]=10'd5; acc_wd[0 +: W]=64'hACC0_0000_0000_0005; acc_we[0]=1'b1;
        @(posedge clk); acc_we='0;
        acc_addr[0 +: AWA]=10'd5; #1;
        if (acc_rd[0 +: W] !== 64'hACC0_0000_0000_0005) begin $display("MISMATCH acc"); errors++; end

        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (kem_mem)");
        else begin $display("MISMATCH: %0d (kem_mem)", errors); $fatal(1); end
        $finish;
    end
endmodule
