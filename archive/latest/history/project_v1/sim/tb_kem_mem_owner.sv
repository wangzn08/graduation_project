`timescale 1ns/1ps
module tb_kem_mem_owner;
    localparam int P=2, W=64, NWORDS=4, NBANK=2;
    logic clk=0; always #5 clk=~clk;
    logic rst_n=1;
    logic [P*$clog2(NWORDS)-1:0] b_addr_flat='0;
    logic [P*W-1:0] b_rdata_flat;
    logic [P*$clog2(2*NWORDS)-1:0] acc_addr_flat='0, acc_waddr_flat='0;
    logic [P*W-1:0] acc_rdata_flat, acc_wdata_flat='0;
    logic [P-1:0] acc_we='0;
    logic [P*$clog2(NWORDS)-1:0] o_addr_flat='0;
    logic [P-1:0] o_we='0;
    logic [P*W-1:0] o_wdata_flat='0;
    logic b_bank_sel='0, o_bank_sel='0, seq_bank='0;
    logic [$clog2(NWORDS)-1:0] seq_addr='0;
    logic seq_we=0, mul_read_en=0;
    logic [W-1:0] seq_wdata='0, seq_rdata;

    hqc_kem_mem #(.N(193),.NWORDS(NWORDS),.W(W),.P(P),.NBANK(NBANK)) dut (
        .clk,.rst_n,.b_addr_flat,.b_rdata_flat,.acc_addr_flat,.acc_rdata_flat,
        .acc_waddr_flat,.acc_we,.acc_wdata_flat,.o_addr_flat,.o_we,
        .o_wdata_flat,.b_bank_sel,.o_bank_sel,.mul_read_en,
        .seq_bank,.seq_addr,.seq_we,.seq_wdata,.seq_rdata);

    task automatic seq_write(input logic bank, input int addr, input logic [63:0] data);
        seq_bank=bank; seq_addr=addr; seq_wdata=data; seq_we=1;
        @(posedge clk); #1; seq_we=0;
    endtask

    initial begin
        repeat(2) @(posedge clk);
        seq_write(0,0,64'h0123456789abcdef);
        seq_write(1,0,64'hfedcba9876543210);

        mul_read_en=0; seq_bank=0; seq_addr=0;
        repeat(2) @(posedge clk); #1;
        if(seq_rdata!==64'h0123456789abcdef) $fatal(1,"sequencer owner read failed");

        mul_read_en=1; b_bank_sel=1; b_addr_flat='0;
        repeat(2) @(posedge clk); #1;
        if(b_rdata_flat[63:0]!==64'hfedcba9876543210) $fatal(1,"multiplier owner read failed");

        $display("KEM MEM OWNER TEST: PASSED");
        $finish;
    end
endmodule
