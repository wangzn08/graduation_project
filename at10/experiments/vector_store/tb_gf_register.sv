// 作用：逐个检查 RS 内部 GF(256) 的每对操作数及其下降沿采样语义。
// 迭代：AT10 寄存乘法输入，下降沿之间扰动操作数检查输出保持。
`timescale 1ns/1ps
module tb_gf_register;
    bit clk;
    logic [7:0] a, b;
    wire [7:0] product;
    gf256_mul_rom_pair dut(.clk, .a, .b, .p(product));

    function automatic logic [7:0] multiply(input logic [7:0] x,y);
        logic [7:0] z;
        z = 0;
        repeat (8) begin
            if (y[0]) z ^= x;
            x = (x << 1) ^ (x[7] ? 8'h1d : 8'h00);
            y >>= 1;
        end
        return z;
    endfunction

    initial begin
        logic [7:0] expected;
        for (int pair=0; pair<65536; pair++) begin
            {a,b}=pair[15:0];
            expected=multiply(a,b);
            #1 clk=1;
            #1 clk=0;
            #1;
            if (product!==expected) $fatal(1,"product mismatch %h %h",a,b);
            a=~a; b=~b;
            #1;
            if (product!==expected) $fatal(1,"operands changed the registered result");
        end
        $display("GF REGISTER PASS pairs=65536");
        $finish;
    end
endmodule
