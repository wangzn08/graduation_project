`timescale 1ns/1ps
module tb_retire_ram16;
    logic clk=0;
    always #4 clk=~clk;
    logic clk_fast=0,rst_fast=1;
    always #2 clk_fast=~clk_fast;
    logic we=0,base_valid=0,retire_valid=0;
    logic [3:0] wa=0,ra=0;
    logic [127:0] contribution=0;
    wire [127:0] retired;
    logic [127:0] model[0:15];
    logic [127:0] expected;
    int seed=32'h31971;
    hqc_retire_ram16 dut(.*);
    initial begin
        for(int i=0;i<16;i++) model[i]=0;
        #1; rst_fast=0;
        for(int trial=0;trial<20000;trial++) begin
            #1;
            we=1'($random(seed)); base_valid=1'($random(seed));
            retire_valid=1'($random(seed)); wa=4'($random(seed)); ra=4'($random(seed));
            for(int k=0;k<4;k++) contribution[32*k +:32]=$random(seed);
            @(posedge clk);
            if(we) model[wa]=contribution^(base_valid ? model[wa]:128'd0);
            expected=retire_valid ? model[ra]:128'd0;
            @(negedge clk); #0.1;
            assert(retired===expected) else $fatal(1,"single-read retire mismatch trial=%0d",trial);
        end
        $display("SINGLE READ RETIRE: 20000 RMW/retire cases PASSED");
        $finish;
    end
endmodule
