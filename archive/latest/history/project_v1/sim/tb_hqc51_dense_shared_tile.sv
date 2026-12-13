`timescale 1ns/1ps
module tb_hqc51_dense_shared_tile #(parameter int W=32);
    localparam int IW=3*W, OW=2*IW-1, STAGES=4+$clog2(W/16), CASES=1024;
    logic clk=0,rst_n=0,in_valid=0;
    logic [IW-1:0] a,b;
    wire in_ready,out_valid;
    wire [OW-1:0] product;
    logic [OW-1:0] expected[0:CASES-1];
    int sent=0,received=0,cycles=0,issue_cycle[0:CASES-1];
    bit checking=0;
    hqc51_dense_shared_tile #(.W(W)) dut(.*);
    always #4 clk=~clk;
    always @(posedge clk) begin
        cycles++;
        if (checking && rst_n && in_ready && in_valid) begin
            issue_cycle[sent]=cycles;
            if (sent>0 && sent%11!=0 && cycles!=issue_cycle[sent-1]+3)
                $fatal(1,"Shared tile initiation interval changed");
            sent++;
        end
        #1;
        if (checking && rst_n && out_valid) begin
            if (received>=sent || cycles!=issue_cycle[received]+STAGES-1 || product!==expected[received])
                $fatal(1,"Shared tile issue-to-retire mismatch at %0d",received);
            received++;
        end
    end
    initial begin
        repeat(4) @(negedge clk);
        rst_n=1;
        for (int abort_at=0;abort_at<STAGES-1;abort_at++) begin
            a='1; b='1; in_valid=1;
            @(negedge clk);
            in_valid=0;
            repeat(abort_at) @(negedge clk);
            rst_n=0;
            repeat(2) @(negedge clk);
            rst_n=1;
            repeat(STAGES+1) begin
                @(negedge clk);
                if (!in_ready || out_valid) $fatal(1,"Reset did not discard pending tile");
            end
        end
        checking=1;
        for (int i=0;i<CASES;i++) begin
            if (i%11==0) begin in_valid=0; repeat(5) @(negedge clk); end
            while (!in_ready) @(negedge clk);
            for (int j=0;j<IW;j+=32) begin a[j+:32]=$random; b[j+:32]=$random; end
            if (i==0) begin a=IW'(1)<<(IW-1); b=IW'(1)<<(IW-1); end
            expected[i]='0;
            for (int j=0;j<IW;j++) if (b[j]) expected[i]^=OW'(a)<<j;
            in_valid=1;
            @(negedge clk);
            in_valid=0;
            a='x; b='x;
        end
        repeat(STAGES+2) @(negedge clk);
        if (sent!=CASES || received!=CASES) $fatal(1,"Shared tile dropped requests");
        $display("HQC51 SHARED TILE PASS: %0d cases, chunk=%0d stages=%0d II=3",received,W,STAGES);
        $finish;
    end
    initial begin #200000; $fatal(1,"Shared tile test timeout"); end
endmodule
