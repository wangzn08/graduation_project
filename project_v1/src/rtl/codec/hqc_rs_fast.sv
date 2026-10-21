module hqc_rs_fast #(
    parameter int GF_LANES = 2,
`ifdef HQC_RS_CONST
    parameter bit CONST_NETWORK = 1
`else
    parameter bit CONST_NETWORK = 0
`endif
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  logic         decode,
    input  logic [127:0] in_word,
    input  logic [15:0]  in_keep,
    input  logic         in_valid,
    input  logic         in_last,
    output logic         in_ready,
    output logic [127:0] out_word,
    output logic [15:0]  out_keep,
    output logic         out_valid,
    output logic         out_last,
    input  logic         out_ready,
    output logic         uncorrectable,
    output logic         busy,
    output logic         done
);
    localparam int N1 = 46;
    localparam int K = 16;
    localparam int T = 15;
    localparam int NSYND = 30;
    localparam int GF_GROUPS = (T + GF_LANES-1) / GF_LANES;
    localparam int GF_GROUP_W = GF_GROUPS > 1 ? $clog2(GF_GROUPS) : 1;

    localparam logic [7:0] RS_POLY [0:29] = '{
        8'd89,  8'd69,  8'd153, 8'd116, 8'd176, 8'd117, 8'd111, 8'd75,
        8'd73,  8'd233, 8'd242, 8'd233, 8'd65,  8'd210, 8'd21,  8'd139,
        8'd103, 8'd173, 8'd67,  8'd118, 8'd105, 8'd210, 8'd174, 8'd110,
        8'd74,  8'd69,  8'd228, 8'd82,  8'd255, 8'd181
    };
    localparam logic [7:0] ALPHA_POW [0:29] = '{
        8'h02, 8'h04, 8'h08, 8'h10, 8'h20, 8'h40, 8'h80, 8'h1d,
        8'h3a, 8'h74, 8'he8, 8'hcd, 8'h87, 8'h13, 8'h26, 8'h4c,
        8'h98, 8'h2d, 8'h5a, 8'hb4, 8'h75, 8'hea, 8'hc9, 8'h8f,
        8'h03, 8'h06, 8'h0c, 8'h18, 8'h30, 8'h60
    };
    localparam logic [7:0] ALPHA_INV_POW [0:14] = '{
        8'h8e, 8'h47, 8'had, 8'hd8, 8'h6c, 8'h36, 8'h1b, 8'h83,
        8'hcf, 8'he9, 8'hfa, 8'h7d, 8'hb0, 8'h58, 8'h2c
    };

    typedef enum logic [5:0] {
        RS_IDLE, RS_INPUT, RS_ENCODE, RS_ENCODE_PACK,
        RS_SYND_INIT, RS_SYNDROME,
        RS_BM_INIT, RS_BM_COEF, RS_BM_UPDATE,
        RS_BM_DISC_LOAD, RS_BM_DISC, RS_BM_DISC_STORE,
        RS_CHIEN_INIT, RS_CHIEN_EVAL, RS_CHIEN_REDUCE, RS_CHIEN_STORE,
        RS_Z_INIT, RS_Z_LOAD, RS_Z_STEP, RS_Z_STORE,
        RS_NUM_INIT, RS_NUM_LOAD, RS_NUM_STEP,
        RS_DEN_INIT, RS_DEN_FACTOR_LOAD, RS_DEN_FACTOR, RS_DEN_ACC,
        RS_MAG_INIT, RS_MAG_LOAD, RS_MAG_STEP, RS_MAG_STORE,
        RS_CORR_INIT, RS_CORR_LOAD, RS_CORR_STEP,
        RS_CHECK_INIT, RS_CHECK, RS_CHECK_REDUCE,
        RS_DECODE_PACK, RS_OUTPUT, RS_DONE
    } rs_state_e;

    (* fsm_encoding = "one_hot" *) rs_state_e state_q, state_d;
    logic [GF_GROUP_W-1:0] gf_group_q;
    logic gf_vector;
    wire gf_last = gf_group_q == 0;
    logic decode_q;
    logic [1:0] input_word_q;
    logic [1:0] output_word_q;
    logic [1:0] output_count_q;
    logic [4:0] enc_i_q;
    logic [5:0] symbol_i_q;
    logic [5:0] mu_q;
    logic [5:0] chien_pos_q;
    logic [4:0] root_count_q;
    logic [4:0] root_total_q;
    logic [4:0] z_i_q;
    logic [4:0] num_i_q;
    logic [4:0] den_k_q;
    logic [4:0] mag_i_q;
    logic [4:0] corr_i_q;

    logic [7:0] message_q [0:15];
    logic [7:0] parity_q [0:29];
    logic [7:0] codeword_q [0:45];
    logic [7:0] syndrome_q [0:29];
    logic [7:0] check_syndrome_q [0:29];
    logic [7:0] sigma_q [0:15];
    logic [7:0] x_sigma_q [0:15];
    logic [7:0] z_q [0:15];
    logic [7:0] x_power_q [0:15];
    logic [7:0] root_x_q [0:14];
    logic [7:0] beta_q [0:14];
    logic [5:0] root_pos_q [0:14];
    logic [7:0] numerator_q [0:14];
    logic [7:0] denominator_q [0:14];
    logic [7:0] factor_q [0:14];
    logic [7:0] magnitude_q [0:14];
    logic [7:0] reduce_product_q [0:14];
    logic [7:0] chien_advance_q [0:14];
    logic [7:0] bm_syndrome_q [0:14];
    logic [7:0] den_beta_q [0:14];
    logic [127:0] output_q [0:2];

    logic [15:0] pp_q;
    logic [5:0] degree_q, degree_p_q;
    logic [7:0] discrepancy_q, discrepancy_p_q, ratio_q;
    logic [7:0] bm_syndrome_base_q;
    logic [7:0] z_base_q, num_z_q;
    logic [4:0] z_target_q;
    logic [7:0] magnitude_num_q, magnitude_den_q;
    logic [7:0] magnitude_value_q;
    logic [5:0] corr_pos_q;
    logic [7:0] corr_value_q;
    logic [7:0] xneg_q, beta_pos_q;
    logic uncorrectable_q;
    logic check_final_nonzero;
    logic root_now_q;

    logic [7:0] const_a [0:29];
    logic [7:0] const_b [0:29];
    logic [7:0] const_p [0:29];
    logic [7:0] gen_a [0:14];
    logic [7:0] gen_b [0:14];
    logic [7:0] gen_p [0:14];
    logic [7:0] folded_a [0:GF_LANES-1];
    logic [7:0] folded_b [0:GF_LANES-1];
    wire [7:0] folded_p [0:GF_LANES-1];
    logic [7:0] inv_a, inv_p;
    logic [7:0] bm_disc_value;
    logic [7:0] chien_value;
    logic [7:0] z_value;
    logic root_now;
    logic [4:0] root_count_next;
    logic bm_degree_increase;
    logic [15:0] bm_x_degree;

    // Multiplication by a field constant is an 8x8 binary linear map. Build
    // each output XOR mask at elaboration, so no variable coefficient network
    // survives in the constant encoder/syndrome datapaths.
    function automatic logic [7:0] coefficient_mask(
        input logic [7:0] coefficient, input integer output_bit
    );
        logic [7:0] column;
        begin
            column = coefficient;
            for (int input_bit = 0; input_bit < 8; input_bit++) begin
                coefficient_mask[input_bit] = column[output_bit];
                column = {column[6:0], 1'b0} ^ (8'h1d & {8{column[7]}});
            end
        end
    endfunction
    wire [7:0] encode_operand = message_q[15-enc_i_q] ^ parity_q[29];

    genvar lane;
    generate
        for (lane = 0; lane < 30; lane++) begin : g_const_mul
            if (CONST_NETWORK) begin : g_linear
                wire [7:0] encode_product, syndrome_product;
                wire [7:0] syndrome_operand = state_q == RS_CHECK ?
                    check_syndrome_q[lane] : syndrome_q[lane];
                for (genvar output_bit = 0; output_bit < 8; output_bit++) begin : g_bit
                    localparam logic [7:0] ENCODE_MASK = coefficient_mask(RS_POLY[lane], output_bit);
                    localparam logic [7:0] SYNDROME_MASK = coefficient_mask(ALPHA_POW[lane], output_bit);
                    assign encode_product[output_bit] = ^(encode_operand & ENCODE_MASK);
                    assign syndrome_product[output_bit] = ^(syndrome_operand & SYNDROME_MASK);
                end
                assign const_p[lane] = state_q == RS_ENCODE ? encode_product :
                    ((state_q == RS_SYNDROME || state_q == RS_CHECK) ? syndrome_product : 8'b0);
            end else begin : g_variable
                gf256_mul u_mul (
                    .a(const_a[lane]), .b(const_b[lane]), .p(const_p[lane]));
            end
        end
        for (lane = 0; lane < GF_LANES; lane++) begin : g_general_mul
            gf256_mul u_mul (.a(folded_a[lane]), .b(folded_b[lane]), .p(folded_p[lane]));
        end
        for (lane = 0; lane < T; lane++) begin : g_general_results
            assign gen_p[lane] = folded_p[lane % GF_LANES];
        end
    endgenerate
    gf256_inv u_inv (.a(inv_a), .inv(inv_p));

    always_comb begin
        gf_vector = state_q == RS_BM_UPDATE || state_q == RS_BM_DISC ||
                    state_q == RS_CHIEN_EVAL || state_q == RS_CHIEN_REDUCE ||
                    state_q == RS_Z_STEP || state_q == RS_NUM_STEP ||
                    state_q == RS_DEN_FACTOR || state_q == RS_DEN_ACC;
        for (int unit_id = 0; unit_id < GF_LANES; unit_id++) begin
            folded_a[unit_id] = '0;
            folded_b[unit_id] = '0;
        end
        for (int coefficient = 0; coefficient < T; coefficient++) begin
            if ((gf_vector && coefficient/GF_LANES == gf_group_q) ||
                (!gf_vector && coefficient < GF_LANES)) begin
                folded_a[coefficient % GF_LANES] = gen_a[coefficient];
                folded_b[coefficient % GF_LANES] = gen_b[coefficient];
            end
        end
    end

    // Descending groups preserve old predecessor values in BM updates.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) gf_group_q <= GF_GROUP_W'(GF_GROUPS-1);
        else if (!gf_vector || gf_last) gf_group_q <= GF_GROUP_W'(GF_GROUPS-1);
        else gf_group_q <= gf_group_q - 1'b1;
    end

    always_comb begin
        for (int i = 0; i < 30; i++) begin
            const_a[i] = 8'd0;
            const_b[i] = 8'd0;
        end
        for (int i = 0; i < 15; i++) begin
            gen_a[i] = 8'd0;
            gen_b[i] = 8'd0;
        end
        inv_a = 8'd0;

        unique case (state_q)
            RS_ENCODE: begin
                for (int i = 0; i < 30; i++) begin
                    const_a[i] = message_q[15-enc_i_q] ^ parity_q[29];
                    const_b[i] = RS_POLY[i];
                end
            end
            RS_SYNDROME: begin
                for (int i = 0; i < 30; i++) begin
                    const_a[i] = syndrome_q[i];
                    const_b[i] = ALPHA_POW[i];
                end
            end
            RS_BM_COEF: begin
                inv_a = discrepancy_p_q;
                gen_a[0] = discrepancy_q;
                gen_b[0] = inv_p;
            end
            RS_BM_UPDATE: begin
                for (int i = 0; i < 15; i++) begin
                    gen_a[i] = ratio_q;
                    gen_b[i] = x_sigma_q[i+1];
                end
            end
            RS_BM_DISC: begin
                for (int i = 0; i < 15; i++) begin
                    if ((i + 1) <= mu_q) begin
                        gen_a[i] = sigma_q[i+1];
                        gen_b[i] = bm_syndrome_q[i];
                    end
                end
            end
            RS_CHIEN_EVAL: begin
                for (int i = 0; i < 15; i++) begin
                    gen_a[i] = sigma_q[i+1];
                    gen_b[i] = x_power_q[i+1];
                end
            end
            RS_CHIEN_REDUCE: begin
                for (int i = 0; i < 15; i++) begin
                    gen_a[i] = x_power_q[i+1];
                    gen_b[i] = ALPHA_INV_POW[i];
                end
            end
            RS_Z_STEP: begin
                for (int i = 0; i < 14; i++) begin
                    if ((i + 1) < z_i_q) begin
                        gen_a[i] = sigma_q[i+1];
                        gen_b[i] = bm_syndrome_q[i];
                    end
                end
            end
            RS_NUM_STEP: begin
                for (int i = 0; i < 15; i++) begin
                    gen_a[i] = numerator_q[i];
                    gen_b[i] = root_x_q[i];
                end
            end
            RS_DEN_FACTOR: begin
                for (int i = 0; i < 15; i++) begin
                    gen_a[i] = root_x_q[i];
                    gen_b[i] = den_beta_q[i];
                end
            end
            RS_DEN_ACC: begin
                for (int i = 0; i < 15; i++) begin
                    gen_a[i] = denominator_q[i];
                    gen_b[i] = factor_q[i];
                end
            end
            RS_MAG_STEP: begin
                inv_a = magnitude_den_q;
                gen_a[0] = magnitude_num_q;
                gen_b[0] = inv_p;
            end
            RS_CHECK: begin
                for (int i = 0; i < 30; i++) begin
                    const_a[i] = check_syndrome_q[i];
                    const_b[i] = ALPHA_POW[i];
                end
            end
            default: ;
        endcase
    end

    always_comb begin
        bm_disc_value = bm_syndrome_base_q;
        for (int i = 0; i < 15; i++)
            if ((i + 1) <= mu_q) bm_disc_value ^= reduce_product_q[i];

        chien_value = sigma_q[0];
        for (int i = 0; i < 15; i++) chien_value ^= reduce_product_q[i];

        z_value = z_base_q;
        for (int i = 0; i < 14; i++)
            if ((i + 1) < z_i_q) z_value ^= reduce_product_q[i];
    end

    assign root_now = (chien_value == 8'd0);
    assign root_count_next = root_count_q + root_now_q;
    assign bm_x_degree = mu_q - pp_q + degree_p_q;
    assign bm_degree_increase = (discrepancy_q != 8'd0) &&
                                (bm_x_degree > degree_q);
    always_comb begin
        check_final_nonzero = 1'b0;
        for (int i = 0; i < 30; i++)
            check_final_nonzero |= (check_syndrome_q[i] != 8'd0);
    end

    always_comb begin
        state_d = state_q;
        unique case (state_q)
            RS_IDLE: if (start) state_d = RS_INPUT;
            RS_INPUT: if (in_valid && in_ready && in_last)
                state_d = decode_q ? RS_SYND_INIT : RS_ENCODE;
            RS_ENCODE: if (enc_i_q == 15) state_d = RS_ENCODE_PACK;
            RS_ENCODE_PACK: state_d = RS_OUTPUT;
            RS_SYND_INIT: state_d = RS_SYNDROME;
            RS_SYNDROME: if (symbol_i_q == 0) state_d = RS_BM_INIT;
            RS_BM_INIT: state_d = RS_BM_COEF;
            RS_BM_COEF: state_d = RS_BM_UPDATE;
            RS_BM_UPDATE: state_d = (mu_q == 29) ? RS_CHIEN_INIT : RS_BM_DISC_LOAD;
            RS_BM_DISC_LOAD: state_d = RS_BM_DISC;
            RS_BM_DISC: state_d = RS_BM_DISC_STORE;
            RS_BM_DISC_STORE: state_d = RS_BM_COEF;
            RS_CHIEN_INIT: state_d = RS_CHIEN_EVAL;
            RS_CHIEN_EVAL: state_d = RS_CHIEN_REDUCE;
            RS_CHIEN_REDUCE: state_d = RS_CHIEN_STORE;
            RS_CHIEN_STORE: state_d = (chien_pos_q == 45) ? RS_Z_INIT : RS_CHIEN_EVAL;
            RS_Z_INIT: state_d = RS_Z_LOAD;
            RS_Z_LOAD: state_d = RS_Z_STEP;
            RS_Z_STEP: state_d = RS_Z_STORE;
            RS_Z_STORE: state_d = (z_i_q == 15) ? RS_NUM_INIT : RS_Z_LOAD;
            RS_NUM_INIT: state_d = RS_NUM_LOAD;
            RS_NUM_LOAD: state_d = RS_NUM_STEP;
            RS_NUM_STEP: state_d = (num_i_q == 0) ? RS_DEN_INIT : RS_NUM_LOAD;
            RS_DEN_INIT: state_d = RS_DEN_FACTOR_LOAD;
            RS_DEN_FACTOR_LOAD: state_d = RS_DEN_FACTOR;
            RS_DEN_FACTOR: state_d = RS_DEN_ACC;
            RS_DEN_ACC: if (den_k_q == 14) state_d = RS_MAG_INIT;
                        else state_d = RS_DEN_FACTOR_LOAD;
            RS_MAG_INIT: state_d = RS_MAG_LOAD;
            RS_MAG_LOAD: state_d = RS_MAG_STEP;
            RS_MAG_STEP: state_d = RS_MAG_STORE;
            RS_MAG_STORE: state_d = (mag_i_q == 14) ? RS_CORR_INIT : RS_MAG_LOAD;
            RS_CORR_INIT: state_d = RS_CORR_LOAD;
            RS_CORR_LOAD: state_d = RS_CORR_STEP;
            RS_CORR_STEP: state_d = (corr_i_q == 14) ? RS_CHECK_INIT : RS_CORR_LOAD;
            RS_CHECK_INIT: state_d = RS_CHECK;
            RS_CHECK: if (symbol_i_q == 0) state_d = RS_CHECK_REDUCE;
            RS_CHECK_REDUCE: state_d = RS_DECODE_PACK;
            RS_DECODE_PACK: state_d = RS_OUTPUT;
            RS_OUTPUT: if (out_valid && out_ready && out_last) state_d = RS_DONE;
            RS_DONE: state_d = RS_IDLE;
            default: state_d = RS_IDLE;
        endcase
        if (gf_vector && !gf_last) state_d = state_q;
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) state_q <= RS_IDLE;
        else state_q <= state_d;
    end

    assign in_ready = (state_q == RS_INPUT);
    assign out_valid = (state_q == RS_OUTPUT);
    assign out_word = output_q[output_word_q];
    assign out_keep = (output_count_q == 3 && output_word_q == 2) ?
                      16'h3fff : 16'hffff;
    assign out_last = (state_q == RS_OUTPUT) &&
                      (output_word_q == output_count_q - 1'b1);
    assign busy = (state_q != RS_IDLE);
    assign done = (state_q == RS_DONE);
    assign uncorrectable = ((state_q == RS_OUTPUT) || (state_q == RS_DONE)) ?
                           uncorrectable_q : 1'b0;

    always_ff @(posedge clk) begin
        if (state_q == RS_IDLE && start) begin
            decode_q <= decode;
            input_word_q <= '0;
            output_word_q <= '0;
            enc_i_q <= '0;
            uncorrectable_q <= 1'b0;
            for (int i = 0; i < 30; i++) parity_q[i] <= 8'd0;
        end

        if (state_q == RS_INPUT && in_valid && in_ready) begin
            for (int i = 0; i < 16; i++) begin
                if (in_keep[i]) begin
                    if (decode_q)
                        codeword_q[16*input_word_q+i] <= in_word[8*i +: 8];
                    else
                        message_q[i] <= in_word[8*i +: 8];
                end
            end
            if (!in_last) input_word_q <= input_word_q + 1'b1;
        end

        if (state_q == RS_ENCODE) begin
            parity_q[0] <= const_p[0];
            for (int i = 1; i < 30; i++)
                parity_q[i] <= parity_q[i-1] ^ const_p[i];
            if (enc_i_q != 15) enc_i_q <= enc_i_q + 1'b1;
        end

        if (state_q == RS_ENCODE_PACK) begin
            output_q[0] <= '0;
            output_q[1] <= '0;
            output_q[2] <= '0;
            for (int i = 0; i < 16; i++)
                output_q[0][8*i +: 8] <= parity_q[i];
            for (int i = 0; i < 14; i++)
                output_q[1][8*i +: 8] <= parity_q[i+16];
            output_q[1][8*14 +: 8] <= message_q[0];
            output_q[1][8*15 +: 8] <= message_q[1];
            for (int i = 0; i < 14; i++)
                output_q[2][8*i +: 8] <= message_q[i+2];
            output_word_q <= '0;
            output_count_q <= 3;
        end

        if (state_q == RS_SYND_INIT) begin
            for (int i = 0; i < 30; i++) syndrome_q[i] <= 8'd0;
            symbol_i_q <= 45;
        end else if (state_q == RS_SYNDROME) begin
            for (int i = 0; i < 30; i++)
                syndrome_q[i] <= const_p[i] ^ codeword_q[45];
            if (symbol_i_q != 0) symbol_i_q <= symbol_i_q - 1'b1;
        end

        if (state_q == RS_BM_INIT) begin
            for (int i = 0; i < 15; i++) bm_syndrome_q[i] <= '0;
            for (int i = 0; i < 16; i++) begin
                sigma_q[i] <= (i == 0) ? 8'd1 : 8'd0;
                x_sigma_q[i] <= (i == 1) ? 8'd1 : 8'd0;
            end
            pp_q <= 16'hffff;
            discrepancy_p_q <= 8'd1;
            discrepancy_q <= syndrome_q[0];
            degree_q <= '0;
            degree_p_q <= '0;
            mu_q <= '0;
        end else if (state_q == RS_BM_COEF) begin
            ratio_q <= gen_p[0];
        end else if (state_q == RS_BM_UPDATE) begin
            for (int i = 1; i < 16; i++) begin
                if ((i-1)/GF_LANES == gf_group_q) begin
                if (i <= (mu_q + 1)) sigma_q[i] <= sigma_q[i] ^ gen_p[i-1];
                if (mu_q != 29)
                    x_sigma_q[i] <= bm_degree_increase ?
                                            sigma_q[i-1] : x_sigma_q[i-1];
                end
            end
            if (gf_last && bm_degree_increase) begin
                degree_q <= bm_x_degree[5:0];
                if (mu_q != 29) begin
                    pp_q <= mu_q;
                    discrepancy_p_q <= discrepancy_q;
                    degree_p_q <= degree_q;
                end
            end
            if (gf_last && mu_q != 29) mu_q <= mu_q + 1'b1;
        end else if (state_q == RS_BM_DISC_LOAD) begin
            // Head advances once per BM iteration; history is fixed-neighbor
            // movement rather than fifteen independently addressed reads.
            bm_syndrome_base_q <= syndrome_q[1];
            bm_syndrome_q[0] <= syndrome_q[0];
            for (int i = 1; i < 15; i++)
                bm_syndrome_q[i] <= bm_syndrome_q[i-1];
        end else if (state_q == RS_BM_DISC) begin
            for (int i = 0; i < 15; i++)
                if (i/GF_LANES == gf_group_q) reduce_product_q[i] <= gen_p[i];
        end else if (state_q == RS_BM_DISC_STORE) begin
            discrepancy_q <= bm_disc_value;
        end

        if (state_q == RS_CHIEN_INIT) begin
            for (int i = 0; i < 16; i++) x_power_q[i] <= 8'd1;
            for (int i = 0; i < 15; i++) begin
                beta_q[i] <= 8'd0;
                root_x_q[i] <= 8'd0;
                root_pos_q[i] <= '0;
            end
            xneg_q <= 8'd1;
            beta_pos_q <= 8'd1;
            chien_pos_q <= '0;
            root_count_q <= '0;
        end else if (state_q == RS_CHIEN_EVAL) begin
            for (int i = 0; i < 15; i++)
                if (i/GF_LANES == gf_group_q) reduce_product_q[i] <= gen_p[i];
        end else if (state_q == RS_CHIEN_REDUCE) begin
            root_now_q <= root_now;
            for (int i = 0; i < 15; i++)
                if (i/GF_LANES == gf_group_q) chien_advance_q[i] <= gen_p[i];
        end else if (state_q == RS_CHIEN_STORE) begin
            if (root_now_q && root_count_q < 15) begin
                root_x_q[root_count_q] <= xneg_q;
                beta_q[root_count_q] <= beta_pos_q;
                root_pos_q[root_count_q] <= chien_pos_q;
            end
            if (root_now_q) root_count_q <= root_count_next;
            if (chien_pos_q == 45) begin
                root_total_q <= root_count_next;
                uncorrectable_q <= (root_count_next != degree_q) ||
                                   (root_count_next > 15);
            end else begin
                x_power_q[0] <= 8'd1;
                for (int i = 1; i < 16; i++)
                    x_power_q[i] <= chien_advance_q[i-1];
                xneg_q <= chien_advance_q[0];
                beta_pos_q <= {beta_pos_q[6:0], 1'b0} ^
                              (beta_pos_q[7] ? 8'h1d : 8'h00);
                chien_pos_q <= chien_pos_q + 1'b1;
            end
        end

        if (state_q == RS_Z_INIT) begin
            z_q[0] <= 8'd1;
            z_q[1] <= ((degree_q >= 1) ? sigma_q[1] : 8'd0) ^ syndrome_q[0];
            for (int i = 2; i < 16; i++)
                z_q[i] <= (i <= degree_q) ? sigma_q[i] : 8'd0;
            z_i_q <= 2;
            for (int i = 0; i < 15; i++) bm_syndrome_q[i] <= '0;
        end else if (state_q == RS_Z_LOAD) begin
            z_base_q <= sigma_q[z_i_q] ^ syndrome_q[1];
            z_target_q <= z_i_q;
            bm_syndrome_q[0] <= syndrome_q[0];
            for (int i = 1; i < 15; i++)
                bm_syndrome_q[i] <= bm_syndrome_q[i-1];
        end else if (state_q == RS_Z_STEP) begin
            for (int i = 0; i < 14; i++)
                if (i/GF_LANES == gf_group_q) reduce_product_q[i] <= gen_p[i];
        end else if (state_q == RS_Z_STORE) begin
            if (z_target_q <= degree_q) z_q[z_target_q] <= z_value;
            else z_q[z_target_q] <= 8'd0;
            if (z_i_q != 15) z_i_q <= z_i_q + 1'b1;
        end

        if (state_q == RS_NUM_INIT) begin
            for (int i = 0; i < 15; i++) numerator_q[i] <= z_q[15];
            num_i_q <= 14;
        end else if (state_q == RS_NUM_LOAD) begin
            num_z_q <= z_q[num_i_q];
        end else if (state_q == RS_NUM_STEP) begin
            for (int i = 0; i < 15; i++)
                if (i/GF_LANES == gf_group_q) numerator_q[i] <= gen_p[i] ^ num_z_q;
            if (gf_last && num_i_q != 0) num_i_q <= num_i_q - 1'b1;
        end

        if (state_q == RS_DEN_INIT) begin
            for (int i = 0; i < 15; i++) denominator_q[i] <= 8'd1;
            den_k_q <= 1;
        end else if (state_q == RS_DEN_FACTOR_LOAD) begin
            for (int i = 0; i < 15; i++) begin
                den_beta_q[i] <= beta_q[(i + 1) % 15];
                beta_q[i] <= beta_q[(i + 1) % 15];
            end
        end else if (state_q == RS_DEN_FACTOR) begin
            for (int i = 0; i < 15; i++)
                if (i/GF_LANES == gf_group_q) factor_q[i] <= 8'd1 ^ gen_p[i];
        end else if (state_q == RS_DEN_ACC) begin
            for (int i = 0; i < 15; i++)
                if (i/GF_LANES == gf_group_q) denominator_q[i] <= gen_p[i];
            if (gf_last && den_k_q != 14) den_k_q <= den_k_q + 1'b1;
        end

        if (state_q == RS_MAG_INIT) begin
            mag_i_q <= '0;
        end else if (state_q == RS_MAG_LOAD) begin
            magnitude_num_q <= numerator_q[mag_i_q];
            magnitude_den_q <= denominator_q[mag_i_q];
        end else if (state_q == RS_MAG_STEP) begin
            magnitude_value_q <= gen_p[0];
        end else if (state_q == RS_MAG_STORE) begin
            magnitude_q[mag_i_q] <= (mag_i_q < root_total_q) ?
                                      magnitude_value_q : 8'd0;
            if (mag_i_q != 14) mag_i_q <= mag_i_q + 1'b1;
        end

        if (state_q == RS_CORR_INIT) begin
            corr_i_q <= '0;
        end else if (state_q == RS_CORR_LOAD) begin
            corr_pos_q <= root_pos_q[corr_i_q];
            corr_value_q <= magnitude_q[corr_i_q];
        end else if (state_q == RS_CORR_STEP) begin
            if (corr_i_q < root_total_q)
                codeword_q[corr_pos_q] <= codeword_q[corr_pos_q] ^ corr_value_q;
            if (corr_i_q != 14) corr_i_q <= corr_i_q + 1'b1;
        end

        if (state_q == RS_CHECK_INIT) begin
            for (int i = 0; i < 30; i++) check_syndrome_q[i] <= 8'd0;
            symbol_i_q <= 45;
        end else if (state_q == RS_CHECK) begin
            for (int i = 0; i < 30; i++) begin
                check_syndrome_q[i] <= const_p[i] ^ codeword_q[45];
            end
            if (symbol_i_q != 0)
                symbol_i_q <= symbol_i_q - 1'b1;
        end else if (state_q == RS_CHECK_REDUCE) begin
            uncorrectable_q <= uncorrectable_q || check_final_nonzero;
        end

        if (state_q == RS_DECODE_PACK) begin
            output_q[0] <= '0;
            for (int i = 0; i < 16; i++)
                output_q[0][8*i +: 8] <= codeword_q[30+i];
            output_word_q <= '0;
            output_count_q <= 1;
        end

        if (state_q == RS_OUTPUT && out_valid && out_ready) begin
            if (!out_last) output_word_q <= output_word_q + 1'b1;
        end

        // 29 BM advances plus this final advance restore the original order
        // for Z. Z then consumes the same stream with its own history reset.
        if (state_q == RS_BM_DISC_LOAD || state_q == RS_CHIEN_INIT ||
            state_q == RS_Z_LOAD) begin
            for (int i = 0; i < 29; i++) syndrome_q[i] <= syndrome_q[i+1];
            syndrome_q[29] <= syndrome_q[0];
        end

        // Each syndrome pass reads 46 symbols. A fixed reverse rotation returns
        // the codeword to its initial orientation before correction/output.
        if (state_q == RS_SYNDROME || state_q == RS_CHECK) begin
            codeword_q[0] <= codeword_q[45];
            for (int i = 1; i < 46; i++) codeword_q[i] <= codeword_q[i-1];
        end
    end
endmodule
