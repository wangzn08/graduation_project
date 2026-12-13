module hqc_root_grid_ooc (
    input wire clk, rst_n, start, out_ready,
    input wire [127:0] anchor_values, received_symbols,
    output wire ready, coefficient_read,
    output wire [3:0] coefficient_address,
    input wire coefficient_valid,
    input wire [15:0] coefficient_data,
    output wire out_valid, uncorrectable,
    output wire [127:0] message
);
    wire [31:0] a,b,p;
    wire [7:0] ia,iv;
    for (genvar lane=0; lane<4; lane++) begin : g_product
        gf256_mul_rom_pair gf(.clk,.a(a[8*lane+:8]),.b(b[8*lane+:8]),.p(p[8*lane+:8]));
    end
    gf256_inv inv(.a(ia),.inv(iv));
    hqc_wb_recover_root_grid #(.PAIR_FILE("root_grid_pairs.mem"),.QUAD_FILE("root_grid_quads.mem")) dut(
        .clk,.rst_n,.start,.anchor_values,.received_symbols,.ready,.coefficient_read,.coefficient_address,
        .coefficient_valid,.coefficient_data,.mul_a(a),.mul_b(b),.mul_product(p),.inverse_a(ia),
        .inverse_value(iv),.out_valid,.out_ready,.message,.uncorrectable
    );
endmodule
