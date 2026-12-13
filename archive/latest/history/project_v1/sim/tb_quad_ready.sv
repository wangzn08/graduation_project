`timescale 1ns/1ps
module tb_quad_ready;
    logic clk=0,rst_n=0;
    always #4 clk=~clk;
    wire clk_fast,clk_quad,clk_snapshot,clk_return_lo,rst_quad,rst_fast,ready;
    hqc_sdp_clock dut(.*);
    integer cycles;
    initial begin
        #110;
        for(integer trial=0;trial<32;trial=trial+1) begin
            rst_n=0;
            #1;
            assert(!ready) else $fatal(1,"Ready did not clear asynchronously");
            #($urandom_range(13,71)+0.25);
            rst_n=1;
            cycles=0;
            while(!ready && cycles<5000) begin
                @(negedge clk);
                cycles=cycles+1;
            end
            assert(ready && !rst_fast && !rst_quad)
                else $fatal(1,"Ready timeout or reset still asserted trial=%0d",trial);
            repeat(12) begin
                @(negedge clk);
                assert(ready && !rst_fast && !rst_quad)
                    else $fatal(1,"Readiness changed after settling trial=%0d",trial);
            end
        end
        $display("SIM RESULT: 32 asynchronous quad readiness restarts PASSED");
        $finish;
    end
endmodule
