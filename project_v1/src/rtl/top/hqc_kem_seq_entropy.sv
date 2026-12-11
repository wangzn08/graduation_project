module hqc_kem_seq_fast import hqc_kem_pkg::*; #(
    parameter int N = 17669,
    parameter int LOGN = 15,
    parameter int OMEGA = 66,
    parameter int OMEGA_R = 75,
    parameter int OMEGA_E = 75
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  mode_e        mode,
    input  logic [255:0] seed,
    input  logic [255:0] seed_ek_in,
    input  logic [127:0] m_in,
    input  logic [127:0] salt_in,
    input  logic [255:0] seed_dk_in,
    input  logic [127:0] sigma_in,
    input  logic [63:0]  key_data,
    input  logic         key_valid,
    output logic         key_ready,
    input  logic         key_last,
    input  logic [63:0]  ct_data,
    input  logic         ct_valid,
    output logic         ct_ready,
    input  logic         ct_last,
    output logic [255:0] seed_ek,
    output logic [255:0] seed_dk,
    input  logic [1:0]   rd_vec,
    input  logic [9:0]   rd_addr,
    output logic [63:0]  rd_data,
    output logic         rd_valid,
    output logic [255:0] k_out,
    output logic         busy,
    output logic         done
);
    localparam int WORDS = VEC128_WORDS;
    localparam int MAX_SUPPORT_WEIGHT = OMEGA > OMEGA_R ? OMEGA : OMEGA_R;
    localparam int SUPPORT_RAW_WORDS = (2*OMEGA_R + OMEGA_E + 1)/2;
    localparam bit SUPPORT_HALF_WORD = (OMEGA_R % 2) != 0;
`ifdef HQC_HASH_MUL_OVERLAP
    localparam bit HASH_MUL_OVERLAP = 1'b1;
`else
    localparam bit HASH_MUL_OVERLAP = 1'b0;
`endif
    logic hj_early_done_q;
    logic product_valid_q;
    logic enc_early_mul_q;
    logic kg_early_mul_q;
    wire x_direct_arm;
`ifdef HQC_VECTOR_PIPELINE
    localparam bit VECTOR_PIPELINE = 1'b1;
`else
    localparam bit VECTOR_PIPELINE = 1'b0;
`endif

`ifdef HQC51_KEYGEN
    localparam bit HQC51_BASELINE = 1;
    typedef enum logic [6:0] {
`else
    localparam bit HQC51_BASELINE = 0;
    typedef enum logic [5:0] {
`endif
        ST_IDLE,
        ST_HI_RUN,
        ST_Y_SAMPLE,
        ST_Y_COPY,
        ST_X_SAMPLE,
        ST_X_STOP,
        ST_H_RUN,
        ST_PREP_CLEAR,
        ST_PREP_WAIT,
        ST_SCAT_IDX_REQ,
        ST_SCAT_IDX_WAIT,
        ST_SCAT_MEM_WAIT,
        ST_MUL_ISSUE,
        ST_MUL_RUN,
        ST_XOR_ISSUE,
        ST_XOR_READ,
        ST_XOR_WRITE,
        ST_DONE,
        EC_HH_RUN,
        EC_G_RUN,
        EC_H_RUN,
        EC_R2_SAMPLE,
        EC_R2_COPY,
        EC_CODEC_WAIT,
        EC_E_CLEAR,
        EC_E_SAMPLE,
        EC_E_SCAT_REQ,
        EC_E_SCAT_WAIT,
        EC_E_SCAT_MEM,
        EC_R1_CLEAR,
        EC_R1_SAMPLE,
        EC_R1_STOP,
        EC_R1_SCAT_REQ,
        EC_R1_SCAT_WAIT,
        EC_R1_SCAT_MEM,
        EC_MUL_ISSUE,
        EC_MUL_RUN,
        EC_U_XOR_ISSUE,
        EC_U_XOR_READ,
        EC_U_XOR_WRITE,
        EC_S_PREP,
        EC_S_PREP_WAIT,
        EC_PE_XOR_ISSUE,
        EC_PE_XOR_READ,
        EC_PE_XOR_WRITE,
        EC_V_XOR_ISSUE,
        EC_V_XOR_READ,
        EC_V_XOR_WRITE,
        EC_FO_FINALIZE,
        DC_HH_RUN,
        DC_Y_PREP,
        DC_Y_SAMPLE,
        DC_Y_COPY,
        DC_Y_STOP,
        DC_MUL_ISSUE,
        DC_MUL_RUN,
        DC_EM_ISSUE,
        DC_EM_READ,
        DC_EM_WRITE,
        DC_CODEC_START,
        DC_CODEC_FEED,
        DC_HJ_RUN,
        DC_G_START,
        EC_RNG_PREFILL
`ifdef HQC51_KEYGEN
        , ST_V51_SEED, ST_V51_COPY_S
`endif
    } state_e;

    state_e state_q;
    state_e hash_state;
    logic dc_hj_codec_q, dc_hj_done_q;
`ifdef HQC_DEC_H_OVERLAP
    localparam bit DEC_H_OVERLAP = 1;
`else
    localparam bit DEC_H_OVERLAP = 0;
`endif
    logic dec_h_run_q, dec_h_ready_q;
    assign hash_state = dec_h_run_q ? EC_H_RUN : (dc_hj_codec_q ? DC_HJ_RUN : state_q);
`ifdef HQC51_EARLY_REJECT_HASH
    localparam bit EARLY_REJECT_HASH=1;
`else
    localparam bit EARLY_REJECT_HASH=0;
`endif
    mode_e op_mode_q;
    logic rebuild_q;
`ifdef HQC51_COPY_MUL_OVERLAP
    localparam bit COPY_MUL_OVERLAP = HQC51_BASELINE && !HASH_MUL_OVERLAP;
`else
    localparam bit COPY_MUL_OVERLAP = 0;
`endif
    wire kg_flow = op_mode_q == KEYGEN || (HQC51_BASELINE && rebuild_q);
    wire rebuild_copy;
    logic [7:0] rebuild_req_q, rebuild_rsp_q;
    wire rebuild_read;
    wire rebuild_valid;
    wire [127:0] rebuild_word;
`ifdef HQC51_KEYGEN
    assign rebuild_copy = state_q == ST_V51_COPY_S;
`else
    assign rebuild_copy = 1'b0;
`endif
    wire rng_normal = op_mode_q == ENCAPS;
    // SLOT0 is not written by the decrypt or FO-hash path after reconstruction.
    wire retain_rebuilt_h = HQC51_BASELINE && op_mode_q == DECAPS && !DEC_H_OVERLAP;
    logic rng_reenc_q;
    wire rng_use_replay = rng_normal || rng_reenc_q;
    logic [2:0] pc_q;
    fast_desc_t active_desc;

    function automatic fast_desc_t keygen_desc(input logic [2:0] pc);
        fast_desc_t d;
        begin
            d = '0;
            d.dst = SLOT0;
            d.src0 = SLOT0;
            d.src1 = SLOT0;
            d.hash_domain = H_I;
            d.sampler_type = S_SUPPORT1;
            case (pc)
                3'd0: begin
                    d.op = OP_HASH;
                    d.hash_domain = H_I;
                    d.length = 16'd33;
                end
                3'd1: begin
                    d.op = OP_SAMPLE;
                    d.hash_domain = X_SHAKE;
`ifdef HQC51_KEYGEN
                    d.length = 16'd32;
`else
                    d.length = 16'd33;
`endif
                    d.weight = OMEGA[6:0];
                end
                3'd2: begin
                    d.op = OP_SAMPLE;
                    d.hash_domain = X_SHAKE;
                    d.weight = OMEGA[6:0];
                end
                3'd3: begin
                    d.op = OP_HASH;
                    d.hash_domain = X_SHAKE;
`ifdef HQC51_KEYGEN
                    d.length = 16'd32;
`else
                    d.length = 16'd33;
`endif
                end
                3'd4: begin
                    d.op = OP_MUL;
                    d.dst = SLOT3;
                    d.src1 = SLOT0;
                    d.weight = OMEGA[6:0];
                end
                3'd5: begin
                    d.op = OP_VXOR;
                    d.dst = SLOT2;
                    d.src0 = SLOT1;
                    d.src1 = SLOT3;
                    d.length = WORDS;
                end
                default: d.op = OP_HALT;
            endcase
            keygen_desc = d;
        end
    endfunction

    always_comb begin
        active_desc = keygen_desc(pc_q);
        if (!kg_flow) begin
            active_desc = '0;
            active_desc.op = OP_HASH;
            active_desc.hash_domain = X_SHAKE;
            active_desc.sampler_type = S_SUPPORT2;
            active_desc.weight = OMEGA_R[6:0];
            case (hash_state)
                EC_HH_RUN: begin
                    active_desc.hash_domain = H_H;
                    active_desc.length = 16'd2242;
                end
                EC_G_RUN: begin
                    active_desc.hash_domain = H_G;
                    active_desc.length = 16'd65;
                end
                EC_H_RUN: active_desc.length = HQC51_BASELINE ? 16'd32 : 16'd33;
                DC_HH_RUN: begin
                    active_desc.hash_domain = H_H;
                    active_desc.length = 16'd2242;
                end
                DC_HJ_RUN: begin
                    active_desc.hash_domain = H_J;
                    active_desc.length = 16'd4482;
                end
                default: active_desc.length = HQC51_BASELINE ? 16'd32 : 16'd33;
            endcase
        end
    end

    logic start_accept;
    wire host_write_pending;
`ifdef HQC51_ENCAPS_DEADLINE
    localparam int ENC_RELEASE_CLOCKS = 5000;
`ifdef HQC51_KEM_RELEASE
    localparam int KG_RELEASE_CLOCKS = 2000, DEC_RELEASE_CLOCKS = 8000;
    localparam int RELEASE_AGE_W = $clog2(DEC_RELEASE_CLOCKS + 1);
    wire [RELEASE_AGE_W-1:0] release_limit = RELEASE_AGE_W'(
        op_mode_q == KEYGEN ? KG_RELEASE_CLOCKS : op_mode_q == DECAPS ? DEC_RELEASE_CLOCKS : ENC_RELEASE_CLOCKS);
    wire mode_has_release = mode == KEYGEN || mode == ENCAPS || mode == DECAPS;
`else
    localparam int RELEASE_AGE_W = $clog2(ENC_RELEASE_CLOCKS + 1);
    wire [RELEASE_AGE_W-1:0] release_limit = RELEASE_AGE_W'(ENC_RELEASE_CLOCKS);
    wire mode_has_release = mode == ENCAPS;
`endif
    logic [RELEASE_AGE_W-1:0] release_age_q;
    logic release_active_q;
    wire release_due = release_age_q == release_limit;
    wire release_allowed = !release_active_q || release_due;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            release_active_q <= 1'b0;
            release_age_q <= '0;
        end else if (start_accept) begin
            release_active_q <= mode_has_release;
            release_age_q <= '0;
        end else if (release_active_q && !release_due) begin
            release_age_q <= release_age_q + 1'b1;
        end
    end
`else
    wire release_allowed = 1'b1;
`endif
    // The public boundary never releases an uncommitted result. Missing
    // the slot is a contract failure, not permission to drop computation.
    wire release_result = state_q == ST_DONE && !host_write_pending && release_allowed;
    assign rebuild_read = rebuild_copy && rebuild_req_q < WORDS && !host_write_pending;
    wire host_read_idle = (state_q == ST_IDLE) || release_result;
`ifdef HQC_SDP_VECTORS
`ifdef HQC_VECTOR_QUAD
    localparam int VECTOR_READ_AHEAD = 3;
`else
    localparam int VECTOR_READ_AHEAD = 2;
`endif
    wire clk_fast, rst_fast, vectors_ready;
`ifdef HQC_VECTOR_QUAD
    wire clk_quad,rst_quad,clk_snapshot,clk_return_lo;
`endif
    hqc_sdp_clock u_sdp_clock (.clk, .rst_n, .clk_fast, .rst_fast, .ready(vectors_ready)
`ifdef HQC_VECTOR_QUAD
        ,.clk_quad,.rst_quad,.clk_snapshot,.clk_return_lo
`endif
    );
`else
    localparam int VECTOR_READ_AHEAD = 0;
    wire vectors_ready = 1'b1;
`endif
    logic key_fire;
    logic [8:0] key_count_q;
    logic [63:0] key_low_q;
    logic [7:0] key_tail_byte_q;
    logic key_loaded_q;
    logic ct_fire;
    logic [9:0] ct_count_q;
    logic [63:0] ct_low_q, ct_v_low_q;
    logic [55:0] ct_carry_q;
    logic [63:0] ct_uv_boundary_q, ct_vs_boundary_q, ct_salt_mid_q;
    logic [127:0] ct_salt_q;
    logic ct_loaded_q;

`ifdef HQC51_KEYGEN
    assign start_accept = vectors_ready && (state_q == ST_IDLE) && start &&
                          (mode == KEYGEN || (mode == ENCAPS && key_loaded_q) ||
                           (mode == DECAPS && ct_loaded_q));
`else
    assign start_accept = vectors_ready && (state_q == ST_IDLE) && start &&
                          ((mode == KEYGEN) ||
                           (mode == ENCAPS && key_loaded_q) ||
                           (mode == DECAPS && key_loaded_q && ct_loaded_q));
`endif
    assign ct_ready = vectors_ready && (state_q == ST_IDLE) && !start_accept;
    assign key_ready = vectors_ready && (state_q == ST_IDLE) && !start_accept && !ct_valid;
    assign key_fire = key_valid && key_ready;
    assign ct_fire = ct_valid && ct_ready;

    logic msg_start_q;
    logic [255:0] kg_msg_scalar;
    logic [7:0] kg_msg_suffix;
    logic [63:0] kg_msg_data;
    logic [7:0] kg_msg_keep;
    logic kg_msg_valid, kg_msg_last, kg_msg_ready;

    assign kg_msg_scalar = (pc_q == 3'd0) ? seed :
                           (pc_q == 3'd1) ? seed_dk : seed_ek;
    assign kg_msg_suffix = (pc_q == 3'd0) ? 8'h02 : 8'h01;

    hqc_hash_msg_stream u_msg (
        .clk, .rst_n, .start(msg_start_q), .desc(active_desc),
        .scalar_data(kg_msg_scalar), .suffix(kg_msg_suffix),
        .msg_data(kg_msg_data), .msg_keep(kg_msg_keep),
        .msg_valid(kg_msg_valid), .msg_last(kg_msg_last),
        .msg_ready(kg_msg_ready), .busy(), .done()
    );

    logic [255:0] enc_seed_ek_q;
    logic [127:0] enc_m_q, enc_salt_q;
    logic [255:0] hash_ek_q;
    logic [511:0] k_theta_q;
    logic [255:0] dec_seed_dk_q;
    logic [127:0] dec_sigma_q, dec_m_q;
    logic [255:0] k_bar_q, k_dec_q;
    logic dec_reenc_q, fo_mismatch_q;
`ifdef HQC_FO_PIPELINE
    localparam bit FO_PIPELINE = 1;
`else
    localparam bit FO_PIPELINE = 0;
`endif
    wire fo_compare_fire;
    wire fo_pending_q;
    wire [7:0] fo_bad_q;
    logic [9:0] enc_msg_beat_q;
    logic [127:0] hh_buf_q, hh_next_buf_q;
    logic hh_buf_valid_q, hh_next_valid_q, hh_read_pending_q;
    logic [8:0] hh_issue_count_q;
    logic hh_word_pop;
    logic [2:0] hh_occupancy_after;
    wire [127:0] hh_head;
    wire hh_head_valid, hh_can_issue;
    logic [7:0] hj_v_prev_q;
    logic [63:0] enc_msg_data;
    logic [7:0] enc_msg_keep;
    logic enc_msg_valid, enc_msg_last;
    logic [63:0] enc_pipe_data_q;
    logic [7:0] enc_pipe_keep_q;
    logic [9:0] enc_pipe_beat_q;
    logic enc_pipe_valid_q, enc_pipe_last_q;
    logic enc_src_ready, enc_src_fire;
    logic [63:0] msg_data;
    logic [7:0] msg_keep;
    logic msg_valid, msg_last, msg_ready;

    always_comb begin
        enc_msg_data = '0;
        enc_msg_keep = 8'hff;
        enc_msg_valid = 1'b0;
        enc_msg_last = 1'b0;
        case (hash_state)
            EC_HH_RUN: begin
                if (enc_msg_beat_q < 4) begin
                    enc_msg_data = enc_seed_ek_q[64*enc_msg_beat_q +: 64];
                    enc_msg_valid = 1'b1;
                end else if (enc_msg_beat_q < 280) begin
                    enc_msg_data = enc_msg_beat_q[0] ? hh_head[127:64] : hh_head[63:0];
                    enc_msg_valid = hh_head_valid;
                end else if (enc_msg_beat_q == 280) begin
                    enc_msg_data = {48'd0, 8'h01, key_tail_byte_q};
                    enc_msg_keep = 8'h03;
                    enc_msg_valid = 1'b1;
                    enc_msg_last = 1'b1;
                end
            end
            EC_G_RUN: begin
                enc_msg_valid = (enc_msg_beat_q < 9);
                if (enc_msg_beat_q < 4)
                    enc_msg_data = hash_ek_q[64*enc_msg_beat_q +: 64];
                else if (enc_msg_beat_q < 6)
                    enc_msg_data = enc_m_q[64*(enc_msg_beat_q-4) +: 64];
                else if (enc_msg_beat_q < 8)
                    enc_msg_data = enc_salt_q[64*(enc_msg_beat_q-6) +: 64];
                else begin
                    enc_msg_data = 64'd0;
                    enc_msg_keep = 8'h01;
                    enc_msg_last = 1'b1;
                end
            end
            EC_H_RUN: begin
                enc_msg_valid = !dec_h_ready_q && (enc_msg_beat_q < (HQC51_BASELINE ? 4 : 5));
                if (enc_msg_beat_q < 4) begin
                    enc_msg_data = enc_seed_ek_q[64*enc_msg_beat_q +: 64];
                    enc_msg_last = HQC51_BASELINE && enc_msg_beat_q == 3;
                end
                else begin
                    enc_msg_data = 64'h01;
                    enc_msg_keep = 8'h01;
                    enc_msg_last = 1'b1;
                end
            end
            EC_R2_SAMPLE, EC_RNG_PREFILL: begin
                enc_msg_valid = (hash_state != EC_R2_SAMPLE || !rng_use_replay) &&
                                (enc_msg_beat_q < (HQC51_BASELINE ? 4 : 5));
                if (enc_msg_beat_q < 4) begin
                    enc_msg_data = k_theta_q[256 + 64*enc_msg_beat_q +: 64];
                    enc_msg_last = HQC51_BASELINE && enc_msg_beat_q == 3;
                end
                else begin
                    enc_msg_data = 64'h01;
                    enc_msg_keep = 8'h01;
                    enc_msg_last = 1'b1;
                end
            end
            DC_HH_RUN: begin
                if (enc_msg_beat_q < 4) begin
                    enc_msg_data = enc_seed_ek_q[64*enc_msg_beat_q +: 64];
                    enc_msg_valid = 1'b1;
                end else if (enc_msg_beat_q < 280) begin
                    enc_msg_data = enc_msg_beat_q[0] ? hh_head[127:64] : hh_head[63:0];
                    enc_msg_valid = hh_head_valid;
                end else if (enc_msg_beat_q == 280) begin
                    enc_msg_data = {48'd0, 8'h01, key_tail_byte_q};
                    enc_msg_keep = 8'h03;
                    enc_msg_valid = 1'b1;
                    enc_msg_last = 1'b1;
                end
            end
            DC_Y_PREP, DC_Y_SAMPLE, DC_Y_COPY, DC_Y_STOP: begin
                enc_msg_valid = !HQC51_BASELINE && (enc_msg_beat_q < 5);
                if (enc_msg_beat_q < 4)
                    enc_msg_data = dec_seed_dk_q[64*enc_msg_beat_q +: 64];
                else begin
                    enc_msg_data = 64'h01;
                    enc_msg_keep = 8'h01;
                    enc_msg_last = 1'b1;
                end
            end
            DC_HJ_RUN: begin
                if (enc_msg_beat_q < 4) begin
                    enc_msg_data = hash_ek_q[64*enc_msg_beat_q +: 64];
                    enc_msg_valid = 1'b1;
                end else if (enc_msg_beat_q < 6) begin
                    enc_msg_data = dec_sigma_q[64*(enc_msg_beat_q-4) +: 64];
                    enc_msg_valid = 1'b1;
                end else if (enc_msg_beat_q < 282) begin
                    enc_msg_data = enc_msg_beat_q[0] ? hh_head[127:64] : hh_head[63:0];
                    enc_msg_valid = hh_head_valid;
                end else if (enc_msg_beat_q == 282) begin
                    enc_msg_data = ct_uv_boundary_q;
                    enc_msg_valid = 1'b1;
                end else if (enc_msg_beat_q < 558) begin
                    if ((enc_msg_beat_q-283) & 1)
                        enc_msg_data = {hh_head[55:0], hj_v_prev_q};
                    else
                        enc_msg_data = hh_head[119:56];
                    enc_msg_valid = hh_head_valid;
                end else if (enc_msg_beat_q == 558) begin
                    enc_msg_data = ct_vs_boundary_q;
                    enc_msg_valid = 1'b1;
                end else if (enc_msg_beat_q == 559) begin
                    enc_msg_data = ct_salt_mid_q;
                    enc_msg_valid = 1'b1;
                end else if (enc_msg_beat_q == 560) begin
                    enc_msg_data = {48'd0, 8'h03, ct_salt_q[127:120]};
                    enc_msg_keep = 8'h03;
                    enc_msg_valid = 1'b1;
                    enc_msg_last = 1'b1;
                end
            end
            default: ;
        endcase
    end

    always_comb begin
        hh_word_pop = 1'b0;
        if (enc_src_fire) begin
            if ((hash_state == EC_HH_RUN || hash_state == DC_HH_RUN) &&
                enc_msg_beat_q >= 4 && enc_msg_beat_q < 280 && enc_msg_beat_q[0])
                hh_word_pop = 1'b1;
            else if (hash_state == DC_HJ_RUN && enc_msg_beat_q >= 6 &&
                     enc_msg_beat_q < 282 && enc_msg_beat_q[0])
                hh_word_pop = 1'b1;
            else if (hash_state == DC_HJ_RUN && enc_msg_beat_q >= 283 &&
                     enc_msg_beat_q < 558 && !((enc_msg_beat_q-283) & 1))
                hh_word_pop = 1'b1;
        end
    end

    assign enc_src_ready = !kg_flow && (!enc_pipe_valid_q || msg_ready);
    assign enc_src_fire = enc_msg_valid && enc_src_ready;

    always_comb begin
        if (!kg_flow) begin
            msg_data = enc_pipe_data_q;
            msg_keep = enc_pipe_keep_q;
            msg_valid = enc_pipe_valid_q;
            msg_last = enc_pipe_last_q;
            kg_msg_ready = 1'b0;
        end else begin
            msg_data = kg_msg_data;
            msg_keep = kg_msg_keep;
            msg_valid = kg_msg_valid;
            msg_last = kg_msg_last;
            kg_msg_ready = msg_ready;
        end
    end

    logic sp_start_q;
    wire sp_launch;
    logic [15:0] sp_sq_len;
    logic [63:0] sp_sq_data;
    logic sp_sq_valid, sp_sq_ready, sp_busy, sp_done;
    logic [8:0] hash_lane_q;
    logic [63:0] hash_low_q;
`ifdef HQC51_PARALLEL_H
    localparam bit PARALLEL_H=1'b1;
    logic [2:0] kg_h_msg_lane_q;
    logic kg_h_ready_q;
    wire kg_h_start=state_q==ST_Y_SAMPLE && sp_start_q;
    wire kg_h_msg_ready,kg_h_sq_valid,kg_h_sq_two;
    wire [63:0] kg_h_sq_data,kg_h_sq_hi;
`ifdef HQC51_PAIR_H
    // An early H may not move launch ahead of the public Y join slot.
    localparam logic [8:0] H_JOIN_AGE = 9'd472;
    logic [8:0] h_age_q;
    wire h_join_open = h_age_q == H_JOIN_AGE;
    always_ff @(posedge clk) begin
        if (!rst_n || kg_h_start) h_age_q <= '0;
        else if (!h_join_open) h_age_q <= h_age_q + 1'b1;
    end
`else
    wire h_join_open=1'b1;
`endif
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            kg_h_msg_lane_q <= '0;
            kg_h_ready_q <= 1'b0;
        end else if (kg_h_start) begin
            kg_h_msg_lane_q <= '0;
            kg_h_ready_q <= 1'b0;
        end else begin
            if (kg_h_msg_ready && kg_h_msg_lane_q<4)
                kg_h_msg_lane_q <= kg_h_msg_lane_q+1'b1;
            if (kg_h_sq_valid && hash_lane_q==9'd276) kg_h_ready_q <= 1'b1;
        end
    end
`ifdef HQC51_JOIN_INTEGRATED
    wire [7:0] join_addr;
    wire [127:0] join_data;
    assign kg_h_msg_ready=0;
    assign kg_h_sq_two=join_addr!=138;
    assign kg_h_sq_data=join_data[63:0];
    assign kg_h_sq_hi=join_data[127:64];
`else
    hqc_sponge_fast #(
`ifdef HQC51_PAIR_H
        .PAIR_ROUNDS(1),
`endif
`ifdef HQC51_WIDE_H
        .WIDE_SQUEEZE(1)
`else
        .WIDE_SQUEEZE(0)
`endif
    ) u_parallel_h (
        .clk,.rst_n,.start(kg_h_start),.domain(X_SHAKE),
        .msg_len_bytes(16'd32),.sq_len_bytes(16'd2209),
        .sq_continuous(1'b0),.sq_stop(1'b0),
        .msg_data(seed_ek[64*kg_h_msg_lane_q[1:0]+:64]),.msg_keep(8'hff),
        .msg_valid(kg_h_msg_lane_q<4),.msg_last(kg_h_msg_lane_q==3),
        .msg_ready(kg_h_msg_ready),.sq_data(kg_h_sq_data),.sq_valid(kg_h_sq_valid),
        .sq_data_hi(kg_h_sq_hi),.sq_two(kg_h_sq_two),
        .sq_ready(1'b1),.busy(),.done()
    );
`endif
`else
    localparam bit PARALLEL_H=1'b0;
    wire kg_h_ready_q=1'b1, kg_h_sq_valid=1'b0, kg_h_sq_two=1'b0;
    wire h_join_open=1'b1;
    wire [63:0] kg_h_sq_data='0, kg_h_sq_hi='0;
`endif
    wire kg_h_word_fire=kg_h_sq_valid || (state_q==ST_H_RUN && sp_sq_valid && sp_sq_ready);
    wire [63:0] kg_h_word=kg_h_sq_valid ? kg_h_sq_data : sp_sq_data;
    // A rate block can end on an unpaired lane. When a pair starts on an
    // odd global lane, its second lane becomes the next word's low half.
    wire [127:0] kg_h_pair=kg_h_sq_two && !hash_lane_q[0] ?
                           {kg_h_sq_hi,kg_h_word} : {kg_h_word,hash_low_q};
`ifndef SYNTHESIS
    wire tb_stall_y=1'b0;
    wire tb_stall_x=1'b0;
`endif
    logic sp_sq_continuous, sp_sq_stop;
    logic rng_capture_q, rng_r2_done_q;
    wire rng_mem_re, rng_mem_we, rng_capture_ready, rng_capture_done;
    wire [5:0] rng_mem_addr;
    wire [127:0] rng_mem_wdata;
    wire [63:0] rng_replay_data;
    wire rng_replay_valid;
`ifdef HQC51_R2_CAPTURE_TAP
    // Decaps already holds H, so its first 38 squeeze words can enter R2
    // directly while the capture engine counts (but does not write) them.
    localparam int R2_CAPTURE_WORDS = OMEGA_R/2;
    wire tap_r2 = retain_rebuilt_h;
    logic [6:0] tap_words_q;
    wire tap_prefill = tap_r2 && state_q == EC_RNG_PREFILL;
    wire tap_feed = tap_prefill && tap_words_q < 7'(R2_CAPTURE_WORDS);
    always_ff @(posedge clk) begin
        if (!rst_n || rng_capture_q) tap_words_q <= '0;
        else if (tap_feed && sp_sq_valid && sp_sq_ready) tap_words_q <= tap_words_q + 1'b1;
    end
`else
    localparam int R2_CAPTURE_WORDS = 0;
    wire tap_r2 = 1'b0;
    wire tap_prefill = 1'b0;
    wire tap_feed = 1'b0;
`endif
    wire rng_r2_phase = state_q == EC_H_RUN || state_q == EC_R2_SAMPLE || tap_prefill;
`ifdef HQC51_EARLY_R2_MUL
    localparam bit EARLY_R2_MUL=1'b1;
`else
    localparam bit EARLY_R2_MUL=1'b0;
`endif
    wire rng_e_phase = state_q == EC_E_CLEAR || state_q == EC_E_SAMPLE;
    wire rng_r1_phase = state_q == EC_R1_CLEAR || state_q == EC_R1_SAMPLE;
    wire rng_replay_enable = rng_use_replay &&
        ((rng_r2_phase && !tap_r2 && !rng_r2_done_q) || rng_e_phase || rng_r1_phase);
    wire rng_h_write = sp_sq_valid && (hash_lane_q[0] || hash_lane_q == 9'd276);
    wire rng_scalar_ready = state_q != EC_H_RUN || !rng_h_write;

    always_comb begin
        sp_sq_len = 16'd0;
        if (kg_flow) begin
            case (pc_q)
                3'd0: sp_sq_len = 16'd64;
                3'd1: sp_sq_len = 16'd0;
                default: sp_sq_len = 16'd2209;
            endcase
        end else begin
            case (hash_state)
                EC_HH_RUN: sp_sq_len = 16'd32;
                EC_G_RUN: sp_sq_len = 16'd64;
                EC_H_RUN: sp_sq_len = 16'd2209;
                DC_HH_RUN: sp_sq_len = 16'd32;
                DC_HJ_RUN: sp_sq_len = 16'd32;
                default: sp_sq_len = 16'd0;
            endcase
        end
    end

    assign sp_sq_continuous = (state_q == EC_RNG_PREFILL) ||
                              (kg_flow && (pc_q == 3'd1)) ||
                              ((op_mode_q == DECAPS) && !dec_reenc_q &&
                               (state_q >= DC_Y_PREP) && (state_q <= DC_Y_STOP)) ||
                              ((op_mode_q == DECAPS) && dec_reenc_q &&
                               (state_q >= EC_R2_SAMPLE) && (state_q <= EC_R1_STOP));
    assign sp_sq_stop = ((state_q == ST_X_STOP) || x_direct_arm || (state_q == EC_R1_STOP && !rng_use_replay) ||
                         (state_q == EC_RNG_PREFILL && rng_capture_done) ||
                         (state_q == DC_Y_STOP)) && sp_busy;

`ifdef HQC51_KEYGEN
    wire seed_owner = state_q == ST_V51_SEED;
    wire seed_start, seed_done, seed_msg_valid, seed_msg_last, seed_sq_ready;
    wire sponge_msg_ready, sponge_sq_valid;
    wire [15:0] seed_msg_len, seed_sq_len;
    wire [63:0] seed_msg_data;
    wire [7:0] seed_msg_keep;
    wire [255:0] seed_new_dk, seed_new_ek;
    wire [127:0] seed_new_sigma;
    hdom_e seed_domain;
    hqc51_seed_expand u_seed (
        .clk, .rst_n, .start(start_accept && mode != ENCAPS), .seed_kem(seed), .busy(), .done(seed_done),
        .seed_pke(), .seed_dk(seed_new_dk), .seed_ek(seed_new_ek), .sigma(seed_new_sigma),
        .sp_start(seed_start), .sp_domain(seed_domain),
        .sp_msg_len(seed_msg_len), .sp_sq_len(seed_sq_len),
        .sp_msg_data(seed_msg_data), .sp_msg_keep(seed_msg_keep),
        .sp_msg_valid(seed_msg_valid), .sp_msg_last(seed_msg_last),
        .sp_msg_ready(seed_owner && sponge_msg_ready), .sp_sq_data,
        .sp_sq_valid(seed_owner && sponge_sq_valid), .sp_sq_ready(seed_sq_ready)
    );
    assign msg_ready = !seed_owner && sponge_msg_ready;
    assign sp_sq_valid = !seed_owner && sponge_sq_valid;
    assign sp_launch = seed_owner ? seed_start : sp_start_q;
    hqc_sponge_fast u_sponge (
`ifdef HQC51_JOIN_INTEGRATED
        .join_start(kg_h_start),.secret_seed(seed_dk),.public_seed(seed_ek),
        .join_h_we(kg_h_sq_valid),.join_h_addr(join_addr),.join_h_data(join_data),
`endif
        .clk, .rst_n, .start(sp_launch),
        .domain(seed_owner ? seed_domain : active_desc.hash_domain),
        .msg_len_bytes(seed_owner ? seed_msg_len : active_desc.length),
        .sq_len_bytes(seed_owner ? seed_sq_len : sp_sq_len),
        .sq_continuous(!seed_owner && sp_sq_continuous), .sq_stop(!seed_owner && sp_sq_stop),
        .msg_data(seed_owner ? seed_msg_data : msg_data),
        .msg_keep(seed_owner ? seed_msg_keep : msg_keep),
        .msg_valid(seed_owner ? seed_msg_valid : msg_valid),
        .msg_last(seed_owner ? seed_msg_last : msg_last), .msg_ready(sponge_msg_ready),
        .sq_data(sp_sq_data), .sq_valid(sponge_sq_valid),
        .sq_ready(seed_owner ? seed_sq_ready : sp_sq_ready), .busy(sp_busy), .done(sp_done)
    );
`else
    assign sp_launch = sp_start_q;
    hqc_sponge_fast u_sponge (
        .clk, .rst_n, .start(sp_launch), .domain(active_desc.hash_domain),
        .msg_len_bytes(active_desc.length), .sq_len_bytes(sp_sq_len),
        .sq_continuous(sp_sq_continuous), .sq_stop(sp_sq_stop),
        .msg_data, .msg_keep, .msg_valid, .msg_last, .msg_ready,
        .sq_data(sp_sq_data), .sq_valid(sp_sq_valid), .sq_ready(sp_sq_ready),
        .busy(sp_busy), .done(sp_done)
    );
`endif

    logic samp_start_q;
    logic [63:0] samp_rand_data;
    logic samp_rand_valid, samp_rand_ready;
    logic [3:0] samp_idx_re;
`ifdef HQC_KEM_DIRECT_INDEX
    wire final_idx_valid;
    wire [6:0] final_idx_addr;
    wire [LOGN-1:0] final_idx_data;
`endif
    logic [27:0] samp_idx_raddr_flat;
    logic [4*LOGN-1:0] samp_idx_rdata_flat;
    logic [3:0] samp_idx_rvalid;
    logic [15:0] samp_rand_bytes_used;
    logic samp_busy, samp_done;
`ifdef HQC_DENSE_SUPPORT
    localparam bit DENSE_SUPPORT = 1;
`else
    localparam bit DENSE_SUPPORT = 0;
`endif
    wire [127:0] dense_support_data;
    wire dense_support_valid;
`ifdef HQC_FOLD_DENSE_ERROR
    localparam bit FOLD_DENSE_ERROR = 1;
`else
    localparam bit FOLD_DENSE_ERROR = 0;
`endif
    wire [127:0] fold_encoded_word;
    wire fold_encoded_valid;
    logic [7:0] dense_issue_q, dense_addr_q;
    wire dense_active = DENSE_SUPPORT &&
        (state_q == ST_SCAT_IDX_REQ || state_q == ST_SCAT_MEM_WAIT ||
         state_q == EC_E_SCAT_REQ || state_q == EC_E_SCAT_MEM ||
         state_q == EC_R1_SCAT_REQ || state_q == EC_R1_SCAT_MEM);
    wire fold_error = FOLD_DENSE_ERROR &&
                      (state_q == EC_E_SCAT_REQ || state_q == EC_E_SCAT_MEM);
`ifdef HQC51_PUBLIC_SUPPORT2
    wire public_dense_owner = rng_use_replay && dense_active &&
        (state_q == EC_E_SCAT_REQ || state_q == EC_E_SCAT_MEM ||
         state_q == EC_R1_SCAT_REQ || state_q == EC_R1_SCAT_MEM);
    wire packed_valid, bitmap_dense_valid;
    wire [7:0] packed_addr;
    wire [127:0] packed_data, bitmap_dense_data;
    logic public_dense_valid_q;
    logic [127:0] public_dense_data_q;
`endif
    wire dense_re = dense_active && dense_issue_q < (fold_error ? 8'd138 : 8'(WORDS))
`ifdef HQC51_PUBLIC_SUPPORT2
        && (!public_dense_owner || packed_valid)
`endif
        ;
    wire direct_r1_read;
    wire [7:0] direct_r1_addr;
    wire dense_last = dense_support_valid && dense_addr_q == (fold_error ? 8'd137 : 8'(WORDS-1));
    always_ff @(posedge clk) begin
        if (!rst_n || !dense_active) dense_issue_q <= '0;
        else if (dense_re) begin
            dense_addr_q <= dense_issue_q;
            dense_issue_q <= dense_issue_q + 1'b1;
        end
    end
    samp_e sampler_type;
    logic [6:0] sampler_weight;

    assign sampler_type = ((op_mode_q == ENCAPS) ||
                           (op_mode_q == DECAPS && dec_reenc_q)) ?
                          S_SUPPORT2 : S_SUPPORT1;
    assign sampler_weight = (sampler_type == S_SUPPORT2) ? OMEGA_R[6:0] : OMEGA[6:0];

`ifdef HQC51_PUBLIC_R2
    wire public_r2_owner = rng_use_replay && (rng_r2_phase
`ifdef HQC51_PUBLIC_SUPPORT2
        || rng_e_phase || rng_r1_phase
`endif
        );
    logic r2_high_pending_q;
    logic [31:0] r2_high_q;
    wire r2_ready,r2_busy,r2_done,r2_idx_valid;
    wire [6:0] r2_idx_addr,bitmap_idx_addr;
    wire [14:0] r2_idx_data;
    wire [LOGN-1:0] bitmap_idx_data;
    wire bitmap_ready,bitmap_busy,bitmap_done,bitmap_idx_valid;
    wire [15:0] bitmap_bytes_used;
`ifdef HQC51_PUBLIC_SUPPORT2
    wire [15*OMEGA_R-1:0] retained_slots;
    wire [OMEGA_R-1:0] retained_repairs;
    wire dense_word_valid;
    wire [9:0] dense_word_addr;
    wire [31:0] dense_word_data;
    hqc51_dense_support_public #(.RETAINED(1)) u_public_dense (
        .clk,.rst_n,.start(r2_idx_valid && r2_idx_addr==0 && (rng_e_phase || rng_r1_phase)),
        .index_valid(1'b0),.index_data(15'd0),.retained_slots,.retained_repairs,
        .index_ready(),.busy(),.word_valid(dense_word_valid),.done(),
        .word_addr(dense_word_addr),.word_data(dense_word_data));
    hqc51_dense_support_pack128 u_public_pack (
        .clk,.rst_n,.word_valid(dense_word_valid),.word_addr(dense_word_addr),
        .word_data(dense_word_data),.packed_valid,.packed_addr,.packed_data);
    // Align with the synchronous encoded-word read used by e folding.
    always_ff @(posedge clk) begin
        public_dense_valid_q<=rst_n && public_dense_owner && dense_re;
        if (public_dense_owner && dense_re) public_dense_data_q<=packed_data;
    end
    assign dense_support_valid=public_dense_owner ? public_dense_valid_q : bitmap_dense_valid;
    assign dense_support_data=public_dense_owner ? public_dense_data_q : bitmap_dense_data;
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n && public_dense_owner && dense_re)
        assert (packed_addr==dense_issue_q) else $fatal(1,"Public dense packet missing or out of order");
`endif
`endif
    wire r2_take_low=public_r2_owner && !r2_high_pending_q && samp_rand_valid && r2_ready;
    always_ff @(posedge clk) begin
        if (!rst_n || !public_r2_owner) r2_high_pending_q<=0;
        else if (r2_take_low) begin
            r2_high_pending_q<=1;
            r2_high_q<=samp_rand_data[63:32];
        end else if (r2_high_pending_q && r2_ready) r2_high_pending_q<=0;
    end
    hqc_support2_public_scan #(.WEIGHT(OMEGA_R),.STREAM_RETIRE(1),.SINGLE_PREFETCH(1)) u_public_r2(
        .clk,.rst_n,.start(public_r2_owner && samp_start_q),
        .rand_word(r2_high_pending_q ? r2_high_q : samp_rand_data[31:0]),
        .rand_valid(public_r2_owner && (r2_high_pending_q || samp_rand_valid)),
        .rand_ready(r2_ready),.busy(r2_busy),.done(r2_done),
        .idx_valid(r2_idx_valid),.idx_addr(r2_idx_addr),.idx_data(r2_idx_data)
`ifdef HQC51_PUBLIC_SUPPORT2
        ,.retained_slots,.retained_repairs
`endif
    );
    assign samp_rand_ready=public_r2_owner ? (r2_ready && !r2_high_pending_q) : bitmap_ready;
    assign samp_busy=public_r2_owner ? r2_busy : bitmap_busy;
    assign samp_done=public_r2_owner ? r2_done : bitmap_done;
    assign samp_rand_bytes_used=public_r2_owner ? 16'(4*OMEGA_R) : bitmap_bytes_used;
    assign final_idx_valid=public_r2_owner ? r2_idx_valid : bitmap_idx_valid;
    assign final_idx_addr=public_r2_owner ? r2_idx_addr : bitmap_idx_addr;
    assign final_idx_data=public_r2_owner ? LOGN'(r2_idx_data) : bitmap_idx_data;
`ifndef SYNTHESIS
    initial assert (N==17669 && OMEGA_R==76 && LOGN==15)
        else $fatal(1,"Public r2 replacement requires HQC v5.1 HQC-1");
    logic [6:0] r2_replay_count_q;
    always @(posedge clk) begin
        if (!rst_n || (public_r2_owner && samp_start_q)) r2_replay_count_q<=0;
        else if (r2_take_low) r2_replay_count_q<=r2_replay_count_q+1'b1;
        if (rst_n && r2_done) begin
            assert (public_r2_owner && !r2_high_pending_q && r2_replay_count_q==7'd38)
                else $fatal(1,"Public r2 replay word boundary changed");
            if (rng_r2_phase) $display("HQC51 PUBLIC R2 HANDOFF: 38 words");
        end
    end
`endif
`endif

`ifdef HQC_RANGE_PIPELINE
    (* keep_hierarchy = "yes" *)
`endif
    wire support1_flush_committed;
    hqc_sampler_fast #(.N(N), .LOGN(LOGN), .MAX_W(MAX_SUPPORT_WEIGHT),
`ifdef HQC_RANGE_PIPELINE
        .RANGE_PIPELINE(1)
`else
        .RANGE_PIPELINE(0)
`endif
`ifdef HQC51_SUPPORT1_SPECIALIZE
        ,.SUPPORT1_ONLY(1)
`endif
`ifdef HQC_KEM_SINGLE_INDEX_SCAN
        ,.SINGLE_INDEX_SCAN(1)
`endif
    ) u_sampler (
        .clk, .rst_n, .support1_flush_committed,
`ifdef HQC51_PUBLIC_SUPPORT2
        .stype(S_SUPPORT1), .weight(OMEGA[6:0]),
`else
        .stype(sampler_type), .weight(sampler_weight),
`endif
        .rand_data(samp_rand_data), .rand_last(1'b0),
        .idx_re(samp_idx_re), .idx_raddr_flat(samp_idx_raddr_flat),
`ifdef HQC51_PUBLIC_R2
        .start(!public_r2_owner && samp_start_q),
        .rand_valid(!public_r2_owner && samp_rand_valid), .rand_ready(bitmap_ready),
        .final_idx_valid(bitmap_idx_valid), .final_idx_addr(bitmap_idx_addr), .final_idx_data(bitmap_idx_data),
        .rand_bytes_used(bitmap_bytes_used), .busy(bitmap_busy), .done(bitmap_done),
`else
        .start(samp_start_q), .rand_valid(samp_rand_valid), .rand_ready(samp_rand_ready),
`ifdef HQC_KEM_DIRECT_INDEX
        .final_idx_valid, .final_idx_addr, .final_idx_data,
`endif
        .rand_bytes_used(samp_rand_bytes_used), .busy(samp_busy), .done(samp_done),
`endif
        .idx_rdata_flat(samp_idx_rdata_flat), .idx_rvalid(samp_idx_rvalid)
`ifdef HQC_DENSE_SUPPORT
`ifdef HQC51_PUBLIC_SUPPORT2
        , .dense_re(dense_re && !public_dense_owner), .dense_addr(dense_issue_q),
        .dense_data(bitmap_dense_data), .dense_valid(bitmap_dense_valid)
`else
        , .dense_re(dense_re || direct_r1_read),
        .dense_addr(direct_r1_read ? direct_r1_addr : dense_issue_q),
        .dense_data(dense_support_data), .dense_valid(dense_support_valid)
`endif
`endif
    );
`ifndef HQC_DENSE_SUPPORT
    assign dense_support_data = '0;
    assign dense_support_valid = 1'b0;
`endif

    logic [63:0] previous_raw_q;
    logic [2:0] y_byte_offset_q;
    logic [15:0] y_rand_bytes_used_q, x_rand_bytes_used_q;
    logic y_tail_replayed_q;
    logic [31:0] support_raw_hi_q;
    logic [31:0] support_aligned_hi_q;
    logic support_replay_word_q;
    logic support_sample_done_q;
    logic [1:0] support_id_q;

    function automatic logic [63:0] align_random_word(
        input logic [63:0] previous_word,
        input logic [63:0] current_word,
        input logic [2:0] offset
    );
        case (offset)
            3'd0: align_random_word = current_word;
            3'd1: align_random_word = (previous_word >> 8)  | (current_word << 56);
            3'd2: align_random_word = (previous_word >> 16) | (current_word << 48);
            3'd3: align_random_word = (previous_word >> 24) | (current_word << 40);
            3'd4: align_random_word = (previous_word >> 32) | (current_word << 32);
            3'd5: align_random_word = (previous_word >> 40) | (current_word << 24);
            3'd6: align_random_word = (previous_word >> 48) | (current_word << 16);
            default: align_random_word = (previous_word >> 56) | (current_word << 8);
        endcase
    endfunction

    wire [63:0] raw_random_word = rng_use_replay ? rng_replay_data : sp_sq_data;
    wire raw_random_fire = rng_use_replay ?
        (rng_replay_valid && samp_rand_ready && !(rng_r1_phase && support_replay_word_q)) :
        (sp_sq_valid && sp_sq_ready);
`ifdef HQC51_S1_LOOKAHEAD
    localparam bit S1_LOOKAHEAD=1'b1;
`else
    localparam bit S1_LOOKAHEAD=1'b0;
`endif
    wire s1_raw_consume = samp_rand_valid && samp_rand_ready &&
                          (state_q==ST_Y_SAMPLE || state_q==ST_X_SAMPLE);
    wire s1_raw_valid,s1_raw_ready;
    // The capture tap can only address the R2 scanner in the public-R2
    // preset. Keep bitmap commit readiness out of capture control.
`ifdef HQC51_PUBLIC_R2
    wire tap_sink_ready = r2_ready && !r2_high_pending_q;
`else
    wire tap_sink_ready = samp_rand_ready;
`endif
    wire [63:0] s1_raw_word;
    if (S1_LOOKAHEAD) begin : g_s1_lookahead
        logic [1:0] rd_q,wr_q;
        logic [2:0] count_q;
        (* ram_style="distributed" *) logic [63:0] words[0:3];
        wire active = state_q==ST_Y_SAMPLE || state_q==ST_Y_COPY || state_q==ST_X_SAMPLE;
        wire push = active && sp_sq_valid && sp_sq_ready;
        assign s1_raw_valid = count_q!=0;
        assign s1_raw_ready = count_q<4;
        assign s1_raw_word = words[rd_q];
        always_ff @(posedge clk) if (push) words[wr_q] <= sp_sq_data;
        // Keep the queue across the Y-to-X join. Only a finished X may
        // discard words, after the last consumer of this SHAKE stream.
        always_ff @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin rd_q<='0; wr_q<='0; count_q<='0; end
            else if (!active) begin rd_q<='0; wr_q<='0; count_q<='0; end
            else begin
                if (push) wr_q <= wr_q+1'b1;
                if (s1_raw_consume) rd_q <= rd_q+1'b1;
                case ({push,s1_raw_consume})
                    2'b10: count_q <= count_q+1'b1;
                    2'b01: count_q <= count_q-1'b1;
                    default: ;
                endcase
            end
        end
`ifndef SYNTHESIS
        always @(posedge clk) if (rst_n && active)
            assert (count_q<=4 && (!s1_raw_consume || s1_raw_valid) && (!push || s1_raw_ready))
                else $fatal(1,"Support1 lookahead buffer underflow or overflow");
`endif
    end else begin : g_s1_no_lookahead
        assign s1_raw_valid = sp_sq_valid;
        assign s1_raw_word = sp_sq_data;
        assign s1_raw_ready = samp_rand_ready;
    end
    always_comb begin
        samp_rand_data = sp_sq_data;
        samp_rand_valid = 1'b0;
        sp_sq_ready = 1'b0;
        case (state_q)
            ST_HI_RUN, ST_H_RUN, EC_HH_RUN, EC_G_RUN, EC_H_RUN,
            DC_HH_RUN, DC_HJ_RUN:
                sp_sq_ready = 1'b1;
            ST_Y_SAMPLE: begin
                samp_rand_data = s1_raw_word;
                samp_rand_valid = s1_raw_valid;
                sp_sq_ready = s1_raw_ready;
            end
            ST_Y_COPY: if (S1_LOOKAHEAD) sp_sq_ready = s1_raw_ready;
            ST_X_SAMPLE: begin
                samp_rand_data = align_random_word(previous_raw_q, s1_raw_word,
                                                   y_byte_offset_q);
                samp_rand_valid = s1_raw_valid;
                sp_sq_ready = s1_raw_ready;
            end
            EC_R2_SAMPLE: begin
                samp_rand_data = sp_sq_data;
                samp_rand_valid = !tap_r2 && sp_sq_valid;
                sp_sq_ready = !tap_r2 && samp_rand_ready;
            end
            EC_E_CLEAR, EC_E_SAMPLE: begin
                samp_rand_data = SUPPORT_HALF_WORD ? {sp_sq_data[31:0], support_raw_hi_q} : sp_sq_data;
                samp_rand_valid = sp_sq_valid;
                sp_sq_ready = samp_rand_ready;
            end
            EC_R1_CLEAR, EC_R1_SAMPLE: begin
                if (support_replay_word_q) begin
                    samp_rand_data = {support_raw_hi_q, support_aligned_hi_q};
                    samp_rand_valid = 1'b1;
                end else begin
                    samp_rand_data = sp_sq_data;
                    samp_rand_valid = sp_sq_valid;
                    sp_sq_ready = samp_rand_ready;
                end
            end
            DC_Y_PREP, DC_Y_SAMPLE, DC_Y_COPY: begin
                samp_rand_data = sp_sq_data;
                samp_rand_valid = sp_sq_valid;
                sp_sq_ready = samp_rand_ready;
            end
            EC_RNG_PREFILL: begin
                sp_sq_ready = rng_capture_ready && (!tap_feed || tap_sink_ready);
                samp_rand_valid = tap_feed && rng_capture_ready && sp_sq_valid;
            end
            default: ;
        endcase
        if (rng_replay_enable) begin
            sp_sq_ready = state_q == EC_H_RUN;
            if (!(rng_r1_phase && support_replay_word_q)) begin
                samp_rand_data = rng_e_phase && SUPPORT_HALF_WORD ?
                    {rng_replay_data[31:0], support_raw_hi_q} : rng_replay_data;
                samp_rand_valid = rng_replay_valid;
            end
        end
        if (dc_hj_codec_q) sp_sq_ready = 1'b1;
`ifndef SYNTHESIS
        if ((tb_stall_y && state_q==ST_Y_SAMPLE) || (tb_stall_x && state_q==ST_X_SAMPLE)) begin
            samp_rand_valid=1'b0;
            sp_sq_ready=1'b0;
        end
`endif
    end

    logic [3:0] y_idx_we;
    logic [6:0] y_idx_waddr [0:3];
    logic [LOGN-1:0] y_idx_wdata [0:3];
    logic mul_idx_re;
    logic [3:0] mul_idx_group;
    wire [LOGN-1:0] y_idx_rdata [0:7];
    logic [7:0] y_idx_rvalid;

    hqc_mul_idx_store8 #(.DATA_W(LOGN)) u_y_idx (
        .clk,
        .rst(!rst_n),
        .wr_valid(y_idx_we),
        .wr_addr(y_idx_waddr),
        .wr_data(y_idx_wdata),
        .rd_en(mul_idx_re),
        .rd_group(mul_idx_group),
        .rd_data(y_idx_rdata),
        .rd_valid(y_idx_rvalid)
    );

    logic [6:0] copy_req_q, copy_rsp_q;
    logic copy_state;
    assign copy_state = (state_q == ST_Y_COPY) || (state_q == EC_R2_COPY) ||
                        (state_q == DC_Y_COPY);

`ifdef HQC_KEM_DIRECT_INDEX
    localparam bit DIRECT_INDEX = 1;
    wire direct_index_owner = state_q == ST_Y_SAMPLE || state_q == DC_Y_SAMPLE ||
        state_q == EC_R2_SAMPLE || tap_prefill || (rng_use_replay && state_q == EC_H_RUN);
    wire direct_index_issue = direct_index_owner && final_idx_valid;
`ifdef HQC_KEM_INDEX_COMMIT_PIPE
    logic direct_index_we;
    logic [6:0] direct_index_waddr;
    logic [LOGN-1:0] direct_index_wdata;
    // The existing copy-state edge can retire the last queued commit.
    always_ff @(posedge clk) begin
        direct_index_we <= rst_n && direct_index_issue;
        if (direct_index_issue) begin
            direct_index_waddr <= final_idx_addr;
            direct_index_wdata <= final_idx_data;
        end
    end
`else
    wire direct_index_we = direct_index_issue;
    wire [6:0] direct_index_waddr = final_idx_addr;
    wire [LOGN-1:0] direct_index_wdata = final_idx_data;
`endif
`ifndef SYNTHESIS
    logic [OMEGA_R-1:0] direct_seen_q;
    initial $display("DIRECT INDEX WRITES ACTIVE");
    always @(posedge clk) begin
        if (!rst_n || samp_start_q) direct_seen_q <= '0;
        else if (direct_index_we) begin
            assert (direct_index_waddr < sampler_weight && !direct_seen_q[direct_index_waddr] &&
                !mul_idx_re) else $fatal(1, "Illegal finalized index write addr=%0d weight=%0d overlap=%b",
                    direct_index_waddr, sampler_weight, mul_idx_re);
            direct_seen_q[direct_index_waddr] <= 1'b1;
        end
        if (rst_n && copy_state) begin
            assert ($countones(direct_seen_q) + int'(direct_index_we) == int'(sampler_weight))
                else $fatal(1, "Direct index handoff has missing or extra indices");
            $display("DIRECT INDEX HANDOFF %0d", $countones(direct_seen_q) + int'(direct_index_we));
        end
    end
`endif
`else
    localparam bit DIRECT_INDEX = 0;
`endif
    always_comb begin
        for (int lane = 0; lane < 4; lane++) begin
`ifdef HQC_KEM_DIRECT_INDEX
            y_idx_we[lane] = direct_index_we && direct_index_waddr[1:0] == 2'(lane);
            y_idx_waddr[lane] = direct_index_waddr;
            y_idx_wdata[lane] = direct_index_wdata;
`else
            y_idx_we[lane] = copy_state && samp_idx_rvalid[lane];
            y_idx_waddr[lane] = copy_rsp_q + lane;
            y_idx_wdata[lane] = samp_idx_rdata_flat[lane*LOGN +: LOGN];
`endif
        end
    end

    logic codec_start_q;
    logic codec_input_pending_q, codec_done_q;
    logic [7:0] codec_addr_q;
    logic [127:0] dec_codec_word_q;
    logic [7:0] dec_codec_read_addr_q, dec_codec_word_addr_q;
    logic dec_codec_read_pending_q, dec_codec_input_pending_q;
    logic codec_in_ready, codec_out_valid, codec_out_last, codec_out_ready;
    logic [127:0] codec_out_word;
    logic [15:0] codec_out_keep;
    logic codec_busy, codec_done;
`ifdef HQC_RESIDUAL_QUEUE
    localparam bit RESIDUAL_QUEUE = 1;
`else
    localparam bit RESIDUAL_QUEUE = 0;
`endif
    wire [127:0] dec_codec_payload;
    wire dec_codec_payload_valid, dec_codec_payload_last, dec_codec_can_issue;

`ifdef HQC51_KEYGEN
    hqc_codec_hybrid_kem #(.HQC51(1)) u_codec (
`elsif HQC_CODEC_HYBRID
    hqc_codec_hybrid_kem u_codec (
`else
    hqc_codec_fast u_codec (
`endif
        .clk, .rst_n, .start(codec_start_q),
        .decode((state_q == DC_CODEC_START) || (state_q == DC_CODEC_FEED)),
        .in_word((state_q == DC_CODEC_START || state_q == DC_CODEC_FEED) ?
                 dec_codec_payload : enc_m_q), .in_keep(16'hffff),
        .in_valid((state_q == DC_CODEC_START || state_q == DC_CODEC_FEED) ?
                  dec_codec_payload_valid : codec_input_pending_q),
        .in_last((state_q == DC_CODEC_START || state_q == DC_CODEC_FEED) ?
                 dec_codec_payload_last : 1'b1), .in_ready(codec_in_ready),
        .out_word(codec_out_word), .out_keep(codec_out_keep),
        .out_valid(codec_out_valid), .out_last(codec_out_last),
        .out_ready(codec_out_ready), .uncorrectable(),
        .busy(codec_busy), .done(codec_done)
    );
    always_comb begin
        codec_out_ready = 1'b0;
        case (state_q)
            EC_R2_SAMPLE: codec_out_ready = !rng_mem_re;
            EC_R2_COPY, EC_CODEC_WAIT: codec_out_ready = 1'b1;
            EC_RNG_PREFILL: codec_out_ready = !rng_mem_we;
            EC_H_RUN: codec_out_ready = rng_use_replay && rng_scalar_ready && !rng_mem_re;
            DC_CODEC_START, DC_CODEC_FEED: codec_out_ready = 1'b1;
            default: ;
        endcase
    end

    mem_owner_e mem_owner;
    vec_slot_e mem_seq_slot, mem_result_slot, mem_mul_slot;
    logic [7:0] mem_seq_addr, mem_result_addr;
    logic mem_seq_we, mem_seq_re, mem_result_re, mem_mul_prepare, mem_mul_ready;
    logic [127:0] mem_seq_wdata, mem_seq_wdata_legacy, mem_seq_rdata, mem_result_rdata;
    logic [12:0] mem_seq_write_source;
    logic mem_seq_rvalid, mem_result_rvalid;
    vec_slot_e mem_compare_slot;
    logic [7:0] mem_compare_addr;
    logic mem_compare_re, mem_compare_rvalid;
    logic [127:0] mem_compare_rdata;
`ifdef HQC_PACK_RESULTS
    localparam bit PACK_RESULTS = 1;
`else
    localparam bit PACK_RESULTS = 0;
`endif
`ifdef HQC_DIRECT_RESIDUAL
    localparam bit DIRECT_RESIDUAL = 1;
`else
    localparam bit DIRECT_RESIDUAL = 0;
`endif
    wire codec_mem_re = dc_hj_codec_q ? mem_compare_re : mem_seq_re;
    initial if (EARLY_REJECT_HASH && (!COPY_MUL_OVERLAP || !DIRECT_RESIDUAL || HASH_MUL_OVERLAP))
        $error("Early rejection hash requires the v5.1 direct residual copy-overlap schedule");
    wire codec_mem_rvalid = dc_hj_codec_q ? mem_compare_rvalid : mem_seq_rvalid;
    wire [127:0] codec_mem_rdata = dc_hj_codec_q ? mem_compare_rdata : mem_seq_rdata;
    logic [7:0] mem_mul_re, mem_mul_rvalid;
    logic [5:0] mem_mul_row [0:7];
    wire [127:0] mem_mul_rdata [0:7];
    logic mem_owner_conflict;
    logic [6:0] mem_slot_loaded;

    always_comb begin
        hh_occupancy_after = {2'b0, hh_buf_valid_q} +
                             {2'b0, hh_next_valid_q} +
                             {2'b0, mem_seq_rvalid};
    end

    if (VECTOR_READ_AHEAD != 0) begin : g_hash_credits
        wire active = hash_state == EC_HH_RUN || hash_state == DC_HH_RUN ||
                      hash_state == DC_HJ_RUN;
        (* ram_style = "distributed" *) logic [127:0] queue_mem [0:3];
        logic [1:0] rd_q, wr_q;
        logic [2:0] used_q, reserved_q;
        // A credit covers a word from request until both halves are consumed.
        assign hh_can_issue = reserved_q < 4 || hh_word_pop;
        assign hh_head = queue_mem[rd_q];
        assign hh_head_valid = used_q != 0;
        always_ff @(posedge clk)
            if (rst_n && active && mem_seq_rvalid)
                queue_mem[wr_q] <= mem_seq_rdata;
        always_ff @(posedge clk) begin
            if (!rst_n || !active) begin
                rd_q <= '0;
                wr_q <= '0;
                used_q <= '0;
                reserved_q <= '0;
            end else begin
                if (mem_seq_rvalid) wr_q <= wr_q + 1'b1;
                if (hh_word_pop) rd_q <= rd_q + 1'b1;
                case ({mem_seq_rvalid, hh_word_pop})
                    2'b10: used_q <= used_q + 1'b1;
                    2'b01: used_q <= used_q - 1'b1;
                    default: ;
                endcase
                case ({mem_seq_re, hh_word_pop})
                    2'b10: reserved_q <= reserved_q + 1'b1;
                    2'b01: reserved_q <= reserved_q - 1'b1;
                    default: ;
                endcase
`ifndef SYNTHESIS
                assert (used_q <= reserved_q && reserved_q <= 4 &&
                        (!mem_seq_rvalid || used_q < reserved_q))
                    else $fatal(1, "hash read credit mismatch");
`endif
            end
        end
    end else begin : g_hash_legacy
        assign hh_can_issue = (!hh_read_pending_q || mem_seq_rvalid) &&
                              hh_occupancy_after < 2;
        assign hh_head = hh_buf_q;
        assign hh_head_valid = hh_buf_valid_q;
    end

    // H commits a 128-bit word every second squeeze beat. Replay takes
    // idle scalar slots, never the multiplier's B-port return network.
    hqc_rand_replay128 #(.RAW_WORDS(SUPPORT_RAW_WORDS),.BYPASS_WORDS(R2_CAPTURE_WORDS)) u_rng_replay (
        .clk,.rst_n,.capture_start(rng_capture_q),.capture_data(sp_sq_data),
        .bypass_prefix(tap_r2),
        .capture_valid(state_q == EC_RNG_PREFILL && sp_sq_valid && (!tap_feed || tap_sink_ready)),
        .capture_ready(rng_capture_ready),.capture_done(rng_capture_done),
        .replay_enable(rng_replay_enable),.replay_data(rng_replay_data),
        .replay_valid(rng_replay_valid),
        .replay_ready(samp_rand_ready && !(rng_r1_phase && support_replay_word_q)),
        .mem_issue_ready(rng_scalar_ready),
        .mem_we(rng_mem_we),.mem_re(rng_mem_re),.mem_addr(rng_mem_addr),
        .mem_wdata(rng_mem_wdata),
        .mem_rvalid(mem_seq_rvalid), .mem_rdata(mem_seq_rdata)
    );

    hqc_kem_mem128 #(.IMMUTABLE_V_DUAL_READ(DIRECT_RESIDUAL)) u_mem (
        .clk, .rst(!rst_n || !vectors_ready), .owner(mem_owner),
`ifdef HQC_SDP_VECTORS
`ifdef HQC_VECTOR_QUAD
        .clk_fast(clk_quad), .rst_fast(rst_quad),
        .clk_snapshot,.clk_return_lo,
`else
        .clk_fast, .rst_fast,
`endif
`endif
        .seq_slot(mem_seq_slot), .seq_addr(mem_seq_addr), .seq_we(mem_seq_we),
        .seq_re(mem_seq_re), .seq_wdata(mem_seq_wdata), .seq_rdata(mem_seq_rdata),
        .seq_rvalid(mem_seq_rvalid), .result_slot(mem_result_slot),
        .result_addr(mem_result_addr), .result_re(!PACK_RESULTS && mem_result_re),
        .result_rdata(mem_result_rdata), .result_rvalid(mem_result_rvalid),
        .compare_slot(mem_compare_slot), .compare_addr(mem_compare_addr),
        .compare_re(mem_compare_re), .compare_rdata(mem_compare_rdata),
        .compare_rvalid(mem_compare_rvalid),
        .mul_slot(mem_mul_slot), .mul_prepare(mem_mul_prepare), .mul_ready(mem_mul_ready),
        .mul_bank_re(mem_mul_re), .mul_bank_row(mem_mul_row),
        .mul_bank_rdata(mem_mul_rdata), .mul_bank_rvalid(mem_mul_rvalid),
        .owner_conflict(mem_owner_conflict),
        .slot_loaded(mem_slot_loaded), .key_stream_valid(key_valid), .key_stream_ready(),
        .ct_stream_valid(ct_valid), .ct_stream_ready()
    );

    logic mul_start_q, mul_busy, mul_done;
    logic mul_result_we;
    logic [7:0] mul_result_waddr;
    logic [127:0] mul_result_wdata;
    wire mul_preview_valid;
    wire [7:0] mul_preview_addr;
    logic u_stream_seen_q, enc_mul_phase_q;
    wire kg_stream_run = state_q == ST_MUL_RUN;
`ifdef HQC51_FO_RETIRE
    initial if (!DENSE_SUPPORT || !PACK_RESULTS || !FO_PIPELINE ||
                !FOLD_DENSE_ERROR || VECTOR_READ_AHEAD != 2)
        $error("FO retirement requires packed output, folded errors, pipelined FO and C3 reads");
    // The host U and V regions hold r1 and encode(m)^e during Decaps.
    // Final-group retirement compares and replaces each word once.
    wire fo_u_stream = op_mode_q == DECAPS && dec_reenc_q &&
                       state_q == EC_MUL_RUN && !enc_mul_phase_q;
    wire fo_r1_save = op_mode_q == DECAPS && dec_reenc_q &&
                      state_q == EC_R1_SCAT_MEM && dense_support_valid;
    wire fo_v_retire = op_mode_q == DECAPS && dec_reenc_q &&
                       state_q == EC_MUL_RUN && enc_mul_phase_q;
`else
    wire fo_u_stream = 1'b0;
    wire fo_r1_save = 1'b0;
    wire fo_v_retire = 1'b0;
`endif
    wire [127:0] fo_host_word;
    wire fo_host_valid;
    wire fo_v_issue = fo_v_retire && mul_preview_valid && mul_preview_addr < 8'd138;
    wire direct_r1 = EARLY_R2_MUL && op_mode_q == DECAPS && dec_reenc_q;
`ifdef HQC51_DIRECT_X
    localparam bit DIRECT_X = 1'b1;
`else
    localparam bit DIRECT_X = 1'b0;
`endif
    logic x_direct_q, kg_preview_seen_q, kg_preview_one_q, kg_preview_two_q;
    wire kg_preview_first = kg_early_mul_q && mul_preview_valid && mul_preview_addr == 0;
    wire x_preview_prefix = DIRECT_X && kg_early_mul_q && state_q == ST_X_SAMPLE &&
                            mul_preview_valid && (kg_preview_first || kg_preview_one_q);
    // The speculative prefix only carries addresses. Do not touch the
    // bitmap unless X has committed by the first physical read edge.
`ifdef HQC51_S1_COMMIT_OVERLAP
    // SA_FLUSH follows the last bitmap write; keep the first read slot
    // even though the sampler's public done edge is still one clock away.
    wire x_flush_arm = DIRECT_X && kg_early_mul_q && state_q == ST_X_SAMPLE &&
                       support1_flush_committed && kg_preview_two_q;
`else
    wire x_flush_arm = 1'b0;
`endif
    assign x_direct_arm = DIRECT_X && kg_early_mul_q && state_q == ST_X_SAMPLE &&
                          (x_flush_arm || (samp_done &&
                           (!kg_preview_seen_q || kg_preview_one_q || kg_preview_two_q || x_direct_q)));
    wire kg_x_stream = x_direct_arm || (DIRECT_X && x_direct_q && kg_stream_run);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            kg_preview_seen_q <= 1'b0;
            kg_preview_one_q <= 1'b0;
            kg_preview_two_q <= 1'b0;
        end else begin
            kg_preview_one_q <= DIRECT_X && kg_preview_first;
            kg_preview_two_q <= kg_preview_one_q;
            if (state_q == ST_IDLE) kg_preview_seen_q <= 1'b0;
            else if (kg_preview_first) kg_preview_seen_q <= 1'b1;
        end
    end
    wire u_stream_run = (rng_normal || fo_u_stream) &&
                        state_q == EC_MUL_RUN && !enc_mul_phase_q;
    wire pk_stream_run = (kg_stream_run || kg_x_stream || u_stream_run) && !product_valid_q;
    wire pk_stream_issue = pk_stream_run && mul_preview_valid &&
                           (u_stream_seen_q || mul_preview_addr == 0 ||
                            (x_direct_arm && (kg_preview_one_q || kg_preview_two_q)));
    logic xor_result_re, xor_result_re_q, product_seq_we;
    logic [7:0] xor_result_addr, xor_result_addr_q, product_seq_waddr;
    wire product_read_en;
    wire [7:0] product_read_addr;
    if (VECTOR_READ_AHEAD != 0) begin : g_product_read_delay
        logic [1:0] re_q;
        logic [7:0] addr0_q, addr1_q;
        always_ff @(posedge clk) begin
            if (!rst_n) re_q <= '0;
            else re_q <= {re_q[0], xor_result_re_q};
            addr0_q <= xor_result_addr_q;
            addr1_q <= addr0_q;
        end
        assign product_read_en = re_q[1];
        assign product_read_addr = addr1_q;
    end else begin : g_product_read_direct
        assign product_read_en = xor_result_re_q;
        assign product_read_addr = xor_result_addr_q;
    end
    logic [127:0] product_seq_wdata;
    logic [127:0] result_ram_rdata;
    logic result_ram_rvalid;
    wire pk_operand_valid = kg_x_stream ? fo_host_valid : mem_seq_rvalid;
    wire pk_stream_write = pk_stream_run && u_stream_seen_q && result_ram_rvalid && pk_operand_valid;
    wire fo_v_fire = fo_v_retire && fo_host_valid && result_ram_rvalid && mem_seq_rvalid;
    if (RESIDUAL_QUEUE) begin : g_residual_queue
        wire active = state_q == DC_CODEC_FEED;
        wire push = active && codec_mem_rvalid && result_ram_rvalid;
        wire pop = active && dec_codec_payload_valid && codec_in_ready;
        (* ram_style = "distributed" *) logic [127:0] data_mem [0:3];
        logic [1:0] rd_q, wr_q;
        logic [2:0] used_q, reserved_q;
        logic [7:0] consumed_q;
        assign dec_codec_payload = data_mem[rd_q];
        assign dec_codec_payload_valid = active && used_q != 0;
        assign dec_codec_payload_last = consumed_q == 8'd137;
        assign dec_codec_can_issue = reserved_q < 4 || pop;
        always_ff @(posedge clk)
            if (rst_n && push)
                data_mem[wr_q] <= codec_mem_rdata ^ result_ram_rdata;
        always_ff @(posedge clk) begin
            if (!rst_n || !active) begin
                rd_q <= '0;
                wr_q <= '0;
                used_q <= '0;
                reserved_q <= '0;
                consumed_q <= '0;
            end else begin
                if (push) wr_q <= wr_q + 1'b1;
                if (pop) begin
                    rd_q <= rd_q + 1'b1;
                    consumed_q <= consumed_q + 1'b1;
                end
                case ({push, pop})
                    2'b10: used_q <= used_q + 1'b1;
                    2'b01: used_q <= used_q - 1'b1;
                    default: ;
                endcase
                case ({codec_mem_re, pop})
                    2'b10: reserved_q <= reserved_q + 1'b1;
                    2'b01: reserved_q <= reserved_q - 1'b1;
                    default: ;
                endcase
`ifndef SYNTHESIS
                assert (used_q <= reserved_q && reserved_q <= 4 &&
                        (!push || used_q < reserved_q))
                    else $fatal(1, "residual read credit mismatch");
                if (codec_done)
                    assert (reserved_q == 0 && consumed_q == 8'd138)
                        else $fatal(1, "codec finished before all residuals retired");
`endif
            end
        end
    end else begin : g_residual_legacy
        assign dec_codec_payload = dec_codec_word_q;
        assign dec_codec_payload_valid = dec_codec_input_pending_q;
        assign dec_codec_payload_last = dec_codec_word_addr_q == 8'd137;
        assign dec_codec_can_issue = !dec_codec_input_pending_q && !dec_codec_read_pending_q;
    end
`ifdef HQC_DIRECT_RESIDUAL
`ifndef HQC_RESIDENT_PRODUCT
    initial $error("Direct residual requires the resident product RAM");
`endif
    initial if (HASH_MUL_OVERLAP) $error("Direct residual requires HJ/codec overlap");
`endif
`ifdef HQC_RESIDENT_PRODUCT
    localparam bit RESIDENT_PRODUCT = 1;
`else
    localparam bit RESIDENT_PRODUCT = 0;
`endif

    hqc_sparse_mul_b128_l8 #(
        .N(N), .B(128), .WORDS(WORDS), .LOGN(LOGN),
        .MAX_W(MAX_SUPPORT_WEIGHT), .BANKS(8), .READ_AHEAD(VECTOR_READ_AHEAD),
        .RESIDENT_PRODUCT(RESIDENT_PRODUCT),
        .STREAM_RESULT_PORT(1'b1),
`ifdef HQC_L8_WINDOW
        .WINDOW_MODE(1)
`else
        .WINDOW_MODE(0)
`endif
    ) u_mul (
        .clk, .rst_n, .start(mul_start_q),
`ifdef HQC_FOLD4_FUNNEL
        .clk_fast, .rst_fast,
`elsif HQC_SINGLE_READ_WINDOW
        .clk_fast, .rst_fast,
`endif
        .weight(sampler_weight),
        .idx_re(mul_idx_re), .idx_group(mul_idx_group),
        .idx_rdata(y_idx_rdata), .idx_rvalid(y_idx_rvalid),
        .src_re(mem_mul_re), .src_row(mem_mul_row),
        .src_rdata(mem_mul_rdata), .src_rvalid(mem_mul_rvalid),
        .result_we(mul_result_we), .result_waddr(mul_result_waddr),
        .result_wdata(mul_result_wdata),
        .result_preview_valid(mul_preview_valid), .result_preview_addr(mul_preview_addr),
        .stream_result(pk_stream_run || fo_v_retire),
`ifdef HQC_RESIDENT_PRODUCT
        .product_re(product_read_en), .product_raddr(product_read_addr),
        .product_we(product_seq_we), .product_waddr(product_seq_waddr),
        .product_wdata(product_seq_wdata),
        .product_rdata(result_ram_rdata), .product_rvalid(result_ram_rvalid),
`else
        .product_re(1'b0), .product_raddr(8'd0),
        .product_we(1'b0), .product_waddr(8'd0), .product_wdata(128'd0),
        .product_rdata(), .product_rvalid(),
`endif
        .busy(mul_busy), .done(mul_done)
    );

    assign fo_compare_fire = (fo_u_stream && pk_stream_write && fo_host_valid) || fo_v_fire ||
                            ((state_q == EC_U_XOR_WRITE || state_q == EC_V_XOR_WRITE) &&
                             op_mode_q == DECAPS && dec_reenc_q &&
                             mem_seq_rvalid && result_ram_rvalid && mem_compare_rvalid);
    wire fo_retire_active = fo_u_stream || fo_v_retire;
    wire [127:0] fo_compare_word = fo_retire_active ? mem_seq_rdata : mem_compare_rdata;
    wire [127:0] xor_word = ((fo_retire_active || kg_x_stream) ? fo_host_word : mem_seq_rdata) ^ result_ram_rdata;
    generate
        if (FO_PIPELINE) begin : g_fo_pipeline
            logic pending_q;
            logic [7:0] bad_q;
            assign fo_pending_q = pending_q;
            assign fo_bad_q = bad_q;
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) pending_q <= 1'b0;
                else pending_q <= fo_compare_fire;
            end
            for (genvar chunk = 0; chunk < 8; chunk++) begin : g_chunk
                // Register independent 16-bit comparisons instead of a
                // BRAM-to-sticky-flag 128-bit carry/reduction chain.
                always_ff @(posedge clk)
                    if (fo_compare_fire)
                        bad_q[chunk] <= |(xor_word[16*chunk +: 16] ^
                                         fo_compare_word[16*chunk +: 16]);
            end
        end else begin : g_fo_direct
            assign fo_pending_q = 1'b0;
            assign fo_bad_q = '0;
        end
    endgenerate

`ifndef HQC_RESIDENT_PRODUCT
    hqc_vec128_bram u_mul_result (
        .clk, .rst(!rst_n),
        .we(mul_result_we || product_seq_we),
        .waddr(mul_result_we ? mul_result_waddr : product_seq_waddr),
        .wdata(mul_result_we ? mul_result_wdata : product_seq_wdata),
        .re(xor_result_re_q),
        .raddr(xor_result_addr_q),
        .rdata(result_ram_rdata), .rvalid(result_ram_rvalid)
    );
`endif

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            xor_result_re_q <= 1'b0;
            xor_result_addr_q <= '0;
        end else begin
            xor_result_re_q <= xor_result_re;
            if (xor_result_re) xor_result_addr_q <= xor_result_addr;
        end
    end

    logic [8:0] hi_lane_q;
    logic [7:0] clear_addr_q;
    logic [6:0] scatter_index_q;
    logic [LOGN-1:0] scatter_value_q;
    logic [127:0] scatter_mask;
    logic [7:0] xor_addr_q, xor_issue_addr_q;
`ifdef HQC_STREAM_FO_V
    wire fo_v_stream = op_mode_q == DECAPS && dec_reenc_q;
`else
    wire fo_v_stream = 1'b0;
`endif
    wire fo_v_read = fo_v_stream && xor_issue_addr_q < 8'd138 &&
                     (state_q == EC_V_XOR_READ || state_q == EC_V_XOR_WRITE);
    wire vector_aux_pass = VECTOR_PIPELINE &&
        ((!DIRECT_RESIDUAL && (state_q == DC_EM_READ || state_q == DC_EM_WRITE)) ||
         ((state_q == EC_V_XOR_READ || state_q == EC_V_XOR_WRITE) &&
          op_mode_q == ENCAPS));
    wire vector_read_valid = vector_aux_pass ? mem_compare_rvalid : mem_seq_rvalid;
    wire [127:0] vector_read_data = vector_aux_pass ? mem_compare_rdata : mem_seq_rdata;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            xor_issue_addr_q <= '0;
        end else if (state_q == ST_XOR_ISSUE ||
                     state_q == EC_U_XOR_ISSUE ||
                     state_q == EC_PE_XOR_ISSUE ||
                     (VECTOR_PIPELINE && (state_q == EC_V_XOR_ISSUE ||
                                          state_q == DC_EM_ISSUE))) begin
            xor_issue_addr_q <= '0;
        end else if ((state_q == ST_XOR_READ || state_q == ST_XOR_WRITE ||
                      state_q == EC_U_XOR_READ || state_q == EC_U_XOR_WRITE ||
                      state_q == EC_PE_XOR_READ || state_q == EC_PE_XOR_WRITE) &&
                     mem_seq_re) begin
            xor_issue_addr_q <= xor_issue_addr_q + 1'b1;
        end else if ((vector_aux_pass && mem_compare_re) || fo_v_read) begin
            xor_issue_addr_q <= xor_issue_addr_q + 1'b1;
        end
    end

    always_comb begin
        scatter_mask = '0;
        scatter_mask[scatter_value_q[6:0]] = 1'b1;
    end

    always_comb begin
        samp_idx_re = '0;
        samp_idx_raddr_flat = '0;
        if (!DIRECT_INDEX && copy_state && copy_req_q < ((sampler_type == S_SUPPORT2) ? OMEGA_R : OMEGA)) begin
            for (int lane = 0; lane < 4; lane++) begin
                if (copy_req_q + lane < ((sampler_type == S_SUPPORT2) ? OMEGA_R : OMEGA)) begin
                    samp_idx_re[lane] = 1'b1;
                    samp_idx_raddr_flat[lane*7 +: 7] = copy_req_q + lane;
                end
            end
        end else if (!DENSE_SUPPORT && (state_q == ST_SCAT_IDX_REQ ||
                     state_q == EC_E_SCAT_REQ || state_q == EC_R1_SCAT_REQ)) begin
            samp_idx_re[0] = 1'b1;
            samp_idx_raddr_flat[6:0] = scatter_index_q;
        end
    end

    always_comb begin
        mem_owner = OWN_SEQ;
        if (state_q == ST_IDLE || state_q == ST_DONE)
            mem_owner = (ct_fire || key_fire) ? OWN_LOAD : OWN_READ;
        else if (state_q == ST_H_RUN || state_q == EC_HH_RUN || state_q == EC_H_RUN ||
                 state_q == DC_HH_RUN || state_q == DC_HJ_RUN)
            mem_owner = OWN_HASH;
        else if (state_q == ST_MUL_RUN || state_q == EC_MUL_RUN ||
                 state_q == DC_MUL_RUN)
            mem_owner = OWN_MUL;
        if (HASH_MUL_OVERLAP && state_q == DC_HJ_RUN && !product_valid_q)
            mem_owner = OWN_HASH_MUL;
        if (!HASH_MUL_OVERLAP && state_q == DC_HH_RUN && !product_valid_q)
            mem_owner = OWN_HASH_MUL;
        if ((enc_early_mul_q || kg_early_mul_q) && !product_valid_q &&
            state_q != EC_MUL_RUN && state_q != ST_MUL_RUN)
            mem_owner = OWN_SEQ_MUL;
        if (dc_hj_codec_q)
            mem_owner = EARLY_REJECT_HASH && state_q == DC_MUL_RUN ?
                        OWN_HASH_MUL : OWN_HASH;
        if (pk_stream_run || fo_v_retire) mem_owner = OWN_SEQ_MUL;
        if (COPY_MUL_OVERLAP && rebuild_copy) mem_owner = OWN_SEQ_MUL;

        mem_seq_slot = SLOT0;
        mem_seq_addr = '0;
        mem_seq_we = 1'b0;
        mem_seq_re = 1'b0;
        mem_seq_wdata_legacy = '0;
        mem_seq_write_source = '0;
        mem_result_slot = SLOT6;
        mem_result_addr = rd_addr[8:1];
        mem_result_re = host_read_idle &&
                        (rd_vec == 2'd2) && !ct_fire && !key_fire && !start_accept;
        mem_mul_slot = (op_mode_q == DECAPS && !rebuild_q && !dec_reenc_q) ? SLOT2 :
                       enc_mul_phase_q ? SLOT4 : SLOT0;
        mem_mul_prepare = 1'b0;

        if (ct_fire) begin
            if (ct_count_q < 10'd276 && ct_count_q[0]) begin
                mem_seq_slot = SLOT2;
                mem_seq_addr = ct_count_q[8:1];
                mem_seq_we = 1'b1;
                mem_seq_wdata_legacy = {ct_data, ct_low_q};
                mem_seq_write_source[0] = 1'b1;
            end else if (ct_count_q == 10'd276) begin
                mem_seq_slot = SLOT2;
                mem_seq_addr = 8'd138;
                mem_seq_we = 1'b1;
                mem_seq_wdata_legacy = {120'd0, ct_data[7:0]};
                mem_seq_write_source[1] = 1'b1;
            end else if (ct_count_q >= 10'd278 && ct_count_q <= 10'd552 &&
                         !ct_count_q[0]) begin
                mem_seq_slot = SLOT3;
                mem_seq_addr = (ct_count_q-10'd278) >> 1;
                mem_seq_we = 1'b1;
                mem_seq_wdata_legacy = {{ct_data[7:0], ct_carry_q}, ct_v_low_q};
                mem_seq_write_source[2] = 1'b1;
            end
        end else if (key_fire) begin
            if (key_count_q[0]) begin
                mem_seq_slot = SLOT4;
                mem_seq_addr = key_count_q[8:1];
                mem_seq_we = 1'b1;
                mem_seq_wdata_legacy = {key_data, key_low_q};
                mem_seq_write_source[3] = 1'b1;
            end else if (key_count_q == 9'd276) begin
                mem_seq_slot = SLOT4;
                mem_seq_addr = 8'd138;
                mem_seq_we = 1'b1;
                mem_seq_wdata_legacy = {120'd0, key_data[7:0]};
                mem_seq_write_source[4] = 1'b1;
            end
        end else if (rebuild_valid) begin
            mem_seq_slot = SLOT4;
            mem_seq_addr = rebuild_rsp_q;
            mem_seq_we = 1'b1;
            mem_seq_wdata_legacy = rebuild_word;
            mem_seq_write_source[12] = 1'b1;
        end else if (kg_h_word_fire) begin
            mem_seq_slot = SLOT0;
            if (hash_lane_q[0] || kg_h_sq_two) begin
                mem_seq_we = 1'b1;
                mem_seq_addr = hash_lane_q[8:1];
                mem_seq_wdata_legacy = kg_h_pair;
                mem_seq_write_source[5] = 1'b1;
            end else if (hash_lane_q == 9'd276) begin
                mem_seq_we = 1'b1;
                mem_seq_addr = 8'd138;
                mem_seq_wdata_legacy = {123'd0, kg_h_word[4:0]};
                mem_seq_write_source[6] = 1'b1;
                mem_mul_prepare = 1'b1;
            end
        end else if (rng_mem_we || rng_mem_re) begin
            mem_seq_slot = SLOT5;
            mem_seq_addr = {2'd0,rng_mem_addr};
            mem_seq_we = rng_mem_we;
            mem_seq_re = rng_mem_re;
            mem_seq_wdata_legacy = rng_mem_wdata;
            mem_seq_write_source[7] = 1'b1;
        end else if (dense_active && dense_support_valid) begin
            mem_seq_slot = fold_error ? SLOT6 : (state_q == EC_E_SCAT_MEM ? SLOT5 : SLOT1);
            mem_seq_addr = dense_addr_q;
            mem_seq_we = 1'b1;
            mem_seq_wdata_legacy = fold_error ? dense_support_data ^ fold_encoded_word : dense_support_data;
            mem_seq_write_source[8] = 1'b1;
        end else if (!DENSE_SUPPORT && state_q == ST_PREP_CLEAR) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = clear_addr_q;
            mem_seq_we = 1'b1;
        end else if (state_q == ST_SCAT_IDX_WAIT && samp_idx_rvalid[0]) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = samp_idx_rdata_flat[LOGN-1:7];
            mem_seq_re = 1'b1;
        end else if (!DENSE_SUPPORT && state_q == ST_SCAT_MEM_WAIT && mem_seq_rvalid) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = scatter_value_q[LOGN-1:7];
            mem_seq_we = 1'b1;
            mem_seq_wdata_legacy = mem_seq_rdata | scatter_mask;
            mem_seq_write_source[9] = 1'b1;
        end else if (state_q == ST_XOR_READ ||
                     (state_q == ST_XOR_WRITE && xor_issue_addr_q < WORDS)) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = xor_issue_addr_q;
            mem_seq_re = 1'b1;
        end else if ((hash_state == EC_HH_RUN || hash_state == DC_HH_RUN ||
                      hash_state == DC_HJ_RUN) &&
                     hh_issue_count_q < ((hash_state == DC_HJ_RUN) ? 9'd276 : 9'd138) &&
                     hh_can_issue) begin
            if (hash_state == DC_HJ_RUN && hh_issue_count_q >= 9'd138) begin
                mem_seq_slot = SLOT3;
                mem_seq_addr = hh_issue_count_q - 9'd138;
            end else begin
                mem_seq_slot = (hash_state == DC_HJ_RUN) ? SLOT2 : SLOT4;
                mem_seq_addr = hh_issue_count_q[7:0];
            end
            mem_seq_re = 1'b1;
        end else if (retain_rebuilt_h && state_q == EC_RNG_PREFILL &&
                     (EARLY_R2_MUL ? rng_capture_q : rng_capture_done)) begin
            mem_mul_slot = SLOT0;
            mem_mul_prepare = 1'b1;
        end else if (state_q == DC_Y_PREP) begin
            mem_mul_slot = SLOT2;
            mem_mul_prepare = 1'b1;
        end else if ((state_q == EC_H_RUN || dec_h_run_q) && sp_sq_valid && sp_sq_ready &&
                     (!rng_use_replay || rng_h_write)) begin
            mem_seq_slot = SLOT0;
            if (hash_lane_q[0]) begin
                mem_seq_we = 1'b1;
                mem_seq_addr = hash_lane_q[8:1];
                mem_seq_wdata_legacy = {sp_sq_data, hash_low_q};
                mem_seq_write_source[5] = 1'b1;
            end else if (hash_lane_q == 9'd276) begin
                mem_seq_we = 1'b1;
                mem_seq_addr = 8'd138;
                mem_seq_wdata_legacy = {123'd0, sp_sq_data[4:0]};
                mem_seq_write_source[6] = 1'b1;
                mem_mul_prepare = 1'b1;
            end
        end else if ((state_q == EC_R2_SAMPLE || state_q == EC_R2_COPY ||
                      state_q == EC_CODEC_WAIT || state_q == EC_RNG_PREFILL ||
                      (rng_use_replay && state_q == EC_H_RUN)) && codec_out_valid && codec_out_ready &&
                     codec_out_keep == 16'hffff) begin
            mem_seq_slot = SLOT6;
            mem_seq_addr = codec_addr_q;
            mem_seq_we = 1'b1;
            mem_seq_wdata_legacy = codec_out_word;
            mem_seq_write_source[10] = 1'b1;
        end else if (!DENSE_SUPPORT && (state_q == EC_E_CLEAR || state_q == EC_R1_CLEAR)) begin
            mem_seq_slot = (state_q == EC_E_CLEAR) ? SLOT5 : SLOT1;
            mem_seq_addr = clear_addr_q;
            mem_seq_we = 1'b1;
        end else if ((state_q == EC_E_SCAT_WAIT || state_q == EC_R1_SCAT_WAIT) &&
                     samp_idx_rvalid[0]) begin
            mem_seq_slot = (state_q == EC_E_SCAT_WAIT) ? SLOT5 : SLOT1;
            mem_seq_addr = samp_idx_rdata_flat[LOGN-1:7];
            mem_seq_re = 1'b1;
        end else if (!DENSE_SUPPORT && (state_q == EC_E_SCAT_MEM || state_q == EC_R1_SCAT_MEM) &&
                     mem_seq_rvalid) begin
            mem_seq_slot = (state_q == EC_E_SCAT_MEM) ? SLOT5 : SLOT1;
            mem_seq_addr = scatter_value_q[LOGN-1:7];
            mem_seq_we = 1'b1;
            mem_seq_wdata_legacy = mem_seq_rdata | scatter_mask;
            mem_seq_write_source[9] = 1'b1;
        end else if ((pk_stream_issue && !kg_x_stream) || fo_v_issue) begin
            mem_seq_slot = fo_v_issue ? SLOT3 : fo_u_stream ? SLOT2 : SLOT1;
            mem_seq_addr = mul_preview_addr;
            mem_seq_re = 1'b1;
        end else if (state_q == EC_U_XOR_READ ||
                     (state_q == EC_U_XOR_WRITE && xor_issue_addr_q < WORDS)) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = xor_issue_addr_q;
            mem_seq_re = 1'b1;
        end else if (state_q == EC_S_PREP) begin
            mem_mul_slot = SLOT4;
            mem_mul_prepare = 1'b1;
        end else if (state_q == EC_PE_XOR_READ ||
                     (state_q == EC_PE_XOR_WRITE && xor_issue_addr_q < WORDS)) begin
            mem_seq_slot = SLOT5;
            mem_seq_addr = xor_issue_addr_q;
            mem_seq_re = 1'b1;
        end else if (fo_v_read || (state_q == EC_V_XOR_READ && !vector_aux_pass)) begin
            mem_seq_slot = SLOT6;
            mem_seq_addr = fo_v_stream ? xor_issue_addr_q : xor_addr_q;
            mem_seq_re = 1'b1;
        end else if (!fo_v_stream && state_q == EC_V_XOR_WRITE &&
                     vector_read_valid && result_ram_rvalid) begin
            mem_seq_slot = SLOT6;
            mem_seq_addr = xor_addr_q;
            mem_seq_we = 1'b1;
            mem_seq_wdata_legacy = vector_read_data ^ result_ram_rdata;
            mem_seq_write_source[11] = 1'b1;
        end else if (state_q == DC_EM_READ && !vector_aux_pass) begin
            mem_seq_slot = SLOT3;
            mem_seq_addr = xor_addr_q;
            mem_seq_re = 1'b1;
        end else if (state_q == DC_EM_WRITE && vector_read_valid && result_ram_rvalid) begin
            mem_seq_slot = SLOT6;
            mem_seq_addr = xor_addr_q;
            mem_seq_we = 1'b1;
            mem_seq_wdata_legacy = vector_read_data ^ result_ram_rdata;
            mem_seq_write_source[11] = 1'b1;
        end else if (state_q == DC_CODEC_FEED && !dc_hj_codec_q && dec_codec_can_issue &&
                     dec_codec_read_addr_q < 8'd138) begin
            mem_seq_slot = SLOT6;
            mem_seq_addr = dec_codec_read_addr_q;
            mem_seq_re = 1'b1;
        end
    end

`ifdef HQC_VECTOR_WRITE_ONEHOT
    // Decode the existing priority once, then gate only the selected payload.
    assign mem_seq_wdata =
        ({128{mem_seq_write_source[0]}} & ({ct_data, ct_low_q})) |
        ({128{mem_seq_write_source[1]}} & ({120'd0, ct_data[7:0]})) |
        ({128{mem_seq_write_source[2]}} & ({{ct_data[7:0], ct_carry_q}, ct_v_low_q})) |
        ({128{mem_seq_write_source[3]}} & ({key_data, key_low_q})) |
        ({128{mem_seq_write_source[4]}} & ({120'd0, key_data[7:0]})) |
        ({128{mem_seq_write_source[5]}} & kg_h_pair) |
        ({128{mem_seq_write_source[6]}} & ({123'd0, kg_h_word[4:0]})) |
        ({128{mem_seq_write_source[7]}} & (rng_mem_wdata)) |
        ({128{mem_seq_write_source[8]}} & (fold_error ? dense_support_data ^ fold_encoded_word : dense_support_data)) |
        ({128{mem_seq_write_source[9]}} & (mem_seq_rdata | scatter_mask)) |
        ({128{mem_seq_write_source[10]}} & (codec_out_word)) |
        ({128{mem_seq_write_source[11]}} & (vector_read_data ^ result_ram_rdata)) |
        ({128{mem_seq_write_source[12]}} & rebuild_word);
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n && mem_seq_we)
        assert ($onehot0(mem_seq_write_source) && mem_seq_wdata === mem_seq_wdata_legacy)
            else $fatal(1, "Vector write payload selector changed the selected word");
`endif
`else
    assign mem_seq_wdata = mem_seq_wdata_legacy;
`endif

    always_comb begin
        mem_compare_slot = SLOT2;
        mem_compare_addr = xor_addr_q;
        mem_compare_re = 1'b0;
        if (dc_hj_codec_q && state_q == DC_CODEC_FEED &&
            dec_codec_can_issue &&
            dec_codec_read_addr_q < 8'd138) begin
            mem_compare_slot = DIRECT_RESIDUAL ? SLOT3 : SLOT6;
            mem_compare_addr = dec_codec_read_addr_q;
            mem_compare_re = 1'b1;
        end
        // Port B reads ahead while port A commits older XOR results.
        // The two-cycle read latency keeps in-place v writes behind reads.
        if (vector_aux_pass && xor_issue_addr_q < 8'd138) begin
            mem_compare_slot = (op_mode_q == ENCAPS) ? SLOT6 : SLOT3;
            mem_compare_addr = xor_issue_addr_q;
            mem_compare_re = 1'b1;
        end
        if (op_mode_q == DECAPS && dec_reenc_q) begin
            if (state_q == EC_U_XOR_READ ||
                (state_q == EC_U_XOR_WRITE && xor_issue_addr_q < WORDS)) begin
                mem_compare_slot = SLOT2;
                mem_compare_addr = xor_issue_addr_q;
                mem_compare_re = 1'b1;
            end else if (fo_v_read || state_q == EC_V_XOR_READ) begin
                mem_compare_slot = SLOT3;
                mem_compare_addr = fo_v_stream ? xor_issue_addr_q : xor_addr_q;
                mem_compare_re = 1'b1;
            end
        end
    end

    always_comb begin
        xor_result_re = 1'b0;
        xor_result_addr = xor_addr_q;
        if (DIRECT_RESIDUAL && state_q == DC_CODEC_FEED && codec_mem_re) begin
            xor_result_re = 1'b1;
            xor_result_addr = dec_codec_read_addr_q;
        end else if (state_q == ST_XOR_READ || state_q == EC_U_XOR_READ ||
            state_q == EC_PE_XOR_READ ||
            ((state_q == ST_XOR_WRITE || state_q == EC_U_XOR_WRITE ||
              state_q == EC_PE_XOR_WRITE) && xor_issue_addr_q < WORDS)) begin
            xor_result_re = 1'b1;
            xor_result_addr = xor_issue_addr_q;
        end else if (vector_aux_pass && xor_issue_addr_q < 8'd138) begin
            xor_result_re = 1'b1;
            xor_result_addr = xor_issue_addr_q;
        end else if (fo_v_read) begin
            xor_result_re = 1'b1;
            xor_result_addr = xor_issue_addr_q;
        end else if ((state_q == EC_V_XOR_READ || state_q == DC_EM_READ) && !vector_aux_pass) begin
            xor_result_re = 1'b1;
            xor_result_addr = xor_addr_q;
        end
    end

    logic s_ram_we, s_ram_re, u_ram_we, u_ram_re;
    logic [7:0] s_ram_waddr, u_ram_waddr;
    logic [127:0] s_ram_wdata, s_ram_rdata, u_ram_wdata, u_ram_rdata;
    logic s_ram_rvalid, u_ram_rvalid;
    logic [1:0] rd_vec_q;
    logic rd_half_q;

    assign s_ram_we = (kg_stream_run && pk_stream_write) ||
                      ((state_q == ST_XOR_WRITE) && mem_seq_rvalid && result_ram_rvalid);
    assign s_ram_waddr = xor_addr_q;
    assign s_ram_wdata = xor_word;
    assign s_ram_re = host_read_idle && (rd_vec == 2'd0);

    assign u_ram_we = (u_stream_run && pk_stream_write) ||
                      ((state_q == EC_U_XOR_WRITE) && mem_seq_rvalid && result_ram_rvalid);
    assign u_ram_waddr = xor_addr_q;
    assign u_ram_wdata = xor_word;
    assign u_ram_re = host_read_idle && (rd_vec == 2'd1);

    if (PACK_RESULTS) begin : g_packed_output
        // Reserve a 128-row prefix per result and pack the three short
        // tails in the fourth prefix. All 417 words fit the same two
        // BRAM36s and neither port needs a base-plus-index adder.
        function automatic logic [8:0] host_row(input logic [1:0] region,
                                                input logic [7:0] word);
            return word[7] ? {2'b11, 1'b0, region, word[3:0]} :
                             {region, word[6:0]};
        endfunction
        // Host results share a port but keep separate contents and the
        // one-core-edge read response. Only one producer is active.
        wire v_shared_we = mem_seq_we && mem_seq_slot == SLOT6;
        // Re-encryption's final v has no further internal consumer.
        wire v_we = v_shared_we || fo_v_fire || (fo_v_stream && state_q == EC_V_XOR_WRITE &&
                                    fo_compare_fire);
        wire vec_write_addr = v_shared_we || fo_r1_save;
        wire [7:0] write_word = vec_write_addr ? mem_seq_addr : xor_addr_q;
`ifdef HQC_HOST_TAIL_PREDECODE
        wire write_tail = (vec_write_addr && mem_seq_addr == WORDS-1) ||
                          (!vec_write_addr && xor_addr_q == WORDS-1);
`else
        wire write_tail = write_word == WORDS-1;
`endif
`ifdef HQC51_HOST_LOCAL_WRITE
        // SLOT6 only receives the encoder, folded error, and vector XOR.
        // Do not cascade the scalar write mux into the host packet capture.
        wire host_encode = mem_seq_write_source[10];
        wire host_fold = (mem_seq_write_source[8] && fold_error) || fo_r1_save;
        wire [127:0] host_fold_data = dense_support_data ^
                                     (fo_r1_save ? 128'd0 : fold_encoded_word);
        wire host_xor = mem_seq_write_source[11];
        wire host_direct_xor = s_ram_we || u_ram_we || (v_we && !v_shared_we);
        wire [127:0] write_word_data =
            ({128{host_encode}} & codec_out_word) |
            ({128{host_fold}} & host_fold_data) |
            ({128{host_xor}} & (vector_read_data ^ result_ram_rdata)) |
            ({128{host_direct_xor}} & xor_word);
        wire [1:0] write_region = {v_we, u_ram_we || fo_r1_save};
`ifndef SYNTHESIS
        always @(posedge clk) if (rst_n && (s_ram_we || u_ram_we || v_we || fo_r1_save)) begin
            assert ($onehot({host_encode,host_fold,host_xor,host_direct_xor}) &&
                    write_word_data === (vec_write_addr ? mem_seq_wdata : xor_word) &&
                    write_region === (v_we ? 2'd2 : {1'b0,u_ram_we || fo_r1_save}))
                else $fatal(1,"Host local source changed the write packet");
        end
`endif
`else
        wire [127:0] write_word_data = vec_write_addr ? mem_seq_wdata : xor_word;
        wire [1:0] write_region = v_we ? 2'd2 : {1'b0, u_ram_we || fo_r1_save};
`endif
        wire [1:0] read_region = rd_vec[1] ? 2'd2 : {1'b0, rd_vec[0]};
        wire [127:0] host_data;
        wire host_valid;
        wire host_external_re = (s_ram_re || u_ram_re || mem_result_re) && rd_addr[8:1] < WORDS;
        wire fold_re = fold_error && dense_re;
        logic external_read_q;
        always_ff @(posedge clk) external_read_q <= rst_n && host_external_re;
        assign fold_encoded_word = host_data;
        assign fold_encoded_valid = host_valid;
        wire write_valid = s_ram_we || u_ram_we || v_we || fo_r1_save;
        wire fo_host_preview = ((fo_u_stream || kg_x_stream) && pk_stream_issue) || fo_v_issue || x_preview_prefix;
        wire fo_host_read;
        wire [8:0] fo_host_row;
        if (VECTOR_READ_AHEAD == 2) begin : g_fo_host_read
            // Delay the narrow command two clocks; register BRAM data once
            // to meet the C3 scalar response and product retirement together.
            logic [3:0] valid_q;
            logic [1:0] bitmap_command_q;
            logic [8:0] row0_q, row1_q;
            logic [127:0] host_word_q;
            wire use_bitmap_operand = (direct_r1 && fo_u_stream) || kg_x_stream;
            always_ff @(posedge clk) begin
                valid_q <= rst_n ? {valid_q[2],fo_host_read || direct_r1_read,valid_q[0],fo_host_preview} : '0;
                bitmap_command_q <= rst_n ? {bitmap_command_q[0],use_bitmap_operand || x_preview_prefix} : '0;
                row0_q <= (use_bitmap_operand || x_preview_prefix) ? {1'b0, mul_preview_addr} :
                          host_row(fo_v_issue ? 2'd2 : 2'd1, mul_preview_addr);
                row1_q <= row0_q;
                host_word_q <= use_bitmap_operand ? dense_support_data : host_data;
            end
            assign direct_r1_read = valid_q[1] && bitmap_command_q[1] && use_bitmap_operand;
            assign direct_r1_addr = row1_q[7:0];
            assign fo_host_read = valid_q[1] && !bitmap_command_q[1];
            assign fo_host_row = row1_q;
            assign fo_host_word = host_word_q;
            assign fo_host_valid = valid_q[3];
`ifndef SYNTHESIS
            always @(posedge clk) if (rst_n && use_bitmap_operand)
                assert (dense_support_valid == valid_q[2])
                    else $fatal(1,"Retirement bitmap response out of phase");
`endif
        end else begin : g_no_fo_host_read
            assign direct_r1_read = 1'b0;
            assign direct_r1_addr = '0;
            assign fo_host_read = 1'b0;
            assign fo_host_row = '0;
            assign fo_host_word = '0;
            assign fo_host_valid = 1'b0;
        end
`ifdef HQC_HOST_TAIL_PREDECODE
`ifndef SYNTHESIS
        always @(posedge clk) if (rst_n && write_valid)
            assert (write_tail === (write_word == WORDS-1))
                else $fatal(1, "Host tail predecode mismatch");
`endif
`endif
        wire [8:0] write_addr = host_row(write_region, write_word);
        wire [127:0] write_data =
            write_tail ? {123'd0, write_word_data[4:0]} : write_word_data;
        wire ram_we;
        wire [8:0] ram_waddr;
        wire [127:0] ram_wdata;
`ifdef HQC_HOST_WRITE_PIPE
        logic write_valid_q;
        logic [8:0] write_addr_q;
`ifdef HQC51_HOST_SPLIT_CAPTURE
        // Keep late arbitration out of the wide producer capture.
        logic [3:0] capture_source_q;
        logic [127:0] capture_encode_q, capture_fold_q, capture_xor_q, capture_direct_q;
        always_ff @(posedge clk) begin
            capture_source_q <= {host_encode,host_fold,host_xor,host_direct_xor};
            capture_encode_q <= codec_out_word;
            capture_fold_q <= host_fold_data;
            capture_xor_q <= vector_read_data ^ result_ram_rdata;
            capture_direct_q <= xor_word;
        end
        wire [127:0] write_data_q =
            ({128{capture_source_q[3]}} & capture_encode_q) |
            ({128{capture_source_q[2]}} & capture_fold_q) |
            ({128{capture_source_q[1]}} & capture_xor_q) |
            ({128{capture_source_q[0]}} & capture_direct_q);
`ifndef SYNTHESIS
        logic [127:0] shadow_data_q;
        always_ff @(posedge clk) shadow_data_q <= write_data;
        always @(posedge clk) if (rst_n && ram_we)
            assert (ram_wdata === shadow_data_q)
                else $fatal(1,"Split host capture changed the stored payload");
`endif
`else
        logic [127:0] write_data_q;
`endif
`ifdef HQC_HOST_TAIL_PIPE
        logic write_tail_q;
`endif
        // A full-rate packet stage; ST_DONE waits for its last commit.
        always_ff @(posedge clk) begin
            write_valid_q <= rst_n && write_valid;
            write_addr_q <= write_addr;
`ifdef HQC_HOST_TAIL_PIPE
`ifndef HQC51_HOST_SPLIT_CAPTURE
            write_data_q <= write_word_data;
`endif
            write_tail_q <= write_tail;
`else
            write_data_q <= write_data;
`endif
        end
        assign host_write_pending = write_valid_q;
        assign ram_we = write_valid_q;
        assign ram_waddr = write_addr_q;
`ifdef HQC_HOST_TAIL_PIPE
        assign ram_wdata = write_tail_q ? {123'd0,write_data_q[4:0]}:write_data_q;
`else
        assign ram_wdata = write_data_q;
`endif
`else
        assign host_write_pending = 1'b0;
        assign ram_we = write_valid;
        assign ram_waddr = write_addr;
        assign ram_wdata = write_data;
`endif

        hqc_vec128_bram #(.MASK_LAST(0), .WORDS(512)) u_host_result (
            .clk, .rst(!rst_n), .we(ram_we), .waddr(ram_waddr), .wdata(ram_wdata),
            .re(host_external_re || fold_re || rebuild_read || fo_host_read),
            .raddr(rebuild_read ? host_row(2'd0, rebuild_req_q) :
                   fold_re ? host_row(2'd2, dense_issue_q) :
                   fo_host_read ? fo_host_row :
                   host_row(read_region, rd_addr[8:1])),
            .rdata(host_data), .rvalid(host_valid)
        );
        assign rebuild_word = host_data;
        assign rebuild_valid = rebuild_copy && host_valid;

`ifdef HQC51_FO_RETIRE
        assign rd_data = rd_valid ? (rd_half_q ? host_data[127:64] : host_data[63:0]) : '0;
`else
        assign rd_data = rd_half_q ? host_data[127:64] : host_data[63:0];
`endif
        assign rd_valid = host_valid && (!FOLD_DENSE_ERROR || external_read_q);
`ifndef SYNTHESIS
        always @(posedge clk)
            if (rst_n) begin
                assert ($onehot0({s_ram_we, u_ram_we, v_we, fo_r1_save}))
                    else $fatal(1, "host output write producers overlap");
                if (fo_host_read)
                    assert (!host_external_re && !fold_re && !rebuild_read &&
                            !(ram_we && ram_waddr == fo_host_row))
                        else $fatal(1, "FO host RAM read conflict");
                if (s_ram_we || u_ram_we || v_we)
                    assert (write_word < WORDS) else $fatal(1, "host output word out of range");
            end
`endif
    end else begin : g_split_output
    assign fo_host_word = '0;
    assign fo_host_valid = 1'b0;
    assign direct_r1_read = 1'b0;
    assign direct_r1_addr = '0;
    assign host_write_pending = 1'b0;
    assign fold_encoded_word = '0;
    assign fold_encoded_valid = 1'b0;
    assign rebuild_word = s_ram_rdata;
    assign rebuild_valid = rebuild_copy && s_ram_rvalid;
    hqc_vec128_bram u_s_result (
        .clk, .rst(!rst_n), .we(s_ram_we), .waddr(s_ram_waddr), .wdata(s_ram_wdata),
        .re(s_ram_re || rebuild_read), .raddr(rebuild_read ? rebuild_req_q : rd_addr[8:1]),
        .rdata(s_ram_rdata), .rvalid(s_ram_rvalid)
    );

    hqc_vec128_bram u_u_result (
        .clk, .rst(!rst_n), .we(u_ram_we), .waddr(u_ram_waddr), .wdata(u_ram_wdata),
        .re(u_ram_re), .raddr(rd_addr[8:1]), .rdata(u_ram_rdata), .rvalid(u_ram_rvalid)
    );

    always_comb begin
        rd_data = '0;
        rd_valid = 1'b0;
        case (rd_vec_q)
            2'd0: begin
                rd_data = rd_half_q ? s_ram_rdata[127:64] : s_ram_rdata[63:0];
                rd_valid = s_ram_rvalid;
            end
            2'd1: begin
                rd_data = rd_half_q ? u_ram_rdata[127:64] : u_ram_rdata[63:0];
                rd_valid = u_ram_rvalid;
            end
            default: begin
                rd_data = rd_half_q ? mem_result_rdata[127:64] : mem_result_rdata[63:0];
                rd_valid = mem_result_rvalid;
            end
        endcase
    end
    end

    assign busy = (rst_n && !vectors_ready) || !host_read_idle;
    assign done = release_result;
    assign k_out = (op_mode_q == DECAPS) ? k_dec_q : k_theta_q[255:0];

    logic sponge_outstanding_q, sampler_outstanding_q, mul_outstanding_q;
    mem_owner_e slot_owner_q [0:6];
    logic [6:0] slot_valid_q;
    logic r2_valid_q;
    vec_slot_e enc_mul_source;

    assign enc_mul_source = enc_mul_phase_q ? SLOT4 : SLOT0;
    wire mul_issue_ready = (state_q == ST_MUL_ISSUE) &&
                           slot_valid_q[SLOT0] && slot_valid_q[SLOT1] &&
                           slot_owner_q[SLOT0] == OWN_IDLE &&
                           slot_owner_q[SLOT1] == OWN_IDLE &&
                           slot_owner_q[SLOT3] == OWN_IDLE &&
                           mem_mul_ready && !product_valid_q &&
                           !mul_outstanding_q && !mul_busy;
    wire xor_issue_ready = (state_q == ST_XOR_ISSUE) &&
                           product_valid_q && slot_valid_q[SLOT3] && slot_valid_q[SLOT1] &&
                           slot_owner_q[SLOT1] == OWN_IDLE &&
                           slot_owner_q[SLOT3] == OWN_IDLE &&
                           slot_owner_q[SLOT2] == OWN_IDLE;
    wire enc_mul_issue_ready = (state_q == EC_MUL_ISSUE) && r2_valid_q &&
                               slot_valid_q[enc_mul_source] &&
                               slot_owner_q[enc_mul_source] == OWN_IDLE &&
                               slot_owner_q[SLOT3] == OWN_IDLE && mem_mul_ready &&
                               !product_valid_q && !mul_outstanding_q && !mul_busy;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) u_stream_seen_q <= 1'b0;
        else if (state_q == ST_IDLE || rebuild_copy) u_stream_seen_q <= 1'b0;
        else if ((pk_stream_issue && mul_preview_addr == 0) ||
                 (x_direct_arm && (kg_preview_one_q || kg_preview_two_q))) u_stream_seen_q <= 1'b1;
    end

    wire enc_u_issue_ready = (state_q == EC_U_XOR_ISSUE) && product_valid_q &&
                             slot_valid_q[SLOT1] && slot_owner_q[SLOT1] == OWN_IDLE &&
                             slot_owner_q[SLOT3] == OWN_IDLE && slot_owner_q[SLOT2] == OWN_IDLE;
    wire enc_pe_issue_ready = (state_q == EC_PE_XOR_ISSUE) && product_valid_q &&
                              slot_valid_q[SLOT5] && slot_owner_q[SLOT5] == OWN_IDLE &&
                              slot_owner_q[SLOT3] == OWN_IDLE;
    wire enc_v_issue_ready = (state_q == EC_V_XOR_ISSUE) && product_valid_q &&
                             slot_valid_q[SLOT6] && slot_owner_q[SLOT6] == OWN_IDLE &&
                             slot_owner_q[SLOT3] == OWN_IDLE;
    wire dc_mul_issue_ready = (state_q == DC_MUL_ISSUE) && r2_valid_q &&
                              slot_valid_q[SLOT2] &&
                              slot_owner_q[SLOT2] == OWN_IDLE &&
                              slot_owner_q[SLOT3] == OWN_IDLE && mem_mul_ready &&
                              !product_valid_q && !mul_outstanding_q && !mul_busy;
    wire dc_em_issue_ready = (state_q == DC_EM_ISSUE) && product_valid_q &&
                             slot_valid_q[SLOT3] &&
                             slot_owner_q[SLOT3] == OWN_IDLE &&
                             slot_owner_q[SLOT6] == OWN_IDLE;
    wire dec_residual_ready = DIRECT_RESIDUAL ? dc_em_issue_ready :
        state_q == DC_EM_WRITE && vector_read_valid && result_ram_rvalid && xor_addr_q == 8'd137;

    assign product_seq_we = (state_q == EC_PE_XOR_WRITE) &&
                            mem_seq_rvalid && result_ram_rvalid;
    assign product_seq_waddr = xor_addr_q;
    assign product_seq_wdata = mem_seq_rdata ^ result_ram_rdata;

    logic [15:0] enc_hash_cycles_q, enc_support_cycles_q;
    logic [15:0] enc_mul_cycles_q, enc_vector_cycles_q;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q <= ST_IDLE;
            op_mode_q <= KEYGEN;
            pc_q <= '0;
            seed_ek <= '0;
            seed_dk <= '0;
            enc_seed_ek_q <= '0;
            enc_m_q <= '0;
            enc_salt_q <= '0;
            hash_ek_q <= '0;
            k_theta_q <= '0;
            msg_start_q <= 1'b0;
            sp_start_q <= 1'b0;
            rng_capture_q <= 1'b0;
            rng_r2_done_q <= 1'b0;
            samp_start_q <= 1'b0;
            mul_start_q <= 1'b0;
            codec_start_q <= 1'b0;

            codec_input_pending_q <= 1'b0;
            codec_done_q <= 1'b0;
            codec_addr_q <= '0;
            dec_codec_word_q <= '0;
            dec_codec_read_addr_q <= '0;
            dec_codec_word_addr_q <= '0;
            dec_codec_read_pending_q <= 1'b0;
            dec_codec_input_pending_q <= 1'b0;
            key_count_q <= '0;
            key_low_q <= '0;
            key_tail_byte_q <= '0;
            key_loaded_q <= 1'b0;
            ct_count_q <= '0;
            ct_low_q <= '0;
            ct_v_low_q <= '0;
            ct_carry_q <= '0;
            ct_uv_boundary_q <= '0;
            ct_vs_boundary_q <= '0;
            ct_salt_mid_q <= '0;
            ct_salt_q <= '0;
            ct_loaded_q <= 1'b0;
            dec_seed_dk_q <= '0;
            dec_sigma_q <= '0;
            dec_m_q <= '0;
            k_bar_q <= '0;
            hj_early_done_q <= 1'b0;
            k_dec_q <= '0;
            dec_reenc_q <= 1'b0;
            rng_reenc_q <= 1'b0;
            fo_mismatch_q <= 1'b0;
            enc_msg_beat_q <= '0;
            hh_buf_q <= '0;
            hh_next_buf_q <= '0;
            hh_buf_valid_q <= 1'b0;
            hh_next_valid_q <= 1'b0;
            hh_read_pending_q <= 1'b0;
            hh_issue_count_q <= '0;
            enc_pipe_data_q <= '0;
            enc_pipe_keep_q <= '0;
            enc_pipe_beat_q <= '0;
            enc_pipe_valid_q <= 1'b0;
            enc_pipe_last_q <= 1'b0;
            hj_v_prev_q <= '0;
            previous_raw_q <= '0;
            y_byte_offset_q <= '0;
            y_rand_bytes_used_q <= '0;
            x_rand_bytes_used_q <= '0;
            y_tail_replayed_q <= 1'b0;
            support_raw_hi_q <= '0;
            support_aligned_hi_q <= '0;
            support_replay_word_q <= 1'b0;
            support_sample_done_q <= 1'b0;
            support_id_q <= '0;
            copy_req_q <= '0;
            copy_rsp_q <= '0;
            hi_lane_q <= '0;
            hash_lane_q <= '0;
            hash_low_q <= '0;
            clear_addr_q <= '0;
            scatter_index_q <= '0;
            scatter_value_q <= '0;
            xor_addr_q <= '0;
            enc_mul_phase_q <= 1'b0;
            sponge_outstanding_q <= 1'b0;
            sampler_outstanding_q <= 1'b0;
            mul_outstanding_q <= 1'b0;
            slot_valid_q <= '0;
            product_valid_q <= 1'b0;
            enc_early_mul_q <= 1'b0;
            kg_early_mul_q <= 1'b0;
            x_direct_q <= 1'b0;
            rebuild_q <= 1'b0;
            rebuild_req_q <= '0;
            rebuild_rsp_q <= '0;
            dc_hj_codec_q <= 1'b0;
            dc_hj_done_q <= 1'b0;
            dec_h_run_q <= 1'b0;
            dec_h_ready_q <= 1'b0;
            r2_valid_q <= 1'b0;
            rd_vec_q <= '0;
            rd_half_q <= 1'b0;
            enc_hash_cycles_q <= '0;
            enc_support_cycles_q <= '0;
            enc_mul_cycles_q <= '0;
            enc_vector_cycles_q <= '0;
            for (int slot = 0; slot < 7; slot++) slot_owner_q[slot] <= OWN_IDLE;
        end else begin
            msg_start_q <= 1'b0;
            sp_start_q <= 1'b0;
            rng_capture_q <= 1'b0;
            if (rng_use_replay && rng_r2_phase && samp_done) rng_r2_done_q <= 1'b1;
            samp_start_q <= 1'b0;
            mul_start_q <= 1'b0;
            codec_start_q <= 1'b0;

            if (FO_PIPELINE && fo_pending_q)
                fo_mismatch_q <= fo_mismatch_q | (|fo_bad_q);

            if (s_ram_re || u_ram_re || mem_result_re) begin
                rd_vec_q <= rd_vec;
                rd_half_q <= rd_addr[0];
            end
            if (sp_launch) sponge_outstanding_q <= 1'b1;
            else if (sp_done) sponge_outstanding_q <= 1'b0;
            if (samp_start_q) sampler_outstanding_q <= 1'b1;
            else if (samp_done) sampler_outstanding_q <= 1'b0;
            if (mul_start_q) mul_outstanding_q <= 1'b1;
            else if (mul_done) mul_outstanding_q <= 1'b0;

            if (key_fire) begin
                if (!key_count_q[0]) key_low_q <= key_data;
                if (key_count_q == 9'd276) key_tail_byte_q <= key_data[7:0];
                if (key_last || key_count_q == 9'd276) begin
                    key_loaded_q <= key_last && (key_count_q == 9'd276);
                    slot_valid_q[SLOT4] <= key_last && (key_count_q == 9'd276);
                    key_count_q <= '0;
                end else begin
                    key_count_q <= key_count_q + 1'b1;
                    if (key_count_q == 0) begin
                        key_loaded_q <= 1'b0;
                        slot_valid_q[SLOT4] <= 1'b0;
                    end
                end
            end

            if (ct_fire) begin
                if (ct_count_q == 0) begin
                    ct_loaded_q <= 1'b0;
                    slot_valid_q[SLOT2] <= 1'b0;
                    slot_valid_q[SLOT3] <= 1'b0;
                end
                if (ct_count_q < 10'd276 && !ct_count_q[0])
                    ct_low_q <= ct_data;
                if (ct_count_q == 10'd276) begin
                    ct_uv_boundary_q <= ct_data;
                    ct_carry_q <= ct_data[63:8];
                end else if (ct_count_q >= 10'd277 && ct_count_q <= 10'd552) begin
                    if (ct_count_q[0]) ct_v_low_q <= {ct_data[7:0], ct_carry_q};
                    ct_carry_q <= ct_data[63:8];
                    if (ct_count_q == 10'd552) ct_vs_boundary_q <= ct_data;
                end else if (ct_count_q == 10'd553) begin
                    ct_salt_mid_q <= ct_data;
                    ct_salt_q[63:0] <= {ct_data[7:0], ct_carry_q};
                    ct_carry_q <= ct_data[63:8];
                end else if (ct_count_q == 10'd554) begin
                    ct_salt_q[127:64] <= {ct_data[7:0], ct_carry_q};
                end
                if (ct_last || ct_count_q == 10'd554) begin
                    ct_loaded_q <= ct_last && (ct_count_q == 10'd554);
                    slot_valid_q[SLOT2] <= ct_last && (ct_count_q == 10'd554);
                    slot_valid_q[SLOT3] <= ct_last && (ct_count_q == 10'd554);
                    ct_count_q <= '0;
                end else ct_count_q <= ct_count_q + 1'b1;
            end

            if (kg_flow) begin
                enc_pipe_valid_q <= 1'b0;
            end else if (enc_src_ready) begin
                enc_pipe_valid_q <= enc_msg_valid;
                if (enc_msg_valid) begin
                    enc_pipe_data_q <= enc_msg_data;
                    enc_pipe_keep_q <= enc_msg_keep;
                    enc_pipe_last_q <= enc_msg_last;
                    enc_pipe_beat_q <= enc_msg_beat_q;
                end
            end

            if (enc_src_fire)
                enc_msg_beat_q <= enc_msg_beat_q + 1'b1;
            if (hash_state == EC_HH_RUN || hash_state == DC_HH_RUN || hash_state == DC_HJ_RUN) begin
                if (mem_seq_re) hh_issue_count_q <= hh_issue_count_q + 1'b1;
                hh_read_pending_q <= mem_seq_re ||
                                     (hh_read_pending_q && !mem_seq_rvalid);
                case ({hh_word_pop, mem_seq_rvalid})
                    2'b01: begin
                        if (!hh_buf_valid_q) begin
                            hh_buf_q <= mem_seq_rdata;
                            hh_buf_valid_q <= 1'b1;
                        end else begin
                            hh_next_buf_q <= mem_seq_rdata;
                            hh_next_valid_q <= 1'b1;
                        end
                    end
                    2'b10: begin
                        if (hh_next_valid_q) begin
                            hh_buf_q <= hh_next_buf_q;
                            hh_buf_valid_q <= 1'b1;
                            hh_next_valid_q <= 1'b0;
                        end else begin
                            hh_buf_valid_q <= 1'b0;
                        end
                    end
                    2'b11: begin
                        if (hh_next_valid_q) begin
                            hh_buf_q <= hh_next_buf_q;
                            hh_next_buf_q <= mem_seq_rdata;
                            hh_buf_valid_q <= 1'b1;
                            hh_next_valid_q <= 1'b1;
                        end else begin
                            hh_buf_q <= mem_seq_rdata;
                            hh_buf_valid_q <= 1'b1;
                            hh_next_valid_q <= 1'b0;
                        end
                    end
                    default: ;
                endcase
                if (hash_state == DC_HJ_RUN && hh_word_pop &&
                    enc_msg_beat_q >= 283 && enc_msg_beat_q < 558)
                    hj_v_prev_q <= hh_head[127:120];
            end

            if (RESIDUAL_QUEUE && state_q == DC_CODEC_FEED && codec_mem_re)
                dec_codec_read_addr_q <= dec_codec_read_addr_q + 1'b1;
            if (!RESIDUAL_QUEUE && state_q == DC_CODEC_FEED && codec_mem_re)
                dec_codec_read_pending_q <= 1'b1;
            if (!RESIDUAL_QUEUE && state_q == DC_CODEC_FEED && codec_mem_rvalid &&
                dec_codec_read_pending_q) begin
                dec_codec_word_q <= DIRECT_RESIDUAL ?
                    codec_mem_rdata ^ result_ram_rdata : codec_mem_rdata;
                dec_codec_word_addr_q <= dec_codec_read_addr_q;
                dec_codec_read_addr_q <= dec_codec_read_addr_q + 1'b1;
                dec_codec_read_pending_q <= 1'b0;
                dec_codec_input_pending_q <= 1'b1;
            end
            if (dec_codec_input_pending_q && codec_in_ready)
                dec_codec_input_pending_q <= 1'b0;
            if (state_q == DC_CODEC_FEED && codec_out_valid && codec_out_ready)
                dec_m_q <= codec_out_word;

            if (codec_input_pending_q && codec_in_ready)
                codec_input_pending_q <= 1'b0;
            if (codec_out_valid && codec_out_ready && codec_out_keep == 16'hffff &&
                !(op_mode_q == DECAPS && !dec_reenc_q))
                codec_addr_q <= codec_addr_q + 1'b1;
            if (codec_done) begin
                codec_done_q <= 1'b1;
                slot_valid_q[SLOT6] <= 1'b1;
                slot_owner_q[SLOT6] <= OWN_IDLE;
            end

            if (s1_raw_consume) previous_raw_q <= s1_raw_word;
`ifdef HQC51_PARALLEL_H
            if (kg_h_sq_valid) begin
                if (hash_lane_q[0] && kg_h_sq_two) hash_low_q <= kg_h_sq_hi;
                else if (!hash_lane_q[0] && !kg_h_sq_two && hash_lane_q!=9'd276)
                    hash_low_q <= kg_h_sq_data;
                if (hash_lane_q==9'd276) begin
                    slot_valid_q[SLOT0] <= 1'b1;
                    slot_owner_q[SLOT0] <= OWN_IDLE;
                end else hash_lane_q <= hash_lane_q+(kg_h_sq_two ? 9'd2 : 9'd1);
            end
`endif
            if (state_q == ST_X_SAMPLE && s1_raw_consume) begin
                if (y_byte_offset_q != 0) y_tail_replayed_q <= 1'b1;
            end
            if ((state_q == EC_R2_SAMPLE || (rng_use_replay && state_q == EC_H_RUN)) && raw_random_fire)
                previous_raw_q <= raw_random_word;
            if ((state_q == EC_E_CLEAR || state_q == EC_E_SAMPLE) && raw_random_fire) begin
                support_aligned_hi_q <= raw_random_word[31:0];
                support_raw_hi_q <= raw_random_word[63:32];
            end
            if ((state_q == EC_R1_CLEAR || state_q == EC_R1_SAMPLE) &&
                support_replay_word_q &&
                samp_rand_valid && samp_rand_ready)
                support_replay_word_q <= 1'b0;

            if (op_mode_q == ENCAPS && state_q != ST_IDLE && state_q != ST_DONE) begin
                if (state_q == EC_HH_RUN || state_q == EC_G_RUN || state_q == EC_H_RUN)
                    enc_hash_cycles_q <= enc_hash_cycles_q + 1'b1;
                else if (state_q >= EC_R2_SAMPLE && state_q <= EC_R1_SCAT_MEM)
                    enc_support_cycles_q <= enc_support_cycles_q + 1'b1;
                else if (state_q == EC_MUL_ISSUE || state_q == EC_MUL_RUN ||
                         state_q == EC_S_PREP || state_q == EC_S_PREP_WAIT)
                    enc_mul_cycles_q <= enc_mul_cycles_q + 1'b1;
                else
                    enc_vector_cycles_q <= enc_vector_cycles_q + 1'b1;
            end

            if ((enc_early_mul_q || kg_early_mul_q) && mul_done) begin
                slot_owner_q[SLOT0] <= OWN_IDLE;
                slot_owner_q[SLOT3] <= OWN_IDLE;
                slot_valid_q[SLOT3] <= 1'b1;
                product_valid_q <= 1'b1;
            end
            if (!HASH_MUL_OVERLAP && state_q == DC_HH_RUN && mul_done) begin
                slot_owner_q[SLOT2] <= OWN_IDLE;
                product_valid_q <= 1'b1;
            end

            if (dc_hj_codec_q && !dec_h_run_q && sp_sq_valid && sp_sq_ready) begin
                k_bar_q[64*hash_lane_q +: 64] <= sp_sq_data;
                if (hash_lane_q == 3) dc_hj_done_q <= 1'b1;
                else hash_lane_q <= hash_lane_q + 1'b1;
            end

            // Once H_J has returned its key, reuse the same sponge while the
            // codec finishes. A writes H; B still serves residual V reads.
            if (DEC_H_OVERLAP && state_q == DC_CODEC_FEED && dc_hj_codec_q &&
                dc_hj_done_q && !sp_busy && !codec_done && !codec_done_q &&
                !dec_h_run_q && !dec_h_ready_q) begin
                dec_h_run_q <= 1'b1;
                slot_owner_q[SLOT0] <= OWN_HASH;
                enc_msg_beat_q <= '0;
                hash_lane_q <= '0;
                sp_start_q <= 1'b1;
            end
            if (dec_h_run_q && sp_sq_valid && sp_sq_ready) begin
                if (!hash_lane_q[0] && hash_lane_q != 9'd276) hash_low_q <= sp_sq_data;
                if (hash_lane_q == 9'd276) begin
                    dec_h_run_q <= 1'b0;
                    dec_h_ready_q <= 1'b1;
                    slot_valid_q[SLOT0] <= 1'b1;
                    slot_owner_q[SLOT0] <= OWN_IDLE;
                end else hash_lane_q <= hash_lane_q + 1'b1;
            end

            case (state_q)
                ST_IDLE: if (start_accept) begin
                    op_mode_q <= mode;
                    rng_reenc_q <= 1'b0;
                    pc_q <= '0;
                    product_valid_q <= 1'b0;
                    enc_early_mul_q <= 1'b0;
                    kg_early_mul_q <= 1'b0;
                    x_direct_q <= 1'b0;
                    dc_hj_codec_q <= 1'b0;
                    dc_hj_done_q <= 1'b0;
                    dec_h_ready_q <= 1'b0;
                    r2_valid_q <= 1'b0;
                    enc_mul_phase_q <= 1'b0;
                    enc_hash_cycles_q <= '0;
                    enc_support_cycles_q <= '0;
                    enc_mul_cycles_q <= '0;
                    enc_vector_cycles_q <= '0;
                    for (int slot = 0; slot < 7; slot++) slot_owner_q[slot] <= OWN_IDLE;
                    if (mode == KEYGEN) begin
                        slot_valid_q <= '0;
                        hi_lane_q <= '0;
                        y_tail_replayed_q <= 1'b0;
`ifdef HQC51_KEYGEN
                        state_q <= ST_V51_SEED;
`else
                        msg_start_q <= 1'b1;
                        sp_start_q <= 1'b1;
                        state_q <= ST_HI_RUN;
`endif
                    end else if (mode == ENCAPS) begin
                        slot_valid_q <= 7'b0010000;
                        key_loaded_q <= 1'b0;
                        enc_seed_ek_q <= seed_ek_in;
                        enc_m_q <= m_in;
                        enc_salt_q <= salt_in;
                        enc_msg_beat_q <= '0;
                        hh_buf_valid_q <= 1'b0;
                        hh_next_valid_q <= 1'b0;
                        hh_read_pending_q <= 1'b0;
                        hh_issue_count_q <= '0;
                        hash_ek_q <= '0;
                        k_theta_q <= '0;
                        hash_lane_q <= '0;
                        sp_start_q <= 1'b1;
                        state_q <= EC_HH_RUN;
                    end else begin
                        slot_valid_q <= 7'b0011100;
                        key_loaded_q <= 1'b0;
                        ct_loaded_q <= 1'b0;
                        enc_seed_ek_q <= seed_ek_in;
                        dec_seed_dk_q <= seed_dk_in;
                        dec_sigma_q <= sigma_in;
                        enc_salt_q <= ct_salt_q;
                        enc_msg_beat_q <= '0;
                        hh_buf_valid_q <= 1'b0;
                        hh_next_valid_q <= 1'b0;
                        hh_read_pending_q <= 1'b0;
                        hh_issue_count_q <= '0;
                        hash_ek_q <= '0;
                        k_theta_q <= '0;
                        k_bar_q <= '0;
                        k_dec_q <= '0;
                        dec_reenc_q <= 1'b0;
                        // Noncanonical U cannot match any regenerated ciphertext.
                        // Keep its original bytes for hash J, regardless of the ring input mask.
                        fo_mismatch_q <= HQC51_BASELINE && |ct_uv_boundary_q[7:5];
                        hash_lane_q <= '0;
`ifdef HQC51_KEYGEN
                        slot_valid_q <= 7'b0001100;
                        rebuild_q <= 1'b1;
                        rebuild_req_q <= '0;
                        rebuild_rsp_q <= '0;
                        y_tail_replayed_q <= 1'b0;
                        state_q <= ST_V51_SEED;
`else
                        sp_start_q <= 1'b1;
                        if (HASH_MUL_OVERLAP) state_q <= DC_HH_RUN;
                        else begin
                            samp_start_q <= 1'b1;
                            state_q <= DC_Y_PREP;
                        end
`endif
                    end
                end

`ifdef HQC51_KEYGEN
                ST_V51_SEED: if (seed_done) begin
                    seed_dk <= seed_new_dk;
                    seed_ek <= seed_new_ek;
                    if (rebuild_q) begin
                        enc_seed_ek_q <= seed_new_ek;
                        dec_sigma_q <= seed_new_sigma;
                    end
                    pc_q <= PARALLEL_H ? 3'd1 : 3'd3;
                    hash_lane_q <= '0;
                    msg_start_q <= 1'b1;
                    sp_start_q <= 1'b1;
                    slot_owner_q[SLOT0] <= OWN_HASH;
                    samp_start_q <= PARALLEL_H;
                    state_q <= PARALLEL_H ? ST_Y_SAMPLE : ST_H_RUN;
                end
                ST_V51_COPY_S: begin
                    if (rebuild_read) rebuild_req_q <= rebuild_req_q + 1'b1;
                    if (COPY_MUL_OVERLAP && rebuild_read && rebuild_req_q == 0) begin
                        product_valid_q <= 1'b0;
                        mul_start_q <= 1'b1;
                        slot_owner_q[SLOT2] <= OWN_MUL;
                    end
                    if (rebuild_valid) begin
                        if (rebuild_rsp_q == WORDS-1) begin
                            key_tail_byte_q <= rebuild_word[7:0];
                            slot_valid_q[SLOT4] <= 1'b1;
                            slot_owner_q[SLOT4] <= OWN_IDLE;
                            rebuild_q <= 1'b0;
                            r2_valid_q <= 1'b1;
                            product_valid_q <= 1'b0;
                            if (COPY_MUL_OVERLAP) begin
                                slot_owner_q[SLOT2] <= OWN_HASH_MUL;
                                slot_owner_q[SLOT4] <= OWN_HASH;
                                enc_msg_beat_q <= '0;
                                hash_lane_q <= '0;
                                sp_start_q <= 1'b1;
                                state_q <= DC_HH_RUN;
                            end else state_q <= DC_Y_PREP;
                        end else rebuild_rsp_q <= rebuild_rsp_q + 1'b1;
                    end
                end
`endif
                ST_HI_RUN: if (sp_sq_valid && sp_sq_ready) begin
                    if (hi_lane_q < 4) seed_dk[64*hi_lane_q +: 64] <= sp_sq_data;
                    else seed_ek[64*(hi_lane_q-4) +: 64] <= sp_sq_data;
                    if (hi_lane_q == 7) begin
                        pc_q <= 3'd3;
                        hash_lane_q <= '0;
                        msg_start_q <= 1'b1;
                        sp_start_q <= 1'b1;
                        slot_owner_q[SLOT0] <= OWN_HASH;
                        state_q <= ST_H_RUN;
                    end else hi_lane_q <= hi_lane_q + 1'b1;
                end

                ST_Y_SAMPLE: if (samp_done) begin
                    y_rand_bytes_used_q <= samp_rand_bytes_used;
                    y_byte_offset_q <= samp_rand_bytes_used[2:0];
                    copy_req_q <= '0;
                    copy_rsp_q <= '0;
                    state_q <= ST_Y_COPY;
                end

                ST_Y_COPY: begin
                    if (!DIRECT_INDEX && copy_req_q < OMEGA) copy_req_q <= copy_req_q + 3'd4;
                    if (DIRECT_INDEX || samp_idx_rvalid != 0) begin
                        if ((DIRECT_INDEX || copy_rsp_q + 3'd4 >= OMEGA) &&
                            h_join_open && kg_h_ready_q && (!PARALLEL_H || mem_mul_ready)) begin
                            pc_q <= 3'd2;
                            samp_start_q <= 1'b1;
                            kg_early_mul_q <= 1'b1;
                            slot_owner_q[SLOT0] <= OWN_MUL;
                            slot_owner_q[SLOT3] <= OWN_MUL;
                            mul_start_q <= 1'b1;
                            state_q <= ST_X_SAMPLE;
                        end else copy_rsp_q <= copy_rsp_q + 3'd4;
                    end
                end

                ST_X_SAMPLE: if (samp_done) begin
                    x_rand_bytes_used_q <= samp_rand_bytes_used;
                    if (x_direct_arm) begin
                        x_direct_q <= 1'b1;
                        xor_addr_q <= '0;
                        state_q <= ST_MUL_RUN;
                    end else state_q <= ST_X_STOP;
                end else if (x_flush_arm) x_direct_q <= 1'b1;

                ST_X_STOP: if (sp_done) begin
                    clear_addr_q <= '0;
                    slot_owner_q[SLOT1] <= OWN_SEQ;
                    state_q <= ST_PREP_CLEAR;
                end

                ST_H_RUN: if (sp_sq_valid && sp_sq_ready) begin
                    if (!hash_lane_q[0] && hash_lane_q != 9'd276) hash_low_q <= sp_sq_data;
                    if (hash_lane_q == 9'd276) begin
                        slot_valid_q[SLOT0] <= 1'b1;
                        slot_owner_q[SLOT0] <= OWN_IDLE;
                        pc_q <= 3'd1;
                        msg_start_q <= 1'b1;
                        sp_start_q <= 1'b1;
                        samp_start_q <= 1'b1;
                        state_q <= ST_Y_SAMPLE;
                    end else hash_lane_q <= hash_lane_q + 1'b1;
                end

                ST_PREP_CLEAR: begin
                    if (DENSE_SUPPORT || clear_addr_q == WORDS-1) begin
                        if (mem_mul_ready) begin
                            scatter_index_q <= '0;
                            state_q <= ST_SCAT_IDX_REQ;
                        end else state_q <= ST_PREP_WAIT;
                    end else clear_addr_q <= clear_addr_q + 1'b1;
                end

                ST_PREP_WAIT: if (mem_mul_ready) begin
                    scatter_index_q <= '0;
                    state_q <= ST_SCAT_IDX_REQ;
                end

                ST_SCAT_IDX_REQ: state_q <= DENSE_SUPPORT ? ST_SCAT_MEM_WAIT : ST_SCAT_IDX_WAIT;
                ST_SCAT_IDX_WAIT: if (samp_idx_rvalid[0]) begin
                    scatter_value_q <= samp_idx_rdata_flat[LOGN-1:0];
                    state_q <= ST_SCAT_MEM_WAIT;
                end
                ST_SCAT_MEM_WAIT: if (DENSE_SUPPORT ? dense_last : mem_seq_rvalid) begin
                    if (DENSE_SUPPORT || scatter_index_q == OMEGA-1) begin
                        slot_valid_q[SLOT1] <= 1'b1;
                        slot_owner_q[SLOT1] <= OWN_IDLE;
                        xor_addr_q <= '0;
                        if (product_valid_q || mul_done) begin
                            pc_q <= 3'd5;
                            state_q <= ST_XOR_ISSUE;
                        end else begin
                            pc_q <= 3'd4;
                            state_q <= ST_MUL_RUN;
                        end
                    end else begin
                        scatter_index_q <= scatter_index_q + 1'b1;
                        state_q <= ST_SCAT_IDX_REQ;
                    end
                end

                ST_MUL_ISSUE: if (mul_issue_ready) begin
                    slot_owner_q[SLOT0] <= OWN_MUL;
                    slot_owner_q[SLOT3] <= OWN_MUL;
                    mul_start_q <= 1'b1;
                    state_q <= ST_MUL_RUN;
                end
                ST_MUL_RUN: if (mul_done) begin
                    slot_owner_q[SLOT0] <= OWN_IDLE;
                    slot_owner_q[SLOT3] <= OWN_IDLE;
                    slot_valid_q[SLOT3] <= 1'b1;
                    product_valid_q <= 1'b1;
                    if (u_stream_seen_q) begin
                        slot_valid_q[SLOT2] <= 1'b1;
                        pc_q <= 3'd6;
`ifdef HQC51_KEYGEN
                        kg_early_mul_q <= 1'b0;
                        state_q <= !rebuild_q ? ST_DONE : COPY_MUL_OVERLAP ? DC_Y_PREP : ST_V51_COPY_S;
`else
                        state_q <= ST_DONE;
`endif
                    end else begin
                        pc_q <= 3'd5;
                        xor_addr_q <= '0;
                        state_q <= ST_XOR_ISSUE;
                    end
                end else if (pk_stream_write) xor_addr_q <= xor_addr_q + 1'b1;
                ST_XOR_ISSUE: if (xor_issue_ready) begin
                    slot_owner_q[SLOT1] <= OWN_SEQ;
                    slot_owner_q[SLOT3] <= OWN_SEQ;
                    slot_owner_q[SLOT2] <= OWN_SEQ;
                    state_q <= ST_XOR_READ;
                end
                ST_XOR_READ: state_q <= ST_XOR_WRITE;
                ST_XOR_WRITE: if (mem_seq_rvalid && result_ram_rvalid) begin
                    if (xor_addr_q == WORDS-1) begin
                        slot_valid_q[SLOT2] <= 1'b1;
                        slot_owner_q[SLOT1] <= OWN_IDLE;
                        slot_owner_q[SLOT3] <= OWN_IDLE;
                        slot_owner_q[SLOT2] <= OWN_IDLE;
                        pc_q <= 3'd6;
`ifdef HQC51_KEYGEN
                        kg_early_mul_q <= 1'b0;
                        state_q <= !rebuild_q ? ST_DONE : COPY_MUL_OVERLAP ? DC_Y_PREP : ST_V51_COPY_S;
`else
                        state_q <= ST_DONE;
`endif
                    end else xor_addr_q <= xor_addr_q + 1'b1;
                end

                EC_HH_RUN: if (sp_sq_valid && sp_sq_ready) begin
                    hash_ek_q[64*hash_lane_q +: 64] <= sp_sq_data;
                    if (hash_lane_q == 3) begin
                        enc_msg_beat_q <= '0;
                        hash_lane_q <= '0;
                        sp_start_q <= 1'b1;
                        state_q <= EC_G_RUN;
                    end else hash_lane_q <= hash_lane_q + 1'b1;
                end

                EC_G_RUN: if (sp_sq_valid && sp_sq_ready) begin
                    k_theta_q[64*hash_lane_q +: 64] <= sp_sq_data;
                    if (hash_lane_q == 7) begin
                        enc_msg_beat_q <= '0;
                        hash_lane_q <= '0;
                        slot_owner_q[SLOT0] <= (dec_h_ready_q || retain_rebuilt_h) ? OWN_IDLE : OWN_HASH;
                        sp_start_q <= !dec_h_ready_q;
                        if (rng_normal || (dec_reenc_q && !dec_h_ready_q)) begin
                            rng_reenc_q <= !rng_normal;
                            rng_capture_q <= 1'b1;
                            samp_start_q <= tap_r2;
                            rng_r2_done_q <= 1'b0;
                            codec_addr_q <= '0;
                            codec_done_q <= 1'b0;
                            codec_input_pending_q <= 1'b1;
                            codec_start_q <= 1'b1;
                            slot_owner_q[SLOT5] <= OWN_SEQ;
                            state_q <= EC_RNG_PREFILL;
                        end else state_q <= EC_H_RUN;
                    end else hash_lane_q <= hash_lane_q + 1'b1;
                end

                EC_RNG_PREFILL: begin
                    if (EARLY_R2_MUL && tap_prefill && rng_r2_done_q &&
                        !enc_early_mul_q && mem_mul_ready && !product_valid_q &&
                        !mul_busy && !mul_outstanding_q) begin
                        enc_early_mul_q <= 1'b1;
                        slot_owner_q[SLOT0] <= OWN_MUL;
                        slot_owner_q[SLOT3] <= OWN_MUL;
                        mul_start_q <= 1'b1;
                    end
                    if (rng_capture_done) begin
                        enc_msg_beat_q <= '0;
                        hash_lane_q <= '0;
                        support_id_q <= 0;
                        sp_start_q <= !retain_rebuilt_h;
                        samp_start_q <= !tap_r2;
                        state_q <= retain_rebuilt_h ? EC_R2_SAMPLE : EC_H_RUN;
                    end
                end

                EC_H_RUN: if (dec_h_ready_q || (sp_sq_valid && sp_sq_ready)) begin
                    if (!hash_lane_q[0] && hash_lane_q != 9'd276) hash_low_q <= sp_sq_data;
                    if (dec_h_ready_q || hash_lane_q == 9'd276) begin
                        dec_h_ready_q <= 1'b0;
                        slot_valid_q[SLOT0] <= 1'b1;
                        slot_owner_q[SLOT0] <= OWN_IDLE;
                        enc_msg_beat_q <= '0;
                        support_id_q <= 0;
                        if (rng_use_replay) begin
                            if (samp_done || rng_r2_done_q) begin
                                support_raw_hi_q <= previous_raw_q[63:32];
                                copy_req_q <= '0;
                                copy_rsp_q <= '0;
                                state_q <= EC_R2_COPY;
                            end else state_q <= EC_R2_SAMPLE;
                        end else begin
                            codec_addr_q <= '0;
                            codec_done_q <= 1'b0;
                            codec_input_pending_q <= 1'b1;
                            sp_start_q <= 1'b1;
                            samp_start_q <= 1'b1;
                            codec_start_q <= 1'b1;
                            state_q <= EC_R2_SAMPLE;
                        end
                    end else hash_lane_q <= hash_lane_q + 1'b1;
                end

                EC_R2_SAMPLE: if (samp_done || (tap_r2 && rng_r2_done_q)) begin
                    support_raw_hi_q <= previous_raw_q[63:32];
                    copy_req_q <= '0;
                    copy_rsp_q <= '0;
                    state_q <= EC_R2_COPY;
                end

                EC_R2_COPY: begin
                    if (!DIRECT_INDEX && copy_req_q < OMEGA_R) copy_req_q <= copy_req_q + 3'd4;
                    if (DIRECT_INDEX || samp_idx_rvalid != 0) begin
                        if (DIRECT_INDEX || copy_rsp_q + 3'd4 >= OMEGA_R) begin
                            r2_valid_q <= 1'b1;
                            if (codec_done_q) begin
                                clear_addr_q <= '0;
                                slot_owner_q[SLOT5] <= OWN_SEQ;
                                support_id_q <= 1;
                                support_sample_done_q <= 1'b0;
                                samp_start_q <= 1'b1;
                                state_q <= EC_E_CLEAR;
                            end else state_q <= EC_CODEC_WAIT;
                        end else copy_rsp_q <= copy_rsp_q + 3'd4;
                    end
                end

                EC_CODEC_WAIT: if (codec_done_q) begin
                    clear_addr_q <= '0;
                    slot_owner_q[SLOT5] <= OWN_SEQ;
                    support_id_q <= 1;
                    support_sample_done_q <= 1'b0;
                    samp_start_q <= 1'b1;
                    state_q <= EC_E_CLEAR;
                end

                EC_E_CLEAR: begin
                    // B reads immutable H while A clears/scatters E and R1.
                    if (!enc_early_mul_q && r2_valid_q && mem_mul_ready &&
                        !mul_busy && !mul_outstanding_q) begin
                        enc_early_mul_q <= 1'b1;
                        slot_owner_q[SLOT0] <= OWN_MUL;
                        slot_owner_q[SLOT3] <= OWN_MUL;
                        mul_start_q <= 1'b1;
                    end
                    if (samp_done) support_sample_done_q <= 1'b1;
                    if (DENSE_SUPPORT || clear_addr_q == WORDS-1) begin
                        if (support_sample_done_q || samp_done) begin
                            support_replay_word_q <= SUPPORT_HALF_WORD;
                            scatter_index_q <= '0;
                            state_q <= EC_E_SCAT_REQ;
                        end else state_q <= EC_E_SAMPLE;
                    end else clear_addr_q <= clear_addr_q + 1'b1;
                end

                EC_E_SAMPLE: if (samp_done) begin
                    support_sample_done_q <= 1'b1;
                    support_replay_word_q <= SUPPORT_HALF_WORD;
                    scatter_index_q <= '0;
                    state_q <= EC_E_SCAT_REQ;
                end
                EC_E_SCAT_REQ: state_q <= DENSE_SUPPORT ? EC_E_SCAT_MEM : EC_E_SCAT_WAIT;
                EC_E_SCAT_WAIT: if (samp_idx_rvalid[0]) begin
                    scatter_value_q <= samp_idx_rdata_flat[LOGN-1:0];
                    state_q <= EC_E_SCAT_MEM;
                end
                EC_E_SCAT_MEM: if (DENSE_SUPPORT ? dense_last : mem_seq_rvalid) begin
                    if (DENSE_SUPPORT || scatter_index_q == OMEGA_E-1) begin
                        slot_valid_q[SLOT5] <= 1'b1;
                        slot_owner_q[SLOT5] <= OWN_IDLE;
                        clear_addr_q <= '0;
                        slot_owner_q[SLOT1] <= OWN_SEQ;
                        support_id_q <= 2;
                        support_sample_done_q <= 1'b0;
                        samp_start_q <= 1'b1;
                        state_q <= EC_R1_CLEAR;
                    end else begin
                        scatter_index_q <= scatter_index_q + 1'b1;
                        state_q <= EC_E_SCAT_REQ;
                    end
                end

                EC_R1_CLEAR: begin
                    if (samp_done) support_sample_done_q <= 1'b1;
                    if (DENSE_SUPPORT || clear_addr_q == WORDS-1) begin
                        if (support_sample_done_q || samp_done)
                            state_q <= EC_R1_STOP;
                        else state_q <= EC_R1_SAMPLE;
                    end else clear_addr_q <= clear_addr_q + 1'b1;
                end

                EC_R1_SAMPLE: if (samp_done) begin
                    support_sample_done_q <= 1'b1;
                    state_q <= EC_R1_STOP;
                end
                EC_R1_STOP: if (sp_done || rng_use_replay) begin
                    scatter_index_q <= '0;
                    if (direct_r1) begin
                        slot_owner_q[SLOT1] <= OWN_IDLE;
                        enc_mul_phase_q <= 1'b0;
                        xor_addr_q <= '0;
                        state_q <= EC_MUL_RUN;
                    end else state_q <= EC_R1_SCAT_REQ;
                end
                EC_R1_SCAT_REQ: state_q <= DENSE_SUPPORT ? EC_R1_SCAT_MEM : EC_R1_SCAT_WAIT;
                EC_R1_SCAT_WAIT: if (samp_idx_rvalid[0]) begin
                    scatter_value_q <= samp_idx_rdata_flat[LOGN-1:0];
                    state_q <= EC_R1_SCAT_MEM;
                end
                EC_R1_SCAT_MEM: if (DENSE_SUPPORT ? dense_last : mem_seq_rvalid) begin
                    if (DENSE_SUPPORT || scatter_index_q == OMEGA_R-1) begin
                        slot_valid_q[SLOT1] <= 1'b1;
                        slot_owner_q[SLOT1] <= OWN_IDLE;
                        enc_mul_phase_q <= 1'b0;
                        xor_addr_q <= '0;
                        if (product_valid_q || mul_done) state_q <= EC_U_XOR_ISSUE;
                        else state_q <= EC_MUL_RUN;
                    end else begin
                        scatter_index_q <= scatter_index_q + 1'b1;
                        state_q <= EC_R1_SCAT_REQ;
                    end
                end

                EC_MUL_ISSUE: if (enc_mul_issue_ready) begin
                    slot_owner_q[enc_mul_source] <= OWN_MUL;
                    slot_owner_q[SLOT3] <= OWN_MUL;
                    mul_start_q <= 1'b1;
                    state_q <= EC_MUL_RUN;
                end
                EC_MUL_RUN: if (mul_done) begin
                    slot_owner_q[enc_mul_source] <= OWN_IDLE;
                    slot_owner_q[SLOT3] <= OWN_IDLE;
                    slot_valid_q[SLOT3] <= 1'b1;
                    product_valid_q <= 1'b1;
                    if (!enc_mul_phase_q && u_stream_seen_q) begin
                        slot_valid_q[SLOT2] <= 1'b1;
                        product_valid_q <= 1'b0;
                        enc_early_mul_q <= 1'b0;
                        enc_mul_phase_q <= 1'b1;
                        slot_owner_q[SLOT4] <= OWN_SEQ;
                        state_q <= EC_S_PREP;
                    end else if (fo_v_retire) begin
                        slot_owner_q[SLOT6] <= OWN_IDLE;
                        state_q <= EC_FO_FINALIZE;
                    end else begin
                        xor_addr_q <= '0;
                        if (!enc_mul_phase_q) state_q <= EC_U_XOR_ISSUE;
                        else state_q <= FOLD_DENSE_ERROR ? EC_V_XOR_ISSUE : EC_PE_XOR_ISSUE;
                    end
                end else if (pk_stream_write || fo_v_fire) xor_addr_q <= xor_addr_q + 1'b1;

                EC_U_XOR_ISSUE: if (enc_u_issue_ready) begin
                    slot_owner_q[SLOT1] <= OWN_SEQ;
                    slot_owner_q[SLOT3] <= OWN_SEQ;
                    slot_owner_q[SLOT2] <= OWN_SEQ;
                    state_q <= EC_U_XOR_READ;
                end
                EC_U_XOR_READ: state_q <= EC_U_XOR_WRITE;
                EC_U_XOR_WRITE: if (mem_seq_rvalid && result_ram_rvalid) begin
                    if (op_mode_q == DECAPS && dec_reenc_q) begin
                        if (!mem_compare_rvalid) $error("Missing original-u compare response");
                        if (!FO_PIPELINE) fo_mismatch_q <= fo_mismatch_q |
                                         ((mem_seq_rdata ^ result_ram_rdata) != mem_compare_rdata);
                    end
                    if (xor_addr_q == WORDS-1) begin
                        slot_valid_q[SLOT2] <= 1'b1;
                        slot_owner_q[SLOT1] <= OWN_IDLE;
                        slot_owner_q[SLOT3] <= OWN_IDLE;
                        slot_owner_q[SLOT2] <= OWN_IDLE;
                        product_valid_q <= 1'b0;
                        enc_early_mul_q <= 1'b0;
                        enc_mul_phase_q <= 1'b1;
                        slot_owner_q[SLOT4] <= OWN_SEQ;
                        state_q <= EC_S_PREP;
                    end else xor_addr_q <= xor_addr_q + 1'b1;
                end

                EC_S_PREP: begin
                    xor_addr_q <= '0;
                    state_q <= EC_S_PREP_WAIT;
                end
                EC_S_PREP_WAIT: if (mem_mul_ready) begin
                    slot_owner_q[SLOT4] <= OWN_IDLE;
                    state_q <= EC_MUL_ISSUE;
                end

                EC_PE_XOR_ISSUE: if (enc_pe_issue_ready) begin
                    slot_owner_q[SLOT5] <= OWN_SEQ;
                    slot_owner_q[SLOT3] <= OWN_SEQ;
                    state_q <= EC_PE_XOR_READ;
                end
                EC_PE_XOR_READ: state_q <= EC_PE_XOR_WRITE;
                EC_PE_XOR_WRITE: if (mem_seq_rvalid && result_ram_rvalid) begin
                    if (xor_addr_q == WORDS-1) begin
                        slot_owner_q[SLOT5] <= OWN_IDLE;
                        slot_owner_q[SLOT3] <= OWN_IDLE;
                        xor_addr_q <= '0;
                        state_q <= EC_V_XOR_ISSUE;
                    end else xor_addr_q <= xor_addr_q + 1'b1;
                end

                EC_V_XOR_ISSUE: if (enc_v_issue_ready) begin
                    slot_owner_q[SLOT6] <= OWN_SEQ;
                    slot_owner_q[SLOT3] <= OWN_SEQ;
                    state_q <= EC_V_XOR_READ;
                end
                EC_V_XOR_READ: state_q <= EC_V_XOR_WRITE;
                EC_V_XOR_WRITE: if (vector_read_valid && result_ram_rvalid) begin
                    if (op_mode_q == DECAPS && dec_reenc_q) begin
                        if (!mem_compare_rvalid) $error("Missing original-v compare response");
                        if (!FO_PIPELINE) fo_mismatch_q <= fo_mismatch_q |
                                         ((mem_seq_rdata ^ result_ram_rdata) != mem_compare_rdata);
                    end
                    if (xor_addr_q == 8'd137) begin
                        slot_owner_q[SLOT6] <= OWN_IDLE;
                        slot_owner_q[SLOT3] <= OWN_IDLE;
                        if (op_mode_q == DECAPS && dec_reenc_q) begin
                            if (!FO_PIPELINE) fo_mismatch_q <= fo_mismatch_q |
                                ((mem_seq_rdata ^ result_ram_rdata) != mem_compare_rdata);
                            state_q <= EC_FO_FINALIZE;
                        end else begin
                            state_q <= ST_DONE;
                        end
                    end else begin
                        xor_addr_q <= xor_addr_q + 1'b1;
                        if (!vector_aux_pass && !fo_v_stream) state_q <= EC_V_XOR_READ;
                    end
                end

                EC_FO_FINALIZE: begin
                    k_dec_q <= (fo_mismatch_q || (fo_pending_q && (|fo_bad_q))) ?
                               k_bar_q : k_theta_q[255:0];
                    state_q <= ST_DONE;
                end

                DC_HH_RUN: if (sp_sq_valid && sp_sq_ready) begin
                    hash_ek_q[64*hash_lane_q +: 64] <= sp_sq_data;
                    if (hash_lane_q == 3) begin
                        if (!HASH_MUL_OVERLAP) begin
                            slot_owner_q[SLOT4] <= OWN_IDLE;
                            xor_addr_q <= '0;
                            if (EARLY_REJECT_HASH) begin
                                dc_hj_codec_q <= 1'b1;
                                dc_hj_done_q <= 1'b0;
                                enc_msg_beat_q <= '0;
                                hash_lane_q <= '0;
                                hh_buf_valid_q <= 1'b0;
                                hh_next_valid_q <= 1'b0;
                                hh_read_pending_q <= 1'b0;
                                hh_issue_count_q <= '0;
                                hj_v_prev_q <= '0;
                                sp_start_q <= 1'b1;
                            end
                            if (product_valid_q || mul_done) begin
                                slot_owner_q[SLOT2] <= OWN_IDLE;
                                state_q <= DC_EM_ISSUE;
                            end else begin
                                slot_owner_q[SLOT2] <= OWN_MUL;
                                state_q <= DC_MUL_RUN;
                            end
                        end else begin
                        enc_msg_beat_q <= '0;
                        hash_lane_q <= '0;
                        copy_req_q <= '0;
                        copy_rsp_q <= '0;
                        r2_valid_q <= 1'b0;
                        product_valid_q <= 1'b0;
                        sp_start_q <= 1'b1;
                        samp_start_q <= 1'b1;
                        state_q <= DC_Y_PREP;
                        end
                    end else hash_lane_q <= hash_lane_q + 1'b1;
                end

                DC_Y_PREP: begin
`ifdef HQC51_KEYGEN
                    if (COPY_MUL_OVERLAP && rebuild_q) state_q <= ST_V51_COPY_S;
                    else state_q <= DC_MUL_ISSUE;
`else
                    state_q <= DC_Y_SAMPLE;
`endif
                end
                DC_Y_SAMPLE: if (samp_done) begin
                    y_rand_bytes_used_q <= samp_rand_bytes_used;
                    copy_req_q <= '0;
                    copy_rsp_q <= '0;
                    state_q <= DC_Y_COPY;
                end
                DC_Y_COPY: begin
                    if (!DIRECT_INDEX && copy_req_q < OMEGA) copy_req_q <= copy_req_q + 3'd4;
                    if (DIRECT_INDEX || samp_idx_rvalid != 0) begin
                        if (DIRECT_INDEX || copy_rsp_q + 3'd4 >= OMEGA) begin
                            r2_valid_q <= 1'b1;
                            state_q <= DC_Y_STOP;
                        end else copy_rsp_q <= copy_rsp_q + 3'd4;
                    end
                end
                DC_Y_STOP: if (sp_done && mem_mul_ready) begin
                    product_valid_q <= 1'b0;
                    state_q <= DC_MUL_ISSUE;
                end
                DC_MUL_ISSUE: if (dc_mul_issue_ready) begin
                    slot_owner_q[SLOT2] <= OWN_MUL;
                    mul_start_q <= 1'b1;
                    if (HASH_MUL_OVERLAP) begin
                        // H_J uses only immutable ciphertext, sigma and hash_ek.
                        // A reads feed H_J while B serves the sparse multiplier.
                        slot_owner_q[SLOT2] <= OWN_HASH_MUL;
                        slot_owner_q[SLOT3] <= OWN_HASH;
                        hj_early_done_q <= 1'b0;
                        enc_msg_beat_q <= '0;
                        hash_lane_q <= '0;
                        hh_buf_valid_q <= 1'b0;
                        hh_next_valid_q <= 1'b0;
                        hh_read_pending_q <= 1'b0;
                        hh_issue_count_q <= '0;
                        hj_v_prev_q <= '0;
                        sp_start_q <= 1'b1;
                        state_q <= DC_HJ_RUN;
                    end else begin
                        // Hash H(public key) is independent of Y*received_U.
                        slot_owner_q[SLOT2] <= OWN_HASH_MUL;
                        slot_owner_q[SLOT4] <= OWN_HASH;
                        enc_msg_beat_q <= '0;
                        hash_lane_q <= '0;
                        hh_buf_valid_q <= 1'b0;
                        hh_next_valid_q <= 1'b0;
                        hh_read_pending_q <= 1'b0;
                        hh_issue_count_q <= '0;
                        sp_start_q <= 1'b1;
                        state_q <= DC_HH_RUN;
                    end
                end
                DC_MUL_RUN: if (mul_done) begin
                    slot_owner_q[SLOT2] <= OWN_IDLE;
                    if (HASH_MUL_OVERLAP) slot_owner_q[SLOT3] <= OWN_IDLE;
                    product_valid_q <= 1'b1;
                    xor_addr_q <= '0;
                    state_q <= DC_EM_ISSUE;
                end
                DC_EM_READ: state_q <= DC_EM_WRITE;
                DC_EM_ISSUE, DC_EM_WRITE: begin
                    if (dec_residual_ready) begin
                        slot_owner_q[SLOT3] <= OWN_IDLE;
                        if (!DIRECT_RESIDUAL) begin
                            slot_owner_q[SLOT6] <= OWN_SEQ;
                            slot_valid_q[SLOT6] <= 1'b1;
                            product_valid_q <= 1'b0;
                        end
                        dec_codec_read_addr_q <= '0;
                        dec_codec_word_addr_q <= '0;
                        dec_codec_read_pending_q <= 1'b0;
                        dec_codec_input_pending_q <= 1'b0;
                        codec_done_q <= 1'b0;
                        codec_start_q <= 1'b1;
                        if (!HASH_MUL_OVERLAP && !EARLY_REJECT_HASH) begin
                            dc_hj_codec_q <= 1'b1;
                            dc_hj_done_q <= 1'b0;
                            enc_msg_beat_q <= '0;
                            hash_lane_q <= '0;
                            hh_buf_valid_q <= 1'b0;
                            hh_next_valid_q <= 1'b0;
                            hh_read_pending_q <= 1'b0;
                            hh_issue_count_q <= '0;
                            hj_v_prev_q <= '0;
                            sp_start_q <= 1'b1;
                        end
                        state_q <= DC_CODEC_START;
                    end else if (dc_em_issue_ready) begin
                        slot_owner_q[SLOT3] <= OWN_SEQ;
                        slot_owner_q[SLOT6] <= OWN_SEQ;
                        state_q <= DC_EM_READ;
                    end else if (state_q == DC_EM_WRITE && vector_read_valid && result_ram_rvalid) begin
                        xor_addr_q <= xor_addr_q + 1'b1;
                        if (!vector_aux_pass) state_q <= DC_EM_READ;
                    end
                end
                DC_CODEC_START: state_q <= DC_CODEC_FEED;
                DC_CODEC_FEED: if (!dec_h_run_q && (codec_done || (DEC_H_OVERLAP && codec_done_q))) begin
                    if (DIRECT_RESIDUAL) product_valid_q <= 1'b0;
                    if (dc_hj_codec_q) begin
                        if (dc_hj_done_q ||
                            (sp_sq_valid && sp_sq_ready && hash_lane_q == 3))
                            state_q <= DC_G_START;
                        else state_q <= DC_HJ_RUN;
                    end else begin
                    enc_msg_beat_q <= '0;
                    hash_lane_q <= '0;
                    hh_buf_valid_q <= 1'b0;
                    hh_next_valid_q <= 1'b0;
                    hh_read_pending_q <= 1'b0;
                    hh_issue_count_q <= '0;
                    hj_v_prev_q <= '0;
                    if (HASH_MUL_OVERLAP) begin
                        state_q <= DC_G_START;
                    end else begin
                        sp_start_q <= 1'b1;
                        state_q <= DC_HJ_RUN;
                    end
                    end
                end
                DC_HJ_RUN: begin
                    if (HASH_MUL_OVERLAP && mul_done) begin
                        product_valid_q <= 1'b1;
                        slot_owner_q[SLOT2] <= OWN_HASH;
                    end
                    if (sp_sq_valid && sp_sq_ready) begin
                        k_bar_q[64*hash_lane_q +: 64] <= sp_sq_data;
                        if (hash_lane_q == 3) begin
                            if (HASH_MUL_OVERLAP) begin
                                hj_early_done_q <= 1'b1;
                                xor_addr_q <= '0;
                                if (product_valid_q || mul_done) begin
                                    slot_owner_q[SLOT2] <= OWN_IDLE;
                                    slot_owner_q[SLOT3] <= OWN_IDLE;
                                    state_q <= DC_EM_ISSUE;
                                end else state_q <= DC_MUL_RUN;
                            end else state_q <= DC_G_START;
                        end else hash_lane_q <= hash_lane_q + 1'b1;
                    end
                end
                DC_G_START: begin
                    dc_hj_codec_q <= 1'b0;
                    enc_m_q <= dec_m_q;
                    enc_salt_q <= ct_salt_q;
                    dec_reenc_q <= 1'b1;
                    enc_msg_beat_q <= '0;
                    hash_lane_q <= '0;
                    codec_addr_q <= '0;
                    codec_done_q <= 1'b0;
                    sp_start_q <= 1'b1;
                    state_q <= EC_G_RUN;
                end

                ST_DONE: if (release_result) state_q <= ST_IDLE;
                default: state_q <= ST_IDLE;
            endcase
        end
    end

`ifndef SYNTHESIS
    initial if (DIRECT_X && !(PARALLEL_H && DENSE_SUPPORT && PACK_RESULTS && VECTOR_READ_AHEAD==2))
        $fatal(1,"Direct X retirement requires parallel H and packed C3 reads");
    always @(posedge clk) if (rst_n && kg_x_stream && kg_stream_run && sponge_outstanding_q)
        assert (sp_done) else $fatal(1,"Direct X did not stop the continuous sponge");
    initial if (EARLY_R2_MUL && (!DIRECT_INDEX || R2_CAPTURE_WORDS!=38 || DEC_H_OVERLAP ||
                                !DENSE_SUPPORT || !PACK_RESULTS || VECTOR_READ_AHEAD!=2))
        $fatal(1,"Early R2 multiply needs complete direct-index capture");
`ifdef HQC51_PUBLIC_SUPPORT2
    initial if (EARLY_R2_MUL) $fatal(1,"Direct R1 retirement requires the sampler bitmap");
`endif
`ifndef HQC51_FO_RETIRE
    initial if (EARLY_R2_MUL) $fatal(1,"Early R2 multiply requires FO retirement");
`endif
    always @(posedge clk) if (rst_n && direct_r1 && !enc_mul_phase_q && mul_preview_valid)
        assert (fo_u_stream) else $fatal(1,"U retirement preceded R1 bitmap readiness");
`ifdef HQC51_PARALLEL_H
    initial if (!HQC51_BASELINE || !DIRECT_INDEX)
        $fatal(1,"Parallel H needs the v5.1 direct-index flow");
    always @(posedge clk) if (rst_n && kg_h_sq_valid) begin
        assert (state_q==ST_Y_SAMPLE || state_q==ST_Y_COPY)
            else $fatal(1,"Parallel H outlived its vector port reservation");
        if (hash_lane_q[0] || kg_h_sq_two || hash_lane_q==9'd276)
            assert (mem_seq_we && mem_seq_slot==SLOT0)
                else $fatal(1,"Parallel H dropped a vector write");
    end
`endif
`ifdef HQC51_ENCAPS_DEADLINE
    always @(negedge clk) if (rst_n && release_active_q && release_due && state_q != ST_IDLE)
        assert (done) else case (op_mode_q)
            KEYGEN: $fatal(1,"KeyGen missed the fixed release edge");
            DECAPS: $fatal(1,"Decaps missed the fixed release edge");
            default: $fatal(1,"Encaps missed the fixed release edge");
        endcase
`endif
`ifdef HQC51_KEM_RELEASE
    // Calendar from the accepted multiplier start, independent of index data:
    // request/wait, 153 clocks per early group, then the final window and drain.
    int mul_age_q, mul_groups_q, mul_first_q, mul_finish_q;
    logic mul_calendar_active_q, mul_prior_idx_req_q;
    always @(posedge clk) begin
        if (!rst_n) begin
            mul_calendar_active_q <= 1'b0;
            mul_prior_idx_req_q <= 1'b0;
        end else begin
            int final_group_edge, request_group;
            bit expected_preview;
            assert (y_idx_rvalid === {8{mul_prior_idx_req_q}})
                else $fatal(1,"L8 index response is not exactly one clock after request");
            mul_prior_idx_req_q <= mul_idx_re;
            if (mul_start_q) begin
                assert (!mul_calendar_active_q && !mul_busy && sampler_weight inside {7'd67,7'd76})
                    else $fatal(1,"Unexpected L8 launch for deadline preset");
                mul_age_q <= 1;
                mul_groups_q <= (int'(sampler_weight)+7)/8;
                final_group_edge = 3 + 153*((int'(sampler_weight)+7)/8-1);
                mul_first_q <= final_group_edge + (18-3);
                mul_finish_q <= final_group_edge + (139+18+2+2);
                mul_calendar_active_q <= 1'b1;
            end else if (mul_calendar_active_q) begin
                request_group=-1;
                if (mul_age_q==1) request_group=0;
                else if (mul_age_q>=3 && (mul_age_q-3)%153==0 && (mul_age_q-3)/153+1<mul_groups_q)
                    request_group=(mul_age_q-3)/153+1;
                assert ((mul_idx_re === (request_group>=0)) &&
                        (request_group<0 || mul_idx_group === 4'(request_group)))
                    else $fatal(1,"L8 index request off deadline calendar at age %0d",mul_age_q);
                expected_preview=mul_age_q>=mul_first_q && mul_age_q<mul_first_q+139;
                assert (mul_preview_valid === expected_preview &&
                        (!expected_preview || mul_preview_addr === 8'(mul_age_q-mul_first_q)))
                    else $fatal(1,"L8 preview off deadline calendar at age %0d",mul_age_q);
                assert (mul_done === (mul_age_q==mul_finish_q))
                    else $fatal(1,"L8 done off deadline calendar at age %0d",mul_age_q);
                mul_age_q <= mul_age_q+1;
                if (mul_done) begin
                    mul_calendar_active_q <= 1'b0;
                    if ($test$plusargs("profile"))
                        $display("HQC51 L8 CALENDAR groups=%0d first=%0d done=%0d",mul_groups_q,mul_first_q,mul_finish_q);
                end
            end
        end
    end
`endif
    always_ff @(posedge clk) begin
        if (rst_n) begin
            if (COPY_MUL_OVERLAP && rebuild_read && rebuild_req_q == 0)
                assert (mem_mul_ready && !mul_busy && !mul_outstanding_q)
                    else $fatal(1,"U source not ready at the start of the S copy overlap");
            if (COPY_MUL_OVERLAP && rebuild_valid)
                assert (mem_seq_we && mem_seq_slot == SLOT4 && !mem_seq_re)
                    else $fatal(1,"Rebuilt S response lost its scalar write port");
            if (HQC51_BASELINE && rng_use_replay && (state_q == EC_E_SCAT_REQ || state_q == EC_E_SCAT_MEM))
                assert (DENSE_SUPPORT && FOLD_DENSE_ERROR)
                    else $fatal(1,"Error vector would overwrite unread r1 entropy in SLOT5");
            if (rng_capture_done)
                assert (sp_sq_stop && state_q == EC_RNG_PREFILL && !sp_sq_valid)
                    else $fatal(1,"Entropy prefill did not stop the continuous squeeze");
`ifdef HQC51_R2_CAPTURE_TAP
            if (tap_prefill && rng_capture_done)
                assert (tap_words_q == 7'(R2_CAPTURE_WORDS))
                    else $fatal(1,"R2 capture tap missed its word boundary");
`endif
            if (rng_mem_re)
                assert (mem_seq_re && !mem_seq_we && mem_seq_slot == SLOT5)
                    else $fatal(1,"Replay scalar port conflict");
            if (rng_use_replay && state_q == EC_R1_STOP)
                assert (!u_rng_replay.captured_q && !sp_busy)
                    else $fatal(1,"Entropy replay left raw words unconsumed");
            if (fold_error && dense_support_valid)
                assert (fold_encoded_valid && !host_read_idle && dense_addr_q < 138)
                    else $fatal(1, "encoded V and dense error response mismatch");
            if (dc_hj_codec_q) begin
                assert ((!mul_busy || (EARLY_REJECT_HASH && state_q == DC_MUL_RUN)) && !mul_start_q &&
                        (!mem_seq_we || (dec_h_run_q && mem_seq_slot == SLOT0)))
                    else $error("HJ/codec overlap used an occupied or writing memory port");
                if (mem_seq_re)
                    assert (mem_seq_slot == SLOT2 || mem_seq_slot == SLOT3)
                        else $error("HJ A port read outside immutable ciphertext");
                if (mem_compare_re)
                    assert (mem_compare_slot == (DIRECT_RESIDUAL ? SLOT3 : SLOT6) &&
                            state_q == DC_CODEC_FEED)
                        else $error("Codec B port read outside decoded input");
                if (state_q == DC_G_START)
                    assert (dc_hj_done_q && !codec_busy && !sp_busy &&
                            !dec_codec_read_pending_q)
                        else $error("HJ/codec join advanced before both consumers completed");
            end
            if (DIRECT_RESIDUAL && state_q == DC_CODEC_FEED) begin
                assert (codec_mem_rvalid == result_ram_rvalid)
                    else $fatal(1, "direct residual product/V response mismatch");
                assert ((!mem_seq_we || (dec_h_run_q && mem_seq_slot == SLOT0)) && product_valid_q)
                    else $fatal(1, "direct residual lost immutable operands");
            end
            assert (!mem_owner_conflict) else $error("Fast KEM memory owner collision");
            if (mem_owner == OWN_HASH_MUL)
                assert (!mem_seq_we && !mem_compare_re && !mem_result_re && !mem_mul_prepare)
                    else $error("Hash/multiply overlap issued a non-read-only command");
            if (HASH_MUL_OVERLAP && state_q == DC_G_START)
                assert (hj_early_done_q && !mul_busy && !sp_busy)
                    else $error("Decaps passed the early hash/multiply join before completion");
            if (vector_aux_pass) begin
                assert (mem_compare_rvalid == result_ram_rvalid)
                    else $error("Vector XOR read responses lost alignment");
                assert (!(mem_compare_re && mem_seq_we &&
                          mem_compare_slot == mem_seq_slot &&
                          mem_compare_addr == mem_seq_addr))
                    else $error("Vector XOR in-place read/write collision");
            end
            assert (!(sp_launch && sponge_outstanding_q && !sp_done))
                else $error("Fast KEM sponge double issue");
            assert (!(samp_start_q && sampler_outstanding_q && !samp_done))
                else $error("Fast KEM sampler double issue");
            assert (!(mul_start_q && mul_outstanding_q && !mul_done))
                else $error("Fast KEM multiplier double issue");
            if (sp_done) assert (sponge_outstanding_q)
                else $error("Sponge completion without an outstanding command");
            if (samp_done) assert (sampler_outstanding_q)
                else $error("Sampler completion without an outstanding command");
            if (mul_done) assert (mul_outstanding_q)
                else $error("Multiplier completion without an outstanding command");

            if (state_q == ST_MUL_ISSUE && !mul_issue_ready)
                assert (!mul_start_q) else $error("Keygen multiplier bypassed issue predicate");
            if (state_q == ST_XOR_ISSUE && !xor_issue_ready)
                assert (!xor_result_re && !mem_seq_re)
                    else $error("Keygen XOR bypassed issue predicate");
            if (state_q == EC_MUL_ISSUE && !enc_mul_issue_ready)
                assert (!mul_start_q) else $error("Encaps multiplier bypassed issue predicate");
            if (pk_stream_run && u_stream_seen_q) begin
                assert (result_ram_rvalid == pk_operand_valid)
                    else $fatal(1, "Encaps U stream response out of phase: product=%0b scalar=%0b",
                                result_ram_rvalid, pk_operand_valid);
                if (pk_stream_write)
                    assert (u_mul.window_output_addr == xor_addr_q)
                        else $fatal(1, "Encaps U stream address %0d expected %0d",
                                    u_mul.window_output_addr, xor_addr_q);
                if (fo_u_stream)
                    assert (fo_host_valid == pk_stream_write)
                        else $fatal(1, "FO U r1 stream out of phase: r1=%0b pkt=%0b word=%0d",
                                    fo_host_valid, pk_stream_write, xor_addr_q);
                if (mul_done)
                    assert (xor_addr_q == WORDS)
                        else $fatal(1, "Encaps U stream incomplete: wrote %0d words", xor_addr_q);
            end
            if (fo_v_retire) begin
                assert (fo_host_valid == mem_seq_rvalid &&
                        (!fo_host_valid || (fo_v_fire && u_mul.window_output_addr == xor_addr_q)))
                    else $fatal(1, "FO V stream response out of phase");
                if (mul_done)
                    assert (xor_addr_q == 8'd138)
                        else $fatal(1, "FO V stream incomplete: compared %0d words", xor_addr_q);
            end
            if (state_q == EC_U_XOR_ISSUE && !enc_u_issue_ready)
                assert (!xor_result_re && !mem_seq_re)
                    else $error("Encaps u XOR bypassed issue predicate");
            if (state_q == EC_PE_XOR_ISSUE && !enc_pe_issue_ready)
                assert (!xor_result_re && !mem_seq_re)
                    else $error("Encaps product/e XOR bypassed issue predicate");
            if (state_q == EC_V_XOR_ISSUE && !enc_v_issue_ready)
                assert (!xor_result_re && !mem_seq_re)
                    else $error("Encaps v XOR bypassed issue predicate");
            if (state_q == DC_MUL_ISSUE && !dc_mul_issue_ready)
                assert (!mul_start_q) else $error("Decaps decrypt multiplier bypassed issue predicate");
            if (state_q == DC_EM_ISSUE && !dc_em_issue_ready)
                assert (!xor_result_re && !mem_seq_re)
                    else $error("Decaps em XOR bypassed issue predicate");

            if (sampler_type == S_SUPPORT2 && samp_done)
                assert (samp_rand_bytes_used == 16'(4*sampler_weight))
                    else $error("SUPPORT2 byte consumption differs from weight");
            if ((state_q == EC_R1_CLEAR || state_q == EC_R1_SAMPLE) &&
                support_replay_word_q &&
                samp_rand_valid && samp_rand_ready)
                assert (!sp_sq_ready &&
                        samp_rand_data == {support_raw_hi_q, support_aligned_hi_q})
                    else $error("r1 replay consumed a new raw word or lost a carry half");
            if ((state_q == EC_HH_RUN || state_q == DC_HH_RUN) &&
                msg_valid && msg_ready && enc_pipe_beat_q == 280)
                assert (msg_keep == 8'h03 && msg_last &&
                        msg_data[15:0] == {8'h01, key_tail_byte_q})
                    else $error("hash_h final s/domain packing is not contiguous");
            if ((hash_state == EC_HH_RUN || hash_state == DC_HH_RUN ||
                 hash_state == DC_HJ_RUN) && mem_seq_rvalid && VECTOR_READ_AHEAD == 0)
                assert (!(hh_buf_valid_q && hh_next_valid_q && !hh_word_pop))
                    else $error("Hash prefetch FIFO overflowed on a memory response");
            if (codec_out_valid && codec_out_ready && codec_out_keep == 16'hffff &&
                !(op_mode_q == DECAPS && !dec_reenc_q))
                assert (codec_addr_q < 138)
                    else $error("Codec full-word output crossed the 2208-byte v boundary");
            if (enc_mul_phase_q && state_q == EC_MUL_ISSUE)
                assert (r2_valid_q) else $error("r2 was not retained for r2*s");
            if (hash_state == DC_HJ_RUN && msg_valid && msg_ready) begin
                if (enc_pipe_beat_q == 282)
                    assert (msg_data == ct_uv_boundary_q && msg_keep == 8'hff && !msg_last)
                        else $error("H_J u/v boundary packing mismatch");
                if (enc_pipe_beat_q == 558)
                    assert (msg_data == ct_vs_boundary_q && msg_keep == 8'hff && !msg_last)
                        else $error("H_J v/salt boundary packing mismatch");
                if (enc_pipe_beat_q == 559)
                    assert (msg_data == ct_salt_mid_q && msg_keep == 8'hff && !msg_last)
                        else $error("H_J salt middle beat mismatch");
                if (enc_pipe_beat_q == 560)
                    assert (msg_data[15:0] == {8'h03, ct_salt_q[127:120]} &&
                            msg_keep == 8'h03 && msg_last)
                        else $error("H_J final salt/domain packing mismatch");
            end
            if (busy)
                assert (!(mem_seq_we &&
                         (mem_seq_slot == SLOT2 || mem_seq_slot == SLOT3)))
                    else $error("Immutable received ciphertext bank was modified");
            if (op_mode_q == DECAPS && dec_reenc_q &&
                ((state_q == EC_U_XOR_WRITE) || (state_q == EC_V_XOR_WRITE)) &&
                mem_seq_rvalid && result_ram_rvalid)
                assert (mem_compare_rvalid)
                    else $error("FO compare response was not aligned with regenerated word");
            if (state_q == ST_IDLE && ct_valid)
                assert (!key_ready) else $error("Ciphertext did not receive idle priority");
        end
    end
`endif
endmodule
