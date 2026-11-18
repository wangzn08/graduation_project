// Preserve the falling-edge product contract without BRAM clock-to-out.
module gf256_mul_rom_pair(input wire clk,input wire [7:0] a,b,output logic [7:0] p);
    wire [7:0] product;
    gf256_mul u_product(.a,.b,.p(product));
    always_ff @(negedge clk) p<=product;
endmodule
