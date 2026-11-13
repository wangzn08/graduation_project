// HQC-128 RS(46,16): coefficient-collocated BRAM workspace and two GF units.
// Experimental SYMBOL_STREAM decode consumes exactly 46 ascending bytes,
// one low byte per handshake (keep=1); encode keeps the 128-bit interface.
module hqc_rs_bram #(parameter bit SYMBOL_STREAM = 0) (
    input logic clk, rst_n, start, decode,
    input logic [127:0] in_word,
    input logic [15:0] in_keep,
    input logic in_valid, in_last,
    output logic in_ready,
    output wire [127:0] out_word,
    output wire [15:0] out_keep,
    output wire out_valid, out_last,
    input logic out_ready,
    output wire uncorrectable, busy, done
);
`ifdef HQC_RS_ACTIVE_SPAN
    localparam bit ACTIVE_SPAN = 1;
`else
    localparam bit ACTIVE_SPAN = 0;
`endif
    localparam logic [7:0] RS_POLY [0:29] = '{
        89,69,153,116,176,117,111,75,73,233,242,233,65,210,21,
        139,103,173,67,118,105,210,174,110,74,69,228,82,255,181};
    localparam logic [7:0] ALPHA_POW [0:29] = '{
        8'h02,8'h04,8'h08,8'h10,8'h20,8'h40,8'h80,8'h1d,
        8'h3a,8'h74,8'he8,8'hcd,8'h87,8'h13,8'h26,8'h4c,
        8'h98,8'h2d,8'h5a,8'hb4,8'h75,8'hea,8'hc9,8'h8f,
        8'h03,8'h06,8'h0c,8'h18,8'h30,8'h60};
    localparam logic [7:0] ALPHA_INV [0:14] = '{
        8'h8e,8'h47,8'had,8'hd8,8'h6c,8'h36,8'h1b,8'h83,
        8'hcf,8'he9,8'hfa,8'h7d,8'hb0,8'h58,8'h2c};
    localparam int SIG=0, XSIG=1, Z=2, ROOT=3, BETA=4,
                   NUM=5, DEN=6, FACTOR=7, MAG=8, POS=9;

    typedef enum logic [5:0] {
        IDLE, CLEAR_RF, INPUT_WORD, ENCODE, ENCODE_PACK, SYND_INIT, SYND_RUN,
        BM_INIT, BM_COEF, BM_DISC_LOAD, BM_DISC_STORE, VECTOR_RUN,
        CHIEN_LOAD, CHIEN_EVAL, CHIEN_REDUCE, CHIEN_STORE,
        Z_INIT, Z_LOAD, Z_WAIT, Z_STORE,
        NUM_INIT, NUM_INIT_WAIT, NUM_FILL, NUM_LOAD, NUM_WAIT,
        DEN_INIT, DEN_BETA, DEN_BETA_WAIT, DEN_ACC_START, DEN_NEXT,
        MAG_INIT, MAG_LOAD, MAG_WAIT, MAG_STEP, MAG_STORE,
        CORR_INIT, CORR_LOAD, CORR_WAIT, CORR_STEP,
        CHECK_INIT, CHECK_RUN, CHECK_REDUCE, DECODE_PACK, OUTPUT_WORD, FINISH,
        DEN_PAIR, MAG_SCALE
    } state_e;
    typedef enum logic [2:0] {V_BM_UPDATE, V_BM_DOT, V_Z_COPY, V_Z_DOT,
                              V_NUM, V_DEN_FACTOR, V_DEN_ACC} vector_e;
    state_e state_q;
    vector_e vector_q;
    logic decode_q, uncorrectable_q;
    logic [1:0] input_word_q, output_word_q, output_count_q;
    logic [4:0] enc_i_q;
    logic [5:0] symbol_i_q, mu_q, degree_q, degree_p_q, chien_pos_q;
    logic [4:0] root_count_q, root_total_q, z_i_q, num_i_q, den_j_q, mag_i_q, corr_i_q;
    logic [15:0] pp_q;
    logic [7:0] discrepancy_q, discrepancy_p_q, ratio_q;
    logic [7:0] xneg_q, beta_pos_q, beta_scalar_q, num_z_q, num_initial_q;
    logic [7:0] magnitude_num_q, magnitude_den_q, magnitude_value_q;
`ifdef HQC_RS_PAIR_DEN
    localparam bit PAIR_DEN = 1;
`else
    localparam bit PAIR_DEN = 0;
`endif
    logic [3:0] pair_i_q, pair_j_q;
    logic [7:0] beta14_q, scale_q;
    logic [7:0] pair_scale_q [0:14], pair_den_q [0:14];
`ifdef HQC_RS_PAIR_COMPACT
    localparam bit PAIR_COMPACT = 1;
`else
    localparam bit PAIR_COMPACT = 0;
`endif
    (* ram_style = "distributed" *) logic [7:0] pair_beta_q [0:15];
    wire [7:0] beta14_next;
    wire [7:0] pair_beta_i = (!PAIR_COMPACT || pair_i_q < root_total_q) ?
                           pair_beta_q[pair_i_q] : 8'd0;
    wire [7:0] pair_beta_j = (!PAIR_COMPACT || pair_j_q < root_total_q) ?
                           pair_beta_q[pair_j_q] : 8'd0;
    wire [7:0] pair_difference = pair_beta_i ^ pair_beta_j;
    wire [7:0] magnitude_scale;
    logic [5:0] corr_pos_q;
    logic [7:0] corr_value_q, dot_q;
    logic root_now_q;
    logic [2:0] fill_group_q, issue_group_q, read_group_q, pipe_group_q;
    logic issue_active_q, pipe_valid_q;
    logic [7:0] pipe_a_q [0:1], pipe_b_q [0:1], pipe_sigma_q [0:1];
    logic [7:0] message_q [0:15], codeword_q [0:45], syndrome_q [0:29];
    logic [7:0] history_q [0:14], chien_term_q [0:14];
    wire [7:0] check_syndrome_q [0:29];
    wire [7:0] enc_product [0:29], synd_product [0:29], chien_next [0:14];
    wire [7:0] stream_product [0:29], stream_scaled [0:29];
    logic [7:0] gf_a [0:1], gf_b [0:1];
    wire [7:0] gf_p [0:1];
    logic [7:0] inv_a;
    wire [7:0] inv_p;
    logic [1:0] rf_re;
    logic [2:0] rf_raddr [0:1], rf_waddr [0:1];
    wire [127:0] rf_rdata [0:1];
    wire [1:0] rf_rvalid;
    logic [15:0] rf_we [0:1];
    logic [127:0] rf_wdata [0:1];
    logic [3:0] scalar_coefficient;
    logic scalar_request;
    logic [7:0] dot_next, chien_value;
    logic check_nonzero;
    wire [15:0] bm_x_degree = mu_q - pp_q + degree_p_q;
    wire bm_increase = discrepancy_q != 0 && bm_x_degree > degree_q;
    wire [127:0] output_view [0:2];
    wire [7:0] encode_operand = message_q[15-enc_i_q] ^ syndrome_q[29];

    function automatic logic [7:0] coefficient_mask(input logic [7:0] c, input int bit_id);
        logic [7:0] column;
        begin
            column = c;
            for (int i=0; i<8; i++) begin
                coefficient_mask[i] = column[bit_id];
                column = {column[6:0],1'b0} ^ (8'h1d & {8{column[7]}});
            end
        end
    endfunction

    function automatic logic [63:0] scale_mask(input int bit_id);
        logic [7:0] power;
        begin
            power = 1;
            scale_mask = '0;
            for (int pos=0; pos<46; pos++) begin
                scale_mask[pos] = power[bit_id];
                for (int i=0; i<14; i++)
                    power = {power[6:0],1'b0} ^ (8'h1d & {8{power[7]}});
            end
        end
    endfunction

    function automatic logic [7:0] alpha_power(input int exponent);
        logic [7:0] value;
        begin
            value = 1;
            for (int i=0; i<exponent%255; i++)
                value = {value[6:0],1'b0} ^ (8'h1d & {8{value[7]}});
            return value;
        end
    endfunction

    if (PAIR_DEN) begin : g_pair_den
        for (genvar b=0; b<8; b++) begin : g_beta14
            localparam logic [7:0] MASK = coefficient_mask(ALPHA_POW[13], b);
            localparam logic [63:0] SCALE_LUT = scale_mask(b);
            wire [5:0] pos = rf_rdata[mag_i_q[0]][8*POS +:6];
            assign beta14_next[b] = ^(beta14_q & MASK);
            assign magnitude_scale[b] = PAIR_COMPACT ? SCALE_LUT[pos] : pair_scale_q[mag_i_q][b];
        end
        always_ff @(posedge clk) begin
            if (state_q == BM_INIT) begin
                beta14_q <= 8'd1;
                if (!PAIR_COMPACT) for (int i=0; i<15; i++) begin
                    pair_beta_q[i] <= '0;
                    pair_scale_q[i] <= '0;
                end
            end else if (state_q == CHIEN_STORE) begin
                beta14_q <= beta14_next;
                if (root_now_q && root_count_q < 15) begin
                    pair_beta_q[root_count_q] <= beta_pos_q;
                    pair_scale_q[root_count_q] <= beta14_q;
                end
            end

            if (state_q == DEN_INIT) begin
                pair_i_q <= 0;
                pair_j_q <= 1;
                for (int i=0; i<15; i++) pair_den_q[i] <= 8'd1;
            end else if (state_q == DEN_PAIR) begin
                // For each unordered pair, share beta_i ^ beta_j. A
                // padded beta_j=0 supplies beta_i, not a missing factor.
                pair_den_q[pair_i_q] <= gf_p[0];
                pair_den_q[pair_j_q] <= gf_p[1];
                if (pair_j_q < 14) pair_j_q <= pair_j_q + 1'b1;
                else if (pair_i_q < 13) begin
                    pair_i_q <= pair_i_q + 1'b1;
                    pair_j_q <= pair_i_q + 4'd2;
                end
            end
            if (state_q == MAG_WAIT && rf_rvalid[mag_i_q[0]])
                scale_q <= magnitude_scale;
        end
    end

    hqc_rs_coeff_rf u_coeff (.clk, .rst_n, .re(rf_re), .raddr(rf_raddr),
        .rdata(rf_rdata), .rvalid(rf_rvalid), .we(rf_we), .waddr(rf_waddr), .wdata(rf_wdata));
    gf256_inv u_inv (.a(inv_a), .inv(inv_p));
    for (genvar lane=0; lane<2; lane++) begin : g_mul
        gf256_mul u_mul (.a(gf_a[lane]), .b(gf_b[lane]), .p(gf_p[lane]));
    end
    for (genvar c=0; c<30; c++) begin : g_constants
        assign check_syndrome_q[c] = syndrome_q[c];
        for (genvar b=0; b<8; b++) begin : g_bit
            localparam logic [7:0] EM = coefficient_mask(RS_POLY[c], b);
            localparam logic [7:0] SM = coefficient_mask(ALPHA_POW[c], b);
            localparam logic [7:0] IM = coefficient_mask(alpha_power(255-c-1), b);
            localparam logic [7:0] FM = coefficient_mask(alpha_power(45*(c+1)), b);
            assign enc_product[c][b] = ^(encode_operand & EM);
            assign synd_product[c][b] = ^(syndrome_q[c] & SM);
            assign stream_product[c][b] = ^(syndrome_q[c] & IM);
            assign stream_scaled[c][b] = ^(syndrome_q[c] & FM);
        end
    end
    for (genvar c=0; c<15; c++) begin : g_chien_constants
        for (genvar b=0; b<8; b++) begin : g_bit
            localparam logic [7:0] CM = coefficient_mask(ALPHA_INV[c], b);
            assign chien_next[c][b] = ^(chien_term_q[c] & CM);
        end
    end
    for (genvar b=0; b<16; b++) begin : g_output
        assign output_view[0][8*b +:8] = decode_q ? codeword_q[30+b] : syndrome_q[b];
        if (b<14) begin : g_body
            assign output_view[1][8*b +:8] = syndrome_q[16+b];
            assign output_view[2][8*b +:8] = message_q[2+b];
        end else begin : g_tail
            assign output_view[1][8*b +:8] = message_q[b-14];
            assign output_view[2][8*b +:8] = 8'd0;
        end
    end
    assign out_word = output_view[output_word_q];
    assign out_valid = state_q == OUTPUT_WORD;
    assign out_keep = output_count_q == 3 && output_word_q == 2 ? 16'h3fff : 16'hffff;
    assign out_last = out_valid && output_word_q == output_count_q-1'b1;
    assign in_ready = state_q == INPUT_WORD;
    assign done = state_q == FINISH;
    assign busy = state_q != IDLE;
    assign uncorrectable = (out_valid || done) && uncorrectable_q;

    always_comb begin
        inv_a = state_q == BM_COEF ? discrepancy_p_q : magnitude_den_q;
        for (int lane=0; lane<2; lane++) begin
            gf_a[lane] = pipe_a_q[lane];
            gf_b[lane] = pipe_b_q[lane];
        end
        if (state_q == BM_COEF) begin
            gf_a[0] = discrepancy_q;
            gf_b[0] = inv_p;
        end else if (PAIR_DEN && state_q == DEN_PAIR) begin
            gf_a[0] = pair_den_q[pair_i_q];
            gf_a[1] = pair_den_q[pair_j_q];
            gf_b[0] = pair_difference;
            gf_b[1] = pair_difference;
        end else if (PAIR_DEN && state_q == MAG_SCALE) begin
            gf_a[0] = magnitude_num_q;
            gf_b[0] = scale_q;
        end else if (state_q == MAG_STEP) begin
            gf_a[0] = magnitude_num_q;
            gf_b[0] = inv_p;
        end
        dot_next = dot_q;
        for (int lane=0; lane<2; lane++)
            if (2*int'(pipe_group_q)+lane < 15 &&
                ((vector_q == V_BM_DOT && 2*int'(pipe_group_q)+lane+1 <= mu_q) ||
                 (vector_q == V_Z_DOT && 2*int'(pipe_group_q)+lane+1 < z_i_q)))
                dot_next ^= gf_p[lane];
        chien_value = 8'd1;
        for (int i=0; i<15; i++) chien_value ^= chien_term_q[i];
        check_nonzero = 1'b0;
        for (int i=0; i<30; i++) check_nonzero |= syndrome_q[i] != 0;
    end

    always_comb begin
        scalar_request = 1'b1;
        scalar_coefficient = '0;
        case (state_q)
            Z_LOAD: scalar_coefficient = 4'(z_i_q-1'b1);
            NUM_INIT: scalar_coefficient = 4'd14;
            NUM_LOAD: begin
                scalar_coefficient = 4'(num_i_q-1'b1);
                scalar_request = num_i_q != 0;
            end
            DEN_BETA: scalar_coefficient = den_j_q[3:0];
            MAG_LOAD: scalar_coefficient = mag_i_q[3:0];
            CORR_LOAD: scalar_coefficient = corr_i_q[3:0];
            default: scalar_request = 1'b0;
        endcase
        rf_re = '0;
        for (int bank=0; bank<2; bank++) begin
            rf_raddr[bank] = issue_group_q;
            rf_we[bank] = '0;
            rf_waddr[bank] = '0;
            rf_wdata[bank] = '0;
            // Write enables select the destination; inactive byte data is free
            // to vary, avoiding bank/state gating on every data bit.
            rf_wdata[bank][8*SIG +:8] = state_q == CLEAR_RF ? 8'd0 : pipe_sigma_q[bank] ^ gf_p[bank];
            if (state_q == CLEAR_RF) rf_wdata[bank][8*XSIG +:8] = '0;
            else if (state_q == BM_INIT) rf_wdata[bank][8*XSIG +:8] = 1;
            else if (bank == 1) rf_wdata[bank][8*XSIG +:8] = bm_increase ? pipe_sigma_q[0] : pipe_b_q[0];
            else if (pipe_group_q == 0) rf_wdata[bank][8*XSIG +:8] = bm_increase ? 8'd1 : 8'd0;
            else rf_wdata[bank][8*XSIG +:8] = bm_increase ? rf_rdata[1][8*SIG +:8] : rf_rdata[1][8*XSIG +:8];
            rf_wdata[bank][8*ROOT +:8] = state_q == CLEAR_RF ? 8'd0 : xneg_q;
            rf_wdata[bank][8*BETA +:8] = state_q == CLEAR_RF ? 8'd0 : beta_pos_q;
            rf_wdata[bank][8*POS +:8] = state_q == CLEAR_RF ? 8'd0 : {2'b0,chien_pos_q};
            rf_wdata[bank][8*NUM +:8] = state_q == NUM_FILL ? num_initial_q : gf_p[bank] ^ num_z_q;
            rf_wdata[bank][8*DEN +:8] = state_q == DEN_INIT ? 8'd1 : gf_p[bank];
            rf_wdata[bank][8*FACTOR +:8] = 2*int'(pipe_group_q)+bank == den_j_q ? 8'd1 : 8'd1 ^ gf_p[bank];
            rf_wdata[bank][8*MAG +:8] = mag_i_q < root_total_q ? magnitude_value_q : 8'd0;
            if (state_q == Z_STORE)
                rf_wdata[bank][8*Z +:8] = z_i_q <= degree_q ? dot_q : 8'd0;
            else begin
                rf_wdata[bank][8*Z +:8] = 2*int'(pipe_group_q)+bank+1 <= degree_q ? pipe_sigma_q[bank] : 8'd0;
                if (pipe_group_q == 0 && bank == 0) rf_wdata[bank][8*Z +:8] ^= syndrome_q[0];
            end
        end
        if ((state_q == VECTOR_RUN || state_q == CHIEN_LOAD) && issue_active_q)
            rf_re = 2'b11;
        else if (scalar_request) begin
            rf_re[scalar_coefficient[0]] = 1'b1;
            rf_raddr[0] = scalar_coefficient[3:1];
            rf_raddr[1] = scalar_coefficient[3:1];
        end

        if (state_q == CLEAR_RF || state_q == NUM_FILL || state_q == DEN_INIT) begin
            for (int bank=0; bank<2; bank++) begin
                rf_waddr[bank] = fill_group_q;
                // Other fields are fully written by their producer before use.
                if (state_q == CLEAR_RF) rf_we[bank] = 16'h021b;
                else if (state_q == NUM_FILL) begin
                    rf_we[bank][NUM] = 1'b1;
                    rf_wdata[bank][8*NUM +:8] = num_initial_q;
                end else begin
                    rf_we[bank][DEN] = 1'b1;
                    rf_wdata[bank][8*DEN +:8] = 8'd1;
                end
            end
        end else if (state_q == BM_INIT) begin
            rf_we[0][XSIG] = 1'b1;
            rf_wdata[0][8*XSIG +:8] = 8'd1;
        end else if (state_q == VECTOR_RUN && pipe_valid_q) begin
            for (int bank=0; bank<2; bank++) begin
                rf_waddr[bank] = pipe_group_q;
                if (2*int'(pipe_group_q)+bank < 15) begin
                    case (vector_q)
                        V_BM_UPDATE: begin
                            if (2*int'(pipe_group_q)+bank <= mu_q) begin
                                rf_we[bank][SIG] = 1'b1;
                                rf_wdata[bank][8*SIG +:8] = pipe_sigma_q[bank] ^ gf_p[bank];
                            end
                            if (mu_q != 29) begin
                                rf_we[bank][XSIG] = 1'b1;
                                if (bank == 1)
                                    rf_wdata[bank][8*XSIG +:8] = bm_increase ? pipe_sigma_q[0] : pipe_b_q[0];
                                else if (pipe_group_q == 0)
                                    rf_wdata[bank][8*XSIG +:8] = bm_increase ? 8'd1 : 8'd0;
                                else
                                    rf_wdata[bank][8*XSIG +:8] = bm_increase ?
                                        rf_rdata[1][8*SIG +:8] : rf_rdata[1][8*XSIG +:8];
                            end
                        end
                        V_Z_COPY: begin
                            rf_we[bank][Z] = 1'b1;
                            rf_wdata[bank][8*Z +:8] = 2*int'(pipe_group_q)+bank+1 <= degree_q ? pipe_sigma_q[bank] : 8'd0;
                            if (pipe_group_q == 0 && bank == 0)
                                rf_wdata[bank][8*Z +:8] ^= syndrome_q[0];
                        end
                        V_NUM: begin
                            rf_we[bank][NUM] = 1'b1;
                            rf_wdata[bank][8*NUM +:8] = gf_p[bank] ^ num_z_q;
                        end
                        V_DEN_FACTOR: begin
                            rf_we[bank][FACTOR] = 1'b1;
                            rf_wdata[bank][8*FACTOR +:8] = 2*int'(pipe_group_q)+bank == den_j_q ?
                                8'd1 : (8'd1 ^ gf_p[bank]);
                        end
                        V_DEN_ACC: begin
                            rf_we[bank][DEN] = 1'b1;
                            rf_wdata[bank][8*DEN +:8] = gf_p[bank];
                        end
                        default: ;
                    endcase
                end
            end
        end else if (state_q == CHIEN_STORE && root_now_q && root_count_q < 15) begin
            rf_waddr[root_count_q[0]] = root_count_q[3:1];
            rf_we[root_count_q[0]][ROOT] = 1'b1;
            rf_we[root_count_q[0]][BETA] = 1'b1;
            rf_we[root_count_q[0]][POS] = 1'b1;
            rf_wdata[root_count_q[0]][8*ROOT +:8] = xneg_q;
            rf_wdata[root_count_q[0]][8*BETA +:8] = beta_pos_q;
            rf_wdata[root_count_q[0]][8*POS +:8] = {2'b0,chien_pos_q};
        end else if (state_q == Z_STORE) begin
            rf_waddr[(z_i_q-1'b1)&1] = 3'((z_i_q-1'b1)>>1);
            rf_we[(z_i_q-1'b1)&1][Z] = 1'b1;
            rf_wdata[(z_i_q-1'b1)&1][8*Z +:8] = z_i_q <= degree_q ? dot_q : 8'd0;
        end else if (state_q == MAG_STORE) begin
            rf_waddr[mag_i_q[0]] = mag_i_q[3:1];
            rf_we[mag_i_q[0]][MAG] = 1'b1;
            rf_wdata[mag_i_q[0]][8*MAG +:8] = mag_i_q < root_total_q ? magnitude_value_q : 8'd0;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q <= IDLE;
            pipe_valid_q <= 1'b0;
            issue_active_q <= 1'b0;
            issue_group_q <= '0;
            read_group_q <= '0;
            pipe_group_q <= '0;
            vector_q <= V_BM_UPDATE;
            decode_q <= 1'b0;
            uncorrectable_q <= 1'b0;
            input_word_q <= '0;
            output_word_q <= '0;
            output_count_q <= '0;
            fill_group_q <= '0;
        end else begin
            if (rf_re == 2'b11) begin
                read_group_q <= rf_raddr[0];
                if (issue_group_q == 0) issue_active_q <= 1'b0;
                else issue_group_q <= issue_group_q - 1'b1;
            end
            pipe_valid_q <= state_q == VECTOR_RUN && (&rf_rvalid);
            if (state_q == VECTOR_RUN && (&rf_rvalid)) begin
                pipe_group_q <= read_group_q;
                for (int bank=0; bank<2; bank++) begin
                    pipe_sigma_q[bank] <= rf_rdata[bank][8*SIG +:8];
                    case (vector_q)
                        V_BM_UPDATE: begin
                            pipe_a_q[bank] <= ratio_q;
                            pipe_b_q[bank] <= rf_rdata[bank][8*XSIG +:8];
                        end
                        V_BM_DOT, V_Z_DOT: begin
                            pipe_a_q[bank] <= rf_rdata[bank][8*SIG +:8];
                            if (2*int'(read_group_q)+bank < 15)
                                pipe_b_q[bank] <= history_q[2*int'(read_group_q)+bank];
                            else pipe_b_q[bank] <= '0;
                        end
                        V_NUM: begin
                            pipe_a_q[bank] <= rf_rdata[bank][8*NUM +:8];
                            pipe_b_q[bank] <= rf_rdata[bank][8*ROOT +:8];
                        end
                        V_DEN_FACTOR: begin
                            pipe_a_q[bank] <= rf_rdata[bank][8*ROOT +:8];
                            pipe_b_q[bank] <= beta_scalar_q;
                        end
                        V_DEN_ACC: begin
                            pipe_a_q[bank] <= rf_rdata[bank][8*DEN +:8];
                            pipe_b_q[bank] <= rf_rdata[bank][8*FACTOR +:8];
                        end
                        default: begin pipe_a_q[bank] <= '0; pipe_b_q[bank] <= '0; end
                    endcase
                end
            end
            case (state_q)
                IDLE: if (start) begin
                    decode_q <= decode;
                    uncorrectable_q <= 1'b0;
                    input_word_q <= '0;
                    output_word_q <= '0;
                    enc_i_q <= '0;
                    fill_group_q <= 3'd7;
                    for (int i=0; i<30; i++) syndrome_q[i] <= '0;
                    state_q <= decode ? CLEAR_RF : INPUT_WORD;
                end
                CLEAR_RF: if (fill_group_q == 0) state_q <= INPUT_WORD;
                          else fill_group_q <= fill_group_q-1'b1;
                INPUT_WORD: if (in_valid && in_ready) begin
                    if (SYMBOL_STREAM && decode_q) begin
                        // Ascending symbols: inverse Horner, then one fixed
                        // alpha^(45*j) scaling restores the usual syndrome.
                        for (int i=0; i<45; i++) codeword_q[i] <= codeword_q[i+1];
                        codeword_q[45] <= in_word[7:0];
                        for (int i=0; i<30; i++)
                            syndrome_q[i] <= stream_product[i] ^ in_word[7:0];
                    end else for (int i=0; i<16; i++) if (in_keep[i]) begin
                        if (decode_q && 16*int'(input_word_q)+i < 46)
                            codeword_q[16*int'(input_word_q)+i] <= in_word[8*i +:8];
                        else if (!decode_q) message_q[i] <= in_word[8*i +:8];
                    end
                    if (in_last) state_q <= decode_q ? SYND_INIT : ENCODE;
                    else input_word_q <= input_word_q+1'b1;
                end
                ENCODE: begin
                    syndrome_q[0] <= enc_product[0];
                    for (int i=1; i<30; i++) syndrome_q[i] <= syndrome_q[i-1] ^ enc_product[i];
                    if (enc_i_q == 15) state_q <= ENCODE_PACK;
                    else enc_i_q <= enc_i_q+1'b1;
                end
                ENCODE_PACK: begin output_word_q <= '0; output_count_q <= 3; state_q <= OUTPUT_WORD; end
                SYND_INIT, CHECK_INIT: begin
                    if (SYMBOL_STREAM && state_q == SYND_INIT) begin
                        for (int i=0; i<30; i++) syndrome_q[i] <= stream_scaled[i];
                        state_q <= BM_INIT;
                    end else begin
                        for (int i=0; i<30; i++) syndrome_q[i] <= '0;
                        symbol_i_q <= 45;
                        state_q <= state_q == SYND_INIT ? SYND_RUN : CHECK_RUN;
                    end
                end
                SYND_RUN, CHECK_RUN: begin
                    for (int i=0; i<30; i++) syndrome_q[i] <= synd_product[i] ^ codeword_q[45];
                    codeword_q[0] <= codeword_q[45];
                    for (int i=1; i<46; i++) codeword_q[i] <= codeword_q[i-1];
                    if (symbol_i_q == 0) state_q <= state_q == SYND_RUN ? BM_INIT : CHECK_REDUCE;
                    else symbol_i_q <= symbol_i_q-1'b1;
                end
                BM_INIT: begin
                    pp_q <= 16'hffff;
                    discrepancy_p_q <= 1;
                    discrepancy_q <= syndrome_q[0];
                    degree_q <= '0; degree_p_q <= '0; mu_q <= '0;
                    for (int i=0; i<15; i++) history_q[i] <= '0;
                    state_q <= BM_COEF;
                end
                BM_COEF: begin
                    ratio_q <= gf_p[0];
                    vector_q <= V_BM_UPDATE;
                    issue_active_q <= 1'b1;
                    // The shifted auxiliary polynomial can reach mu+1;
                    // higher coefficients are still zero from CLEAR_RF.
                    issue_group_q <= ACTIVE_SPAN ? (mu_q >= 13 ? 3'd7 : 3'((mu_q+1'b1)>>1)) : 3'd7;
                    state_q <= VECTOR_RUN;
                end
                BM_DISC_LOAD: begin
                    dot_q <= syndrome_q[1];
                    history_q[0] <= syndrome_q[0];
                    for (int i=1; i<15; i++) history_q[i] <= history_q[i-1];
                    for (int i=0; i<29; i++) syndrome_q[i] <= syndrome_q[i+1];
                    syndrome_q[29] <= syndrome_q[0];
                    vector_q <= V_BM_DOT;
                    issue_active_q <= 1'b1;
                    issue_group_q <= ACTIVE_SPAN ? (mu_q >= 15 ? 3'd7 : 3'((mu_q-1'b1)>>1)) : 3'd7;
                    state_q <= VECTOR_RUN;
                end
                BM_DISC_STORE: begin discrepancy_q <= dot_q; state_q <= BM_COEF; end
                VECTOR_RUN: if (pipe_valid_q) begin
                    if (vector_q == V_BM_DOT || vector_q == V_Z_DOT) dot_q <= dot_next;
                    if (pipe_group_q == 0) begin
                        case (vector_q)
                            V_BM_UPDATE: begin
                                if (bm_increase) begin
                                    degree_q <= bm_x_degree[5:0];
                                    if (mu_q != 29) begin
                                        pp_q <= mu_q; discrepancy_p_q <= discrepancy_q; degree_p_q <= degree_q;
                                    end
                                end
                                if (mu_q == 29) begin
                                    for (int i=0; i<29; i++) syndrome_q[i] <= syndrome_q[i+1];
                                    syndrome_q[29] <= syndrome_q[0];
                                    issue_active_q <= 1'b1; issue_group_q <= 7;
                                    chien_pos_q <= '0; root_count_q <= '0;
                                    xneg_q <= 1; beta_pos_q <= 1;
                                    state_q <= CHIEN_LOAD;
                                end else begin mu_q <= mu_q+1'b1; state_q <= BM_DISC_LOAD; end
                            end
                            V_BM_DOT: state_q <= BM_DISC_STORE;
                            V_Z_COPY: state_q <= Z_LOAD;
                            V_Z_DOT: state_q <= Z_STORE;
                            V_NUM: begin
                                if (num_i_q == 0) begin fill_group_q <= 7; state_q <= DEN_INIT; end
                                else begin num_i_q <= num_i_q-1'b1; state_q <= NUM_LOAD; end
                            end
                            V_DEN_FACTOR: state_q <= DEN_ACC_START;
                            V_DEN_ACC: state_q <= DEN_NEXT;
                            default: state_q <= IDLE;
                        endcase
                    end
                end
                CHIEN_LOAD: if (&rf_rvalid) begin
                    for (int bank=0; bank<2; bank++)
                        if (2*int'(read_group_q)+bank < 15)
                            chien_term_q[2*int'(read_group_q)+bank] <= rf_rdata[bank][8*SIG +:8];
                    if (read_group_q == 0) state_q <= CHIEN_EVAL;
                end
                CHIEN_EVAL: state_q <= CHIEN_REDUCE;
                CHIEN_REDUCE: begin
                    root_now_q <= chien_value == 0;
                    for (int i=0; i<15; i++) chien_term_q[i] <= chien_next[i];
                    state_q <= CHIEN_STORE;
                end
                CHIEN_STORE: begin
                    if (root_now_q) root_count_q <= root_count_q+1'b1;
                    if (chien_pos_q == 45) begin
                        root_total_q <= root_count_q+root_now_q;
                        uncorrectable_q <= root_count_q+root_now_q != degree_q || root_count_q+root_now_q > 15;
                        state_q <= Z_INIT;
                    end else begin
                        chien_pos_q <= chien_pos_q+1'b1;
                        xneg_q <= (xneg_q >> 1) ^ (8'h8e & {8{xneg_q[0]}});
                        beta_pos_q <= {beta_pos_q[6:0],1'b0} ^ (8'h1d & {8{beta_pos_q[7]}});
                        state_q <= CHIEN_EVAL;
                    end
                end
                Z_INIT: begin
                    for (int i=0; i<15; i++) history_q[i] <= '0;
                    z_i_q <= 2; vector_q <= V_Z_COPY;
                    issue_active_q <= 1'b1; issue_group_q <= 7; state_q <= VECTOR_RUN;
                end
                Z_LOAD: state_q <= Z_WAIT;
                Z_WAIT: if (rf_rvalid[(z_i_q-1'b1)&1]) begin
                    dot_q <= rf_rdata[(z_i_q-1'b1)&1][8*SIG +:8] ^ syndrome_q[1];
                    history_q[0] <= syndrome_q[0];
                    for (int i=1; i<15; i++) history_q[i] <= history_q[i-1];
                    for (int i=0; i<29; i++) syndrome_q[i] <= syndrome_q[i+1];
                    syndrome_q[29] <= syndrome_q[0];
                    vector_q <= V_Z_DOT; issue_active_q <= 1'b1;
                    issue_group_q <= ACTIVE_SPAN ? 3'((z_i_q-2)>>1) : 3'd7;
                    state_q <= VECTOR_RUN;
                end
                Z_STORE: begin
                    if (z_i_q == 15) state_q <= NUM_INIT;
                    else begin z_i_q <= z_i_q+1'b1; state_q <= Z_LOAD; end
                end
                NUM_INIT: state_q <= NUM_INIT_WAIT;
                NUM_INIT_WAIT: if (rf_rvalid[0]) begin
                    num_initial_q <= rf_rdata[0][8*Z +:8];
                    fill_group_q <= 7; num_i_q <= 14; state_q <= NUM_FILL;
                end
                NUM_FILL: if (fill_group_q == 0) state_q <= NUM_LOAD;
                          else fill_group_q <= fill_group_q-1'b1;
                NUM_LOAD: if (num_i_q == 0) begin
                    num_z_q <= 1; vector_q <= V_NUM;
                    issue_active_q <= 1'b1; issue_group_q <= 7; state_q <= VECTOR_RUN;
                end else state_q <= NUM_WAIT;
                NUM_WAIT: if (rf_rvalid[(num_i_q-1'b1)&1]) begin
                    num_z_q <= rf_rdata[(num_i_q-1'b1)&1][8*Z +:8];
                    vector_q <= V_NUM; issue_active_q <= 1'b1; issue_group_q <= 7; state_q <= VECTOR_RUN;
                end
                DEN_INIT: if (PAIR_DEN) state_q <= DEN_PAIR;
                          else if (fill_group_q == 0) begin den_j_q <= '0; state_q <= DEN_BETA; end
                          else fill_group_q <= fill_group_q-1'b1;
                DEN_BETA: state_q <= DEN_BETA_WAIT;
                DEN_BETA_WAIT: if (rf_rvalid[den_j_q[0]]) begin
                    beta_scalar_q <= rf_rdata[den_j_q[0]][8*BETA +:8];
                    vector_q <= V_DEN_FACTOR; issue_active_q <= 1'b1; issue_group_q <= 7; state_q <= VECTOR_RUN;
                end
                DEN_ACC_START: begin
                    vector_q <= V_DEN_ACC; issue_active_q <= 1'b1; issue_group_q <= 7; state_q <= VECTOR_RUN;
                end
                DEN_NEXT: if (den_j_q == 14) state_q <= MAG_INIT;
                          else begin den_j_q <= den_j_q+1'b1; state_q <= DEN_BETA; end
                DEN_PAIR: if (pair_i_q == 13 && pair_j_q == 14) state_q <= MAG_INIT;
                MAG_INIT: begin mag_i_q <= '0; state_q <= MAG_LOAD; end
                MAG_LOAD: state_q <= MAG_WAIT;
                MAG_WAIT: if (rf_rvalid[mag_i_q[0]]) begin
                    magnitude_num_q <= rf_rdata[mag_i_q[0]][8*NUM +:8];
                    magnitude_den_q <= PAIR_DEN ? pair_den_q[mag_i_q] :
                                                   rf_rdata[mag_i_q[0]][8*DEN +:8];
                    state_q <= PAIR_DEN ? MAG_SCALE : MAG_STEP;
                end
                MAG_SCALE: begin magnitude_num_q <= gf_p[0]; state_q <= MAG_STEP; end
                MAG_STEP: begin magnitude_value_q <= gf_p[0]; state_q <= MAG_STORE; end
                MAG_STORE: if (mag_i_q == 14) state_q <= CORR_INIT;
                           else begin mag_i_q <= mag_i_q+1'b1; state_q <= MAG_LOAD; end
                CORR_INIT: begin corr_i_q <= '0; state_q <= CORR_LOAD; end
                CORR_LOAD: state_q <= CORR_WAIT;
                CORR_WAIT: if (rf_rvalid[corr_i_q[0]]) begin
                    corr_pos_q <= rf_rdata[corr_i_q[0]][8*POS +:6];
                    corr_value_q <= rf_rdata[corr_i_q[0]][8*MAG +:8];
                    state_q <= CORR_STEP;
                end
                CORR_STEP: begin
                    if (corr_i_q < root_total_q) codeword_q[corr_pos_q] <= codeword_q[corr_pos_q] ^ corr_value_q;
                    if (corr_i_q == 14) state_q <= CHECK_INIT;
                    else begin corr_i_q <= corr_i_q+1'b1; state_q <= CORR_LOAD; end
                end
                CHECK_REDUCE: begin uncorrectable_q <= uncorrectable_q || check_nonzero; state_q <= DECODE_PACK; end
                DECODE_PACK: begin output_word_q <= '0; output_count_q <= 1; state_q <= OUTPUT_WORD; end
                OUTPUT_WORD: if (out_ready) begin
                    if (out_last) state_q <= FINISH;
                    else output_word_q <= output_word_q+1'b1;
                end
                FINISH: state_q <= IDLE;
                default: state_q <= IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    // Validate the prefix bound against rows read by the full-scan control.
    always @(posedge clk) if (rst_n && state_q == VECTOR_RUN &&
        vector_q == V_BM_UPDATE && (&rf_rvalid))
        for (int b=0; b<2; b++)
            if (2*int'(read_group_q)+b > int'(mu_q)+1 &&
                2*int'(read_group_q)+b < 15)
                assert (rf_rdata[b][8*SIG +:8] == 0 &&
                        rf_rdata[b][8*XSIG +:8] == 0)
                    else $fatal(1,"RS active-prefix bound violated");
    always_ff @(posedge clk) if (rst_n && state_q == VECTOR_RUN && pipe_valid_q &&
        vector_q == V_BM_UPDATE && pipe_group_q != 0)
        assert (&rf_rvalid && read_group_q+1'b1 == pipe_group_q)
            else $fatal(1, "RS BM predecessor row lost pipeline alignment");
`endif
endmodule
