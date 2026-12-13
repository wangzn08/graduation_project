`timescale 1ns/1ps
module tb_gf_rom_phase;
    logic clk=0;
    logic [7:0] a,b;
    wire [7:0] p;
    always #4 clk=~clk;
    gf256_mul_rom_phase dut(.*);
    function automatic [7:0] reference_product(input logic [7:0] x,y);
        logic [14:0] raw;
        raw=0;
        for(int bitpos=0;bitpos<8;bitpos++) if(y[bitpos]) raw^=15'(x)<<bitpos;
        for(int bitpos=14;bitpos>=8;bitpos--) if(raw[bitpos]) raw^=15'h11d<<(bitpos-8);
        return raw[7:0];
    endfunction
    initial begin
        @(posedge clk); #1;
        for(int x=0;x<256;x++) for(int y=0;y<256;y++) begin
            a=8'(x); b=8'(y);
            @(posedge clk); #1;
            if(p!==reference_product(8'(x),8'(y))) $fatal(1,"Phase ROM multiply mismatch x=%d y=%d",x,y);
        end
        $display("GF ROM PHASE: 65536 products PASSED; unchanged positive-edge latency");
        $finish;
    end
endmodule
