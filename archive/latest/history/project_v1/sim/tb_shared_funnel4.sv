`timescale 1ns/1ps
module tb_shared_funnel4;
    logic clk=0,clk_fast=0,rst_fast=1;
    always #4 clk=~clk;
    always #2 clk_fast=~clk_fast;
    logic [127:0] low_word[0:7],high_word[0:7];
    logic [6:0] fine[0:7];
    wire [127:0] result[0:7];
    logic [127:0] expected[0:1][0:7];
    logic [255:0] joined;
    int seed=32'h812879;
    hqc_shared_funnel4 dut(.*);
    initial begin
        #1; rst_fast=0;
        for(int trial=0;trial<2050;trial++) begin
            @(posedge clk); #0.1;
            if(trial>=2) for(int bank=0;bank<8;bank++)
                assert(result[bank]===expected[trial%2][bank]) else $fatal(1,"continuous funnel mismatch trial=%0d bank=%0d",trial,bank);
            for(int bank=0;bank<8;bank++) begin
                for(int k=0;k<4;k++) begin
                    low_word[bank][32*k +:32]=$random(seed);
                    high_word[bank][32*k +:32]=$random(seed);
                end
                fine[bank]=7'(trial+bank);
                joined={high_word[bank],low_word[bank]};
                expected[trial%2][bank]=128'(joined >> fine[bank]);
            end
        end
        $display("SHARED FUNNEL4: 16384 full-width shifts PASSED");
        $finish;
    end
endmodule
