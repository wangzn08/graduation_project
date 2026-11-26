// Independent bounded RS(46,16) experiment. Not a production C-compatible replacement.
module hqc_rs_aligned #(
    parameter MATRIX_FILE="",METADATA_FILE="",POLYNOMIAL_FILE="",OUTPUT_METADATA_FILE="",
    parameter bit PIPELINED_DIVISION=1
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    ,parameter bit SHARE_PREFIX_ROM=0
`endif
) (
    input logic clk,rst_n,start,
    input logic [7:0] in_symbol,
    input logic in_valid,
    output wire in_ready,busy,
    output wire [127:0] message,
    output wire out_valid,
    input logic out_ready,
    output wire uncorrectable,done
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    ,input wire [31:0] shared_prefix_address,
    input wire shared_prefix_enable,shared_prefix_real,
    output wire [63:0] shared_prefix_coefficient
`endif
);
    logic active_q,recover_phase_q;
    wire initialize=start && !active_q;
    wire front_done,front_busy,recover_ready;
    wire coefficient_read,coefficient_ready,coefficient_valid,winner_row;
    wire [4:0] coefficient_address,anchor_base,queue_count;
    wire [31:0] coefficient_data,anchor_data;
    wire anchor_read,anchor_ready,anchor_valid;
    wire [31:0] front_a,front_b,recover_a,recover_b,products;
    wire [7:0] front_inverse_a,recover_inverse_a,inverse_value;
`ifdef HQC_DECODE_ROOT_GRID
    wire [127:0] root_grid_h, root_grid_received;
`endif
    wire [31:0] operand_a=recover_a | front_a;
    wire [31:0] operand_b=recover_b | front_b;
    assign busy=active_q;
    for(genvar lane=0;lane<4;lane++) begin : g_shared_product
        gf256_mul_rom_pair u_mul(.clk,.a(operand_a[8*lane +:8]),.b(operand_b[8*lane +:8]),.p(products[8*lane +:8]));
    end
    gf256_inv u_shared_inverse(.a(recover_phase_q ? recover_inverse_a : front_inverse_a),.inv(inverse_value));
    hqc_wb_front_aligned #(.MATRIX_FILE(MATRIX_FILE),.METADATA_FILE(METADATA_FILE),.EXTERNAL_ARITH(1)) u_front(
        .clk,.rst_n,.start(initialize),.in_symbol,.in_valid,.in_ready,.busy(front_busy),.done(front_done),
        .coefficient_read,.coefficient_address,.coefficient_ready,.coefficient_valid,.coefficient_data,.winner_row,
        .anchor_read,.anchor_base,.anchor_ready,.anchor_valid,.anchor_data,.queued_symbols(queue_count),
        .shared_mul_a(front_a),.shared_mul_b(front_b),.shared_mul_product(products),
        .shared_inverse_a(front_inverse_a),.shared_inverse_value(inverse_value)
`ifdef HQC_DECODE_ROOT_GRID
        ,.root_grid_h,.root_grid_received
`endif
    );
`ifdef HQC_DECODE_ROOT_GRID
    assign anchor_read=0;
    assign anchor_base=0;
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    assign shared_prefix_coefficient=0;
`endif
    logic root_done_q;
    always_ff @(posedge clk) root_done_q<=rst_n && out_valid && out_ready;
    assign done=root_done_q;
    assign coefficient_address[4]=0;
    hqc_wb_recover_root_grid #(
`ifdef HQC_DECODE_ROOT_GRID_LIVE
        .LIVE_INPUTS(1'b1),
`endif
        .PAIR_FILE("../reports/thesis_v51/root_grid_vectors/root_grid_pairs.mem"),
        .QUAD_FILE("../reports/thesis_v51/root_grid_vectors/root_grid_quads.mem")
    ) u_recover(
        .clk,.rst_n,.start(front_done),.anchor_values(root_grid_h),.received_symbols(root_grid_received),
        .ready(recover_ready),.coefficient_read,.coefficient_address(coefficient_address[3:0]),
        .coefficient_valid,.coefficient_data(winner_row ? coefficient_data[31:16] : coefficient_data[15:0]),
        .mul_a(recover_a),.mul_b(recover_b),.mul_product(products),.inverse_a(recover_inverse_a),
        .inverse_value,.message,.out_valid,.out_ready,.uncorrectable
    );
`else
`ifdef HQC_DIRECT_RECOVERY
    hqc_wb_recover_scheduled #(.POLYNOMIAL_FILE(POLYNOMIAL_FILE),.OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE)
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
        ,.SHARE_PREFIX_ROM(SHARE_PREFIX_ROM)
`endif
    ) u_recover(
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
        .shared_prefix_address,.shared_prefix_enable,.shared_prefix_real,.shared_prefix_coefficient,
        .recover_owner(recover_phase_q),
`endif
`else
    hqc_wb_recover #(.POLYNOMIAL_FILE(POLYNOMIAL_FILE),.OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE),
        .PIPELINED_DIVISION(PIPELINED_DIVISION)) u_recover(
`endif
        .clk,.rst_n,.init(initialize),.start(front_done),.winner_row,
        .coefficient_read,.coefficient_address,.coefficient_ready,.coefficient_valid,.coefficient_data,
        .anchor_read,.anchor_base,.anchor_ready,.anchor_valid,.anchor_data,
        .mul_a(recover_a),.mul_b(recover_b),.mul_product(products),
        .inverse_a(recover_inverse_a),.inverse_value,.message,.out_valid,.out_ready,.uncorrectable,.done,.ready(recover_ready));
`endif
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin active_q<=0; recover_phase_q<=0; end
        else begin
            if(initialize) begin active_q<=1; recover_phase_q<=0; end
            if(front_done) recover_phase_q<=1;
            if(out_valid && out_ready) active_q<=0;
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && active_q) begin
        if(recover_phase_q) assert(front_a==0 && front_b==0) else $fatal(1,"GF frontend owner not quiet");
        else assert(recover_a==0 && recover_b==0) else $fatal(1,"GF recovery owner not quiet");
    end
    always @(posedge clk) if(rst_n && front_done)
        assert(recover_ready) else $fatal(1,"recovery not initialized");
`endif
endmodule
