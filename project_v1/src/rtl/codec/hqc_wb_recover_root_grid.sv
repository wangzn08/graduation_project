// Fixed-calendar bounded recovery, in the decoder's internal 0x11d field.
module hqc_wb_recover_root_grid #(
    parameter PAIR_FILE="", parameter QUAD_FILE="",
    parameter bit LIVE_INPUTS=0
) (
    input logic clk, rst_n, start,
    input logic [127:0] anchor_values, received_symbols,
    output wire ready,
    output wire coefficient_read,
    output wire [3:0] coefficient_address,
    input logic coefficient_valid,
    input logic [15:0] coefficient_data,
    output logic [31:0] mul_a, mul_b,
    input logic [31:0] mul_product,
    output wire [7:0] inverse_a,
    input logic [7:0] inverse_value,
    output wire out_valid,
    input logic out_ready,
    output wire [127:0] message,
    output wire uncorrectable
);
    typedef enum logic [2:0] {IDLE, LOAD, HORNER, MERGE, DRAIN, CORRECT, OUTPUT_WORD} state_t;
    state_t state_q;
    logic [4:0] request_q, response_q, pair_q;
    logic [2:0] step_q;
    logic [1:0] row_q;
    logic [7:0] e[0:15], odd_u[0:6];
    logic [7:0] accum[0:3], u[0:3][0:3];
    logic [7:0] active_u[0:3], active_inverse[0:3], active_h[0:3];
    logic [7:0] inverse_cache[0:15], pending_odd[0:1];
    logic [3:0] inverse_index_q, e_degree_q, u_degree_q;
    logic [1:0] inverse_left_q;
    logic e_nonzero_q, u_nonzero_q, singular_q;
    logic [5:0] roots_q;
    logic [15:0] root_mask_q;
    wire [127:0] h_data, received_data;
    logic [127:0] result_q;
    logic [31:0] pairs[0:22], pair_data_q;
    logic [95:0] quads[0:3], quad_data_q;
    initial begin
        $readmemh(PAIR_FILE,pairs);
        $readmemh(QUAD_FILE,quads);
    end

    assign ready=state_q==IDLE;
    assign coefficient_read=state_q==LOAD && request_q<16;
    assign coefficient_address=request_q[3:0];
    assign inverse_a=pending_odd[inverse_index_q[0]];
    assign out_valid=state_q==OUTPUT_WORD;
    assign uncorrectable=!e_nonzero_q || (u_nonzero_q && u_degree_q>=e_degree_q) ||
                         roots_q!={2'b0,e_degree_q} || singular_q;
    assign message=uncorrectable ? 128'b0 : result_q;
    if (LIVE_INPUTS) begin : g_live
        assign h_data=anchor_values;
        assign received_data=received_symbols;
    end else begin : g_capture
        logic [127:0] h_q, received_q;
        always_ff @(posedge clk) if (rst_n && state_q==IDLE && start) begin
            h_q<=anchor_values;
            received_q<=received_symbols;
        end
        assign h_data=h_q;
        assign received_data=received_q;
    end
`ifndef SYNTHESIS
    if (LIVE_INPUTS) begin : g_check_live
        logic [255:0] snapshot_q;
        always @(posedge clk) if (rst_n) begin
            if (state_q==IDLE && start) snapshot_q<={anchor_values,received_symbols};
            if (state_q!=IDLE)
                assert ({anchor_values,received_symbols} === snapshot_q)
                    else $fatal(1,"Root-grid input changed during recovery");
        end
    end
`endif
    wire [1:0] merge_row=pair_q[2:1];
    wire [1:0] merge_bank={pair_q[0],1'b0};
    wire [2:0] merge_coefficient=3'd5-pair_q[4:3];
    wire [7:0] root0=accum[0]^mul_product[7:0];
    wire [7:0] root1=accum[2]^mul_product[15:8];
    wire last_drain=step_q==(row_q==3 ? 3'd3 : 3'd2);
    wire [1:0] next_row=row_q+1'b1;

    always_comb begin
        mul_a='0;
        mul_b='0;
        for (int lane=0; lane<4; lane++) begin
            case (state_q)
                HORNER: begin
                    mul_a[8*lane+:8]=step_q==0 ? e[14+(lane%2)] : accum[lane];
                    mul_b[8*lane+:8]=pair_data_q[16*(lane/2)+8+:8];
                end
                MERGE: if (lane<2) begin
                    mul_a[8*lane+:8]=accum[2*lane+1];
                    mul_b[8*lane+:8]=pair_data_q[16*lane+:8];
                end else begin
                    mul_a[8*lane+:8]=pair_q<8 ? odd_u[6] : u[(merge_bank+lane-2)&3][merge_row];
                    mul_b[8*lane+:8]=quad_data_q[24*((merge_bank+lane-2)&3)+16+:8];
                end
                DRAIN: begin
                    mul_a[8*lane+:8]=active_u[lane];
                    mul_b[8*lane+:8]=quad_data_q[24*lane+16+:8];
                end
                CORRECT: case (step_q)
                    0: begin
                        mul_a[8*lane+:8]=active_u[lane];
                        mul_b[8*lane+:8]=active_inverse[lane];
                    end
                    1: begin
                        mul_a[8*lane+:8]=active_u[lane];
                        mul_b[8*lane+:8]=quad_data_q[24*lane+8+:8];
                    end
                    default: begin
                        mul_a[8*lane+:8]=active_h[lane];
                        mul_b[8*lane+:8]=quad_data_q[24*lane+:8];
                    end
                endcase
                default: ;
            endcase
        end
    end

    always_ff @(posedge clk) begin
        if (state_q==LOAD && coefficient_valid && response_q==15)
            pair_data_q<=pairs[0];
        else if (state_q==MERGE && pair_q<22)
            pair_data_q<=pairs[pair_q+1'b1];
        if (state_q==HORNER && step_q==6)
            quad_data_q<=quads[merge_row];
        else if (state_q==MERGE && pair_q==22)
            quad_data_q<=quads[0];
        else if ((state_q==DRAIN && last_drain) || (state_q==CORRECT && step_q==2))
            quad_data_q<=quads[2'(row_q+1'b1)];
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state_q<=IDLE;
            inverse_left_q<=0;
        end else begin
            if (inverse_left_q!=0) begin
                inverse_cache[inverse_index_q]<=inverse_value;
                inverse_index_q<=inverse_index_q+1'b1;
                inverse_left_q<=inverse_left_q-1'b1;
            end
            case (state_q)
                IDLE: if (start) begin
                    request_q<=0; response_q<=0; pair_q<=0; step_q<=0; row_q<=0;
                    roots_q<=0; inverse_index_q<=0; singular_q<=0;
                    e_nonzero_q<=0; u_nonzero_q<=0; e_degree_q<=0; u_degree_q<=0;
                    state_q<=LOAD;
                end
                LOAD: begin
                    if (coefficient_read) request_q<=request_q+1'b1;
                    if (coefficient_valid) begin
                        e[response_q[3:0]]<=coefficient_data[15:8];
                        if (response_q[0] && response_q<14)
                            odd_u[response_q[3:1]]<=coefficient_data[7:0];
                        if (|coefficient_data[15:8]) begin
                            e_nonzero_q<=1; e_degree_q<=response_q[3:0];
                        end
                        if (|coefficient_data[7:0]) begin
                            u_nonzero_q<=1; u_degree_q<=response_q[3:0];
                        end
                        response_q<=response_q+1'b1;
                        if (response_q==15) state_q<=HORNER;
                    end
                end
                HORNER: begin
                    for (int lane=0; lane<4; lane++)
                        accum[lane]<=mul_product[8*lane+:8]^e[12-2*int'(step_q)+(lane%2)];
                    if (step_q==6) state_q<=MERGE;
                    else step_q<=step_q+1'b1;
                end
                MERGE: begin
                    roots_q<=roots_q+6'(root0==0)+6'(root1==0);
                    for (int lane=0; lane<4; lane++)
                        if ((lane/2)==int'(pair_q[0]))
                            u[lane][merge_row]<=mul_product[16+8*(lane%2)+:8]^odd_u[merge_coefficient];
                    if (pair_q>=15) begin
                        root_mask_q[2*(int'(pair_q)-15)+:2]<={root1==0,root0==0};
                        singular_q<=singular_q || (root0==0 && accum[1]==0) || (root1==0 && accum[3]==0);
                        pending_odd[0]<=accum[1]; pending_odd[1]<=accum[3];
                        inverse_left_q<=2;
                    end
                    step_q<=0;
                    pair_q<=pair_q+1'b1;
                    state_q<=pair_q==22 ? DRAIN : HORNER;
                    if (pair_q==22)
                        for (int lane=0; lane<4; lane++) active_u[lane]<=u[lane][0];
                end
                DRAIN: begin
                    for (int lane=0; lane<4; lane++) begin
                        logic [7:0] advanced;
                        advanced=active_u[lane];
                        if (step_q<3 || lane>=2)
                            advanced=mul_product[8*lane+:8]^
                                odd_u[(row_q==3 && lane>=2 ? 3 : 2)-int'(step_q)];
                        if (last_drain) begin
                            u[lane][row_q]<=advanced;
                            active_u[lane]<=u[lane][next_row];
                        end else active_u[lane]<=advanced;
                        if (last_drain && row_q==3) active_inverse[lane]<=inverse_cache[lane];
                    end
                    if (last_drain) begin
                        step_q<=0; row_q<=row_q+1'b1;
                        if (row_q==3) state_q<=CORRECT;
                    end else step_q<=step_q+1'b1;
                end
                CORRECT: begin
                    for (int lane=0; lane<4; lane++) begin
                        if (step_q<2) active_u[lane]<=mul_product[8*lane+:8];
                        if (step_q==1) active_h[lane]<=h_data[32*row_q+8*lane+:8];
                        if (step_q==2) begin
                            result_q[32*row_q+8*lane+:8]<=root_mask_q[4*row_q+lane] ?
                                mul_product[8*lane+:8]^active_u[lane] : received_data[32*row_q+8*lane+:8];
                            active_u[lane]<=u[lane][next_row];
                            active_inverse[lane]<=inverse_cache[4*next_row+lane];
                        end
                    end
                    if (step_q==2) begin
                        row_q<=row_q+1'b1;
                        if (row_q==3) state_q<=OUTPUT_WORD;
                    end
                    step_q<=step_q==2 ? 0 : step_q+1'b1;
                end
                OUTPUT_WORD: if (out_ready) state_q<=IDLE;
                default: state_q<=IDLE;
            endcase
        end
    end
endmodule
