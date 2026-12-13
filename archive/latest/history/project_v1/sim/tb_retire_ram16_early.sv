`timescale 1ns/1ps
module tb_retire_ram16_early;
    logic clk=0,clk_fast=0,rst_fast=1;
    always #4 clk=~clk;
    always #2 clk_fast=~clk_fast;
    logic we=0,base_valid=0,retire_valid=0;
    logic [3:0] wa=0,ra_early=0;
    logic [127:0] contribution=0;
    wire [127:0] retired;
    logic [127:0] model[0:15],expected;
    int seed=32'hb13571c;
    int resets=0;
    hqc_retire_ram16_early dut(.*);
    initial begin
        for(int k=0;k<16;k++) model[k]=0;
        #1;rst_fast=0;
        for(int trial=0;trial<20000;trial++) begin
            @(posedge clk);
            if(we) model[wa]=contribution^(base_valid ? model[wa]:128'd0);
            #0.1;
            retire_valid=1'($random(seed));
            expected=retire_valid ? model[ra_early]:128'd0;
            // These values are for the following core write edge.
            wa=4'($random(seed));we=1'($random(seed));
            base_valid=1'($random(seed));
            for(int k=0;k<4;k++) contribution[32*k+:32]=$random(seed);
            @(negedge clk);#0.1;
            assert(retired===expected)
                else $fatal(1,"early RAM trial=%0d got=%h expected=%h",trial,retired,expected);
            ra_early=4'($random(seed));
            if(trial%4096==4095) begin
                we=0;retire_valid=0;rst_fast=1;
                #0.1;assert(retired===128'd0) else $fatal(1,"early RAM reset output");
                @(posedge clk_fast);#0.1;rst_fast=0;
                resets++;
            end
        end
        $display("EARLY READ RETIRE: 20000 RMW/retire cases PASSED resets=%0d",resets);
        $finish;
    end
    initial begin #1000000;$fatal(1,"early RAM timeout");end
endmodule
