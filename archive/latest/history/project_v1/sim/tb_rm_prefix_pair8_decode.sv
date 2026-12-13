`timescale 1ns/1ps
module tb_rm_prefix_pair8_decode;
    logic clk=0, enable=0;
    logic [7:0] counts [0:7];
    wire [15:0] coefficients [0:7];
    logic [15:0] expected [0:7];
    always #4 clk=~clk;
    hqc_rm_prefix_rom8 dut(.*);
    initial begin
        for (int trial=0; trial<256; trial++) begin
            @(negedge clk);
            enable=1;
            for (int lane=0; lane<8; lane++) begin
                int a,b,c,d;
                counts[lane]=8'(trial+lane*29);
                a=int'(counts[lane][1:0]); b=int'(counts[lane][3:2]);
                c=int'(counts[lane][5:4]); d=int'(counts[lane][7:6]);
                expected[lane]={4'(a-b-c+d),4'(a+b-c-d),4'(a+c-b-d),4'(a+b+c+d-6)};
            end
            @(negedge clk);
            for (int lane=0; lane<8; lane++)
                if (coefficients[lane] !== expected[lane]) $fatal(1,"prefix lane %0d trial %0d",lane,trial);
            enable=0;
            foreach(counts[lane]) counts[lane]=~counts[lane];
            @(negedge clk);
            for (int lane=0; lane<8; lane++)
                if (coefficients[lane] !== expected[lane]) $fatal(1,"prefix register did not hold");
        end
        $display("PREFIX PAIR8: 2048/2048 inputs and hold checks PASSED");
        $finish;
    end
endmodule
