`timescale 1ns/1ps
module tb_retire_ram16_packed;
    logic clk=0;always #4 clk=~clk;
    logic we=0,base_valid=0,retire_valid=0;
    logic [3:0] wa=0,ra=0;
    logic [127:0] contribution=0;
    wire [127:0] retired;
    logic [127:0] model[0:15],expected;
    int seed=32'h53117;
    hqc_retire_ram16_packed dut(.*);
    initial begin
        for(int k=0;k<16;k++) model[k]=0;
        for(int trial=0;trial<20000;trial++) begin
            @(negedge clk);
            we=1'($random(seed));base_valid=1'($random(seed));
            retire_valid=1'($random(seed));wa=4'($random(seed));ra=4'($random(seed));
            for(int k=0;k<4;k++) contribution[32*k+:32]=$random(seed);
            @(posedge clk);
            if(we) model[wa]=contribution^(base_valid ? model[wa]:128'd0);
            expected=retire_valid ? model[ra]:128'd0;
            // The vendor primitive commits its write after 100 ps.
            #0.2;
            assert(retired===expected) else $fatal(1,"packed RAM mismatch trial=%0d",trial);
        end
        $display("PACKED RETIRE: 20000 RMW/retire cases PASSED");$finish;
    end
endmodule
