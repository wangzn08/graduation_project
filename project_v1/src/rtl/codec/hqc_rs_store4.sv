// Independent bounded RS(46,16) experiment. Not a production C-compatible replacement.
module hqc_rs_store4 #(
    parameter MATRIX_FILE="",METADATA_FILE="",POLYNOMIAL_FILE="",OUTPUT_METADATA_FILE="",
    parameter bit PIPELINED_DIVISION=1
) (
    input logic clk,rst_n,start,
    input logic [7:0] in_symbol,
    input logic in_valid,
    output wire in_ready,busy,
    output wire [127:0] message,
    output wire out_valid,
    input logic out_ready,
    output wire uncorrectable,done
);
    logic active_q,recover_phase_q;
    wire initialize=start && !active_q;
    wire [1:0] basis_re,basis_we;
    wire [4:0] basis_ra[0:1],basis_wa;
    wire [15:0] basis_rd[0:1],basis_wd[0:1];
    wire [4:0] basis_bound[0:1];
    wire [3:0] recover_re[0:1],recover_ra[0:1][0:3],recover_we,recover_wa[0:3];
    wire [7:0] recover_wd;
    wire [15:0] recover_rd[0:1][0:3];
    hqc_rs_coeff_store4 u_coefficients(.clk,.rst_n,.recovery(recover_phase_q && !initialize),
        .basis_re,.basis_we,.basis_ra,.basis_wa,.basis_wd,.basis_rd,
        .recover_re,.recover_ra,.recover_we,.recover_wa,.recover_wd,.recover_rd);
    wire front_done,front_busy,recover_ready;
    wire coefficient_read,coefficient_ready,coefficient_valid,winner_row;
    wire [4:0] coefficient_address,anchor_base,queue_count;
    wire [31:0] coefficient_data,anchor_data;
    wire anchor_read,anchor_ready,anchor_valid;
    wire [31:0] front_a,front_b,recover_a,recover_b,products;
    wire [7:0] front_inverse_a,recover_inverse_a,inverse_value;
    wire [31:0] operand_a=recover_phase_q ? recover_a : front_a;
    wire [31:0] operand_b=recover_phase_q ? recover_b : front_b;
    assign busy=active_q;
    for(genvar lane=0;lane<4;lane++) begin : g_shared_product
        gf256_mul u_mul(.a(operand_a[8*lane +:8]),.b(operand_b[8*lane +:8]),.p(products[8*lane +:8]));
    end
    gf256_inv u_shared_inverse(.a(recover_phase_q ? recover_inverse_a : front_inverse_a),.inv(inverse_value));
    hqc_wb_front_store4 #(.MATRIX_FILE(MATRIX_FILE),.METADATA_FILE(METADATA_FILE),.EXTERNAL_ARITH(1)) u_front(
        .rf_re(basis_re),.rf_we(basis_we),.rf_ra(basis_ra),.rf_wa(basis_wa),.rf_wd(basis_wd),.rf_rd(basis_rd),.rf_bound(basis_bound),
        .clk,.rst_n,.start(initialize),.in_symbol,.in_valid,.in_ready,.busy(front_busy),.done(front_done),
        .coefficient_read,.coefficient_address,.coefficient_ready,.coefficient_valid,.coefficient_data,.winner_row,
        .anchor_read,.anchor_base,.anchor_ready,.anchor_valid,.anchor_data,.queued_symbols(queue_count),
        .shared_mul_a(front_a),.shared_mul_b(front_b),.shared_mul_product(products),
        .shared_inverse_a(front_inverse_a),.shared_inverse_value(inverse_value));
    hqc_wb_recover_store4 #(.POLYNOMIAL_FILE(POLYNOMIAL_FILE),.OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE)) u_recover(
        .rf_re(recover_re),.rf_ra(recover_ra),.rf_we(recover_we),.rf_wa(recover_wa),.rf_wd(recover_wd),.rf_rd(recover_rd),.row_bound(basis_bound[winner_row]),
        .clk,.rst_n,.init(initialize),.start(front_done),.winner_row,
        .coefficient_read,.coefficient_address,.coefficient_ready,.coefficient_valid,.coefficient_data,
        .anchor_read,.anchor_base,.anchor_ready,.anchor_valid,.anchor_data,
        .mul_a(recover_a),.mul_b(recover_b),.mul_product(products),
        .inverse_a(recover_inverse_a),.inverse_value,.message,.out_valid,.out_ready,.uncorrectable,.done,.ready(recover_ready));
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin active_q<=0; recover_phase_q<=0; end
        else begin
            if(initialize) begin active_q<=1; recover_phase_q<=0; end
            if(front_done) recover_phase_q<=1;
            if(out_valid && out_ready) active_q<=0;
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && front_done)
        assert(recover_ready) else $fatal(1,"recovery not initialized");
`endif
endmodule
