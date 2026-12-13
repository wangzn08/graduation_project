`timescale 1ns/1ps
// Exhaustive linear-map check against the independent carryless multiplier.
module tb_rs_const_matrix;
    logic clk = 0; always #5 clk = ~clk;
    logic [7:0] a, b, matrix;
    wire [7:0] product;
    gf256_mul reference_mul (.a, .b, .p(product));
    hqc_rs_fast #(.CONST_NETWORK(1)) dut (
        .clk, .rst_n(1'b0), .start(1'b0), .decode(1'b0),
        .in_word(128'b0), .in_keep(16'b0), .in_valid(1'b0), .in_last(1'b0),
        .out_ready(1'b0), .in_ready(), .out_word(), .out_keep(), .out_valid(),
        .out_last(), .uncorrectable(), .busy(), .done());
    initial begin
        for (int coefficient = 0; coefficient < 256; coefficient++) begin
            b = coefficient;
            for (int operand = 0; operand < 256; operand++) begin
                a = operand;
                #1;
                for (int bit_id = 0; bit_id < 8; bit_id++)
                    matrix[bit_id] = ^(a & dut.coefficient_mask(b, bit_id));
                if (matrix !== product)
                    $fatal(1, "GF constant matrix mismatch a=%02x b=%02x", a, b);
            end
        end
        $display("RS CONSTANT MATRIX: 65536/65536 PASSED");
        $finish;
    end
endmodule
