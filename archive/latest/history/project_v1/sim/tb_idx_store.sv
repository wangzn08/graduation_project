`timescale 1ns/1ps
module tb_idx_store;
    logic clk = 0, rst_n = 0;
    logic we, re;
    logic [2:0] wbank, rbank;
    logic [6:0] waddr, raddr;
    logic [14:0] wdata, rdata;
    logic rvalid;
    always #5 clk = ~clk;

    hqc_idx_store dut (.*);

    task automatic write_idx(input logic [2:0] bank,
                             input logic [6:0] addr,
                             input logic [14:0] data);
        begin
            @(negedge clk); we=1; wbank=bank; waddr=addr; wdata=data;
            @(negedge clk); we=0;
        end
    endtask

    task automatic read_check(input logic [2:0] bank,
                              input logic [6:0] addr,
                              input logic [14:0] expected);
        begin
            @(negedge clk); re=1; rbank=bank; raddr=addr;
            @(posedge clk); #1;
            if (!rvalid || rdata !== expected)
                $fatal(1, "read bank=%0d addr=%0d got=%h expected=%h valid=%b",
                       bank, addr, rdata, expected, rvalid);
            @(negedge clk); re=0;
        end
    endtask

    initial begin
        we=0; re=0; wbank=0; rbank=0; waddr=0; raddr=0; wdata=0;
        repeat (3) @(posedge clk); rst_n=1;
        write_idx(0, 0, 15'h0123);
        write_idx(1, 0, 15'h1456);
        write_idx(2, 74, 15'h3abc);
        read_check(0, 0, 15'h0123);
        read_check(1, 0, 15'h1456);
        read_check(2, 74, 15'h3abc);

        // A common-clock read/write collision must return the old word.
        @(negedge clk);
        re=1; rbank=1; raddr=0;
        we=1; wbank=1; waddr=0; wdata=15'h0555;
        @(posedge clk); #1;
        if (!rvalid || rdata !== 15'h1456) $fatal(1, "read-first collision failed");
        @(negedge clk); re=0; we=0;
        read_check(1, 0, 15'h0555);
        $display("IDX STORE: ALL TESTS PASSED");
        $finish;
    end
endmodule
