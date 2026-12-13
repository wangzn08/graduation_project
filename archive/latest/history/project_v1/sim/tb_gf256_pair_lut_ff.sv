`timescale 1ns/1ps
module tb_gf256_pair_lut_ff;
    logic clk=0;
    always #4 clk=~clk;
    logic [7:0] a=0,b=0;
    wire [7:0] p;
    gf256_mul_rom_pair dut(.*);
    function automatic [7:0] reference_product(input [7:0] x,y);
        logic [7:0] v,r;
        v=x; r=0;
        for(integer k=0;k<8;k=k+1) begin
            if(y[k]) r=r^v;
            v={v[6:0],1'b0}^(v[7] ? 8'h1d : 8'h00);
        end
        return r;
    endfunction
    initial begin
        for(integer pair=0;pair<65536;pair=pair+1) begin
            @(posedge clk);
            a=8'(pair>>8); b=8'(pair);
`ifndef HQC_DECODE_GF_FULL_CYCLE
            @(negedge clk);
`endif
            #0.2;
            assert(p===reference_product(a,b))
                else $fatal(1,"GF product mismatch a=%h b=%h p=%h",a,b,p);
        end
`ifdef HQC_DECODE_GF_FULL_CYCLE
        $display("SIM RESULT: 65536 GF combinational products PASSED");
`else
        $display("SIM RESULT: 65536 GF falling-edge products PASSED");
`endif
        $finish;
    end
endmodule
