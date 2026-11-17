// Independent complete bounded Gao RS control, exactly four shared products.
module hqc_rs_gao #(
    parameter MATRIX_FILE="",MODULUS_FILE="",OUTPUT_METADATA_FILE=""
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
    typedef enum logic [3:0] {IDLE,INTERPOLATE,START_EEA,COPY_INTERP,WAIT_EEA,
        START_RECOVERY,COPY_EEA,WAIT_RECOVERY} state_t;
    state_t state;
    logic [3:0] copy_address_q,copy_tag_q;
    logic [5:0] input_count_q;
    wire interp_ready,interp_busy,interp_done,interp_valid;
    wire eea_ready,eea_busy,eea_done,eea_valid;
    wire recover_ready,recover_busy,recover_done;
    wire [31:0] interp_data,eea_data;
    wire [31:0] interp_a,interp_b,eea_a,eea_b,recover_a,recover_b,products;
    wire [7:0] eea_inverse_a,recover_inverse_a,inverse_value;
    wire [31:0] operand_a=state==INTERPOLATE ? interp_a :
        ((state==START_EEA || state==COPY_INTERP || state==WAIT_EEA) ? eea_a : recover_a);
    wire [31:0] operand_b=state==INTERPOLATE ? interp_b :
        ((state==START_EEA || state==COPY_INTERP || state==WAIT_EEA) ? eea_b : recover_b);
    assign in_ready=state==INTERPOLATE && input_count_q<46 && interp_ready;
    assign busy=state!=IDLE;
    assign done=recover_done;
    for(genvar lane=0;lane<4;lane++) begin : g_shared
        gf256_mul u_mul(.a(operand_a[8*lane +:8]),.b(operand_b[8*lane +:8]),.p(products[8*lane +:8]));
    end
    gf256_inv u_inverse(.a(state==WAIT_EEA ? eea_inverse_a : recover_inverse_a),.inv(inverse_value));
    hqc_gao_interpolate #(.MATRIX_FILE(MATRIX_FILE),.EXTERNAL_ARITH(1)) u_interp(
        .clk,.rst_n,.start(state==IDLE && start),.in_symbol,
        .in_valid(in_valid && state==INTERPOLATE && input_count_q<46),.in_ready(interp_ready),
        .busy(interp_busy),.done(interp_done),.peek(state==COPY_INTERP),.peek_address(copy_address_q),
        .peek_valid(interp_valid),.peek_data(interp_data),.mul_a(interp_a),.mul_b(interp_b),.mul_product(products));
    hqc_gao_eea #(.MODULUS_FILE(MODULUS_FILE),.EXTERNAL_ARITH(1)) u_eea(
        .clk,.rst_n,.start(state==START_EEA),.load_valid(interp_valid),.load_address(copy_tag_q),.load_data(interp_data),
        .load_ready(eea_ready),.busy(eea_busy),.done(eea_done),.peek(state==COPY_EEA),.peek_address(copy_address_q),
        .peek_valid(eea_valid),.peek_data(eea_data),.mul_a(eea_a),.mul_b(eea_b),.mul_product(products),
        .inverse_a(eea_inverse_a),.inverse_value);
    hqc_gao_recover #(.OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE)) u_recover(
        .clk,.rst_n,.start(state==START_RECOVERY),.load_valid(eea_valid),.load_address(copy_tag_q),.load_data(eea_data),
        .load_ready(recover_ready),.busy(recover_busy),.mul_a(recover_a),.mul_b(recover_b),.mul_product(products),
        .inverse_a(recover_inverse_a),.inverse_value,.message,.out_valid,.out_ready,.uncorrectable,.done(recover_done));
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin state<=IDLE; input_count_q<=0; copy_address_q<=0; copy_tag_q<=0; end
        else begin
            if(in_valid && in_ready) input_count_q<=input_count_q+1'b1;
            if(state==COPY_INTERP || state==COPY_EEA) copy_tag_q<=copy_address_q;
            case(state)
                IDLE: if(start) begin state<=INTERPOLATE; input_count_q<=0; end
                INTERPOLATE: if(interp_done) state<=START_EEA;
                START_EEA: begin copy_address_q<=0; state<=COPY_INTERP; end
                COPY_INTERP: if(copy_address_q==15) state<=WAIT_EEA; else copy_address_q<=copy_address_q+1'b1;
                WAIT_EEA: if(eea_done) state<=START_RECOVERY;
                START_RECOVERY: begin copy_address_q<=0; state<=COPY_EEA; end
                COPY_EEA: if(copy_address_q==15) state<=WAIT_RECOVERY; else copy_address_q<=copy_address_q+1'b1;
                WAIT_RECOVERY: if(out_valid && out_ready) state<=IDLE;
                default: state<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n) begin
        if(interp_valid) assert(eea_ready) else $fatal(1,"Gao interpolation handoff");
        if(eea_valid) assert(recover_ready) else $fatal(1,"Gao recovery handoff");
    end
`endif
endmodule
