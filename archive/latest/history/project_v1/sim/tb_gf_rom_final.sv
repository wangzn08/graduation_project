`timescale 1ns/1ps
module tb_gf_rom_final;
    logic clk=0;
    logic [7:0] a,b;
    wire [7:0] p_phase,p_prescaled,p_pair,p_shared,p_split,inverse;
    always #4 clk=~clk;
    gf256_mul_rom_phase u_phase(.clk,.a,.b,.p(p_phase));
    gf256_mul_rom_prescaled u_prescaled(.clk,.a,.b,.p(p_prescaled));
    gf256_mul_rom_pair u_pair(.clk,.a,.b,.p(p_pair));
    gf256_mul_rom_pair #(.SHARED_NIBBLE(1)) u_shared(.clk,.a,.b,.p(p_shared));
    gf256_mul_rom_pair #(.SPLIT_MSB(1)) u_split(.clk,.a,.b,.p(p_split));
    gf256_inv u_inverse(.a,.inv(inverse));
    function automatic [7:0] reference_product(input logic [7:0] x,y);
        logic [14:0] raw;
        raw=0;
        for(int i=0;i<8;i++) if(y[i]) raw^=15'(x)<<i;
        for(int i=14;i>=8;i--) if(raw[i]) raw^=15'h11d<<(i-8);
        return raw[7:0];
    endfunction
    initial begin
        logic [7:0] expected;
        @(posedge clk); #1;
        for(int x=0;x<256;x++) for(int y=0;y<256;y++) begin
            a=8'(x); b=8'(y); expected=reference_product(8'(x),8'(y));
            @(negedge clk); #1;
            if(p_shared!==expected)
                $fatal(1,"Shared GF ROM mismatch at falling edge a=%d b=%d",x,y);
            if(p_split!==expected)
                $fatal(1,"Split-MSB GF ROM mismatch at falling edge a=%d b=%d",x,y);
            @(posedge clk); #1;
            if(p_phase!==expected || p_prescaled!==expected || p_pair!==expected)
                $fatal(1,"GF ROM mismatch a=%d b=%d phase=%h prescaled=%h pair=%h",x,y,p_phase,p_prescaled,p_pair);
            if(y==0 && (x==0 ? inverse!==0:reference_product(a,inverse)!==1))
                $fatal(1,"GF inverse mismatch");
        end
        $display("GF ROM FINAL: 65536 products x 5 variants and 256 inverses PASSED");
        $finish;
    end
endmodule
