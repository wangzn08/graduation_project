`timescale 1ns/1ps
module tb_addsub9;
    logic [8:0] a,b;
    wire [8:0] sum,difference;
    hqc_addsub9 dut(.*);
    initial begin
        for(int x=0;x<512;x++) for(int y=0;y<512;y++) begin
            a=9'(x); b=9'(y); #1;
            if(sum!==9'(x+y) || difference!==9'(x-y))
                $fatal(1,"carry pair mismatch a=%d b=%d sum=%d diff=%d",x,y,sum,difference);
        end
        $display("ADDSUB9 UNISIM: 262144 operand pairs PASSED");
        $finish;
    end
endmodule
