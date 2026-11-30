(* use_dsp = "no" *)
module hqc_sparse_mul_b128_l8 #(
    parameter int N = 17669,
    parameter int B = 128,
    parameter int WORDS = 139,
    parameter int LOGN = 15,
    parameter int MAX_W = 75,
    parameter int BANKS = 8,
    parameter bit WINDOW_MODE = 0,
    parameter int READ_AHEAD = 0,
    parameter bit RESIDENT_PRODUCT = 0,
    parameter bit STREAM_RESULT_PORT = 0,
`ifdef HQC_BRAM_ACCUM
    parameter bit BRAM_ACCUM = 1,
`else
    parameter bit BRAM_ACCUM = 0,
`endif
`ifdef HQC_SHARED_FUNNEL
    parameter bit SHARED_FUNNEL = 1
`else
    parameter bit SHARED_FUNNEL = 0
`endif
) (
    input  logic clk,
    input  logic rst_n,
`ifdef HQC_FOLD4_FUNNEL
    input  logic clk_fast, rst_fast,
`endif
    input  logic start,
    input  logic [6:0] weight,
    output logic idx_re,
    output logic [3:0] idx_group,
    input  wire [LOGN-1:0] idx_rdata [0:BANKS-1],
    input  logic [BANKS-1:0] idx_rvalid,
    output logic [BANKS-1:0] src_re,
    output wire [5:0] src_row [0:BANKS-1],
    input  wire [B-1:0] src_rdata [0:BANKS-1],
    input  logic [BANKS-1:0] src_rvalid,
    output logic result_we,
    output logic [7:0] result_waddr,
    output logic [B-1:0] result_wdata,
    output wire result_preview_valid,
    output wire [7:0] result_preview_addr,
    input  wire stream_result,
    input  logic product_re, product_we,
    input  logic [7:0] product_raddr, product_waddr,
    input  logic [B-1:0] product_wdata,
    output wire product_rvalid,
    output wire [B-1:0] product_rdata,
    output logic busy,
    output logic done
);
    localparam logic [B-1:0] LAST_MASK = {{(B-5){1'b0}}, 5'b11111};
    localparam bit RETIRE_WINDOW = WINDOW_MODE && !BRAM_ACCUM;
`ifdef HQC_MUL_RETIRE_MASK
    localparam bit RETIRE_MASK = RETIRE_WINDOW && SHARED_FUNNEL;
`else
    localparam bit RETIRE_MASK = 0;
`endif

    typedef enum logic [3:0] {
        ST_IDLE,
        ST_IDX_REQ,
        ST_IDX_WAIT,
        ST_RUN,
        ST_MERGE,
        ST_MERGE_DRAIN,
        ST_DONE
    } state_e;

    state_e state;
    logic [6:0] weight_q;
    logic [3:0] group_q;
    logic [3:0] group_count_q;
    logic [7:0] age_q;

    logic lane_active_q [0:BANKS-1];
    logic lane_injected_q [0:BANKS-1];
    logic [8:0] lane_base_q [0:BANKS-1];
    logic [6:0] lane_fine_q [0:BANKS-1];
    logic [2:0] lane_delay_q [0:BANKS-1];
    logic inject_fire [0:BANKS-1];

    logic prefetch_requested_q;
    logic prefetch_valid_q;
    logic [LOGN-1:0] prefetch_idx_q [0:BANKS-1];

    typedef struct packed {
        logic read;
        logic tail_read;
        logic synth;
        logic [2:0] hops;
        logic [7:0] source_word;
        logic [8:0] logical_word;
        logic [7:0] stream_count;
        logic [6:0] fine;
        logic [B-1:0] low_logical;
        logic [4:0] tail5;
        logic [4:0] previous_top5;
    } token_payload_t;

    logic payload_valid_q [0:BANKS-1];
    token_payload_t payload_q [0:BANKS-1];
    token_payload_t response_token [0:BANKS-1];
    logic response_valid [0:BANKS-1];

    logic selected_valid [0:BANKS-1];
    logic selected_read [0:BANKS-1];
    logic selected_synth [0:BANKS-1];
    logic selected_tail_read [0:BANKS-1];
    logic [2:0] selected_hops [0:BANKS-1];
    logic [7:0] selected_source_word [0:BANKS-1];
    logic [8:0] selected_logical_word [0:BANKS-1];
    logic [7:0] selected_stream_count [0:BANKS-1];
    logic [6:0] selected_fine [0:BANKS-1];
    logic [B-1:0] selected_low_logical [0:BANKS-1];
    logic [4:0] selected_tail5 [0:BANKS-1];
    logic [4:0] selected_previous_top5 [0:BANKS-1];
    logic request_collision;

    logic response_logical_valid [0:BANKS-1];
    logic [B-1:0] response_logical_data [0:BANKS-1];
    logic contribution_valid [0:BANKS-1];
    logic [7:0] contribution_addr [0:BANKS-1];
    logic [B-1:0] contribution_data [0:BANKS-1];
    logic [BANKS-1:0] contribution_valid_vec;
    logic [BANKS-1:0] partial_write_event;
    logic [10:0] contribution_count_q;
    logic [10:0] partial_write_count_q;
    logic [10:0] expected_contributions_q;
    logic [3:0] contribution_increment;
    logic [3:0] partial_write_increment;

    logic merge_re;
    logic [7:0] merge_issue_addr_q;
    logic [7:0] merge_response_addr_q;
    logic merge_response_valid;
    wire [B-1:0] merge_rdata [0:BANKS-1];
    logic [BANKS-1:0] merge_rvalid;
    logic [B-1:0] merged_data;
    localparam int RETIRE_DELAY = 16 + int'(READ_AHEAD);
    localparam int WINDOW_SLOTS = 16;
    localparam int WINDOW_ADDR_W = $clog2(WINDOW_SLOTS);
`ifdef HQC_L8_EARLY_GROUP
    localparam bit EARLY_GROUP = 1;
`else
    localparam bit EARLY_GROUP = 0;
`endif
`ifdef HQC_MUL_FIXED_HANDOFF
    localparam bit FIXED_HANDOFF = EARLY_GROUP && RETIRE_WINDOW;
`else
    localparam bit FIXED_HANDOFF = 0;
`endif
    localparam int GROUP_STRIDE = 153;
    localparam int OLD_TAIL = WORDS + RETIRE_DELAY - GROUP_STRIDE;
    logic [7:0] window_cycle_q;
    logic early_started_q;
    wire early_tail = EARLY_GROUP && early_started_q &&
                      window_cycle_q < OLD_TAIL;
    wire early_issue = EARLY_GROUP && state == ST_RUN &&
                       window_cycle_q == GROUP_STRIDE-1 &&
                       group_q + 1'b1 < group_count_q && prefetch_valid_q;
    wire window_retire = RETIRE_WINDOW && state == ST_RUN &&
                         (early_tail || (window_cycle_q >= RETIRE_DELAY &&
                         window_cycle_q < WORDS + RETIRE_DELAY));
    wire [7:0] window_retire_addr = early_tail ?
        8'(GROUP_STRIDE - RETIRE_DELAY) + {6'd0, window_cycle_q[1:0]} :
        window_cycle_q - RETIRE_DELAY;
    wire window_group_done = window_cycle_q >= WORDS + RETIRE_DELAY + 2;
    wire counted_group_done = expected_contributions_q != 0 &&
                              (!RETIRE_WINDOW || window_group_done) &&
                              partial_write_count_q + partial_write_increment ==
                              expected_contributions_q;
    // Early windows overlap the old tail. The final window drains at a
    // known phase; no same-edge write popcount feeds the lane enables.
    wire group_handoff = early_issue || (FIXED_HANDOFF ? window_group_done : counted_group_done);
    // Align a C3 scalar read with the resident result stage, before
    // the optional registered result_we/wdata observer.
    localparam int PREVIEW_START = RETIRE_DELAY - 3;
    assign result_preview_valid = STREAM_RESULT_PORT && RETIRE_WINDOW && state == ST_RUN &&
        group_q + 1'b1 == group_count_q &&
        window_cycle_q >= PREVIEW_START && window_cycle_q < WORDS + PREVIEW_START;
    assign result_preview_addr = window_cycle_q - 8'(PREVIEW_START);
    wire window_output_valid;
    wire [7:0] window_output_addr;
    wire [B-1:0] window_output_data;

`ifdef HQC_MUL_WRAP_DECODE
    function automatic logic [4:0] wrap_class(input logic [8:0] word);
        return {word < 138, word >= 138, word >= 138 && word < 276,
                word == 138, word > 138};
    endfunction
    wire [4:0] response_wrap [0:BANKS-1];
`endif
`ifdef HQC_MUL_PHYSICAL_REPHASE
    wire [6:0] response_phase [0:BANKS-1];
`endif

    for (genvar b = 0; b < BANKS; b++) begin : g_response
        if (READ_AHEAD) begin : g_ahead
            // Issue metadata is ahead by the operand bridge delay. Response data
            // and the circular carry follow the delayed token.
            localparam int PREV = (b + BANKS - 1) % BANKS;
            token_payload_t meta_q [0:READ_AHEAD-1];
            logic [READ_AHEAD-1:0] valid_q;
            logic [B-1:0] low_q;
            logic [4:0] tail_q, top_q;
`ifdef HQC_MUL_PHYSICAL_REPHASE
            logic [6:0] phase_q [0:READ_AHEAD-1];
            always_ff @(posedge clk) begin
                if (payload_valid_q[b])
                    phase_q[0] <= payload_q[b].fine -
                        (payload_q[b].logical_word >= 138 && !payload_q[b].tail_read ? 7'd5 : 7'd0);
                for (int d = 1; d < READ_AHEAD; d++)
                    if (valid_q[d-1]) phase_q[d] <= phase_q[d-1];
            end
            assign response_phase[b] = phase_q[READ_AHEAD-1];
`endif
`ifdef HQC_MUL_WRAP_DECODE
            logic [4:0] wrap_q [0:READ_AHEAD-1];
            always_ff @(posedge clk) begin
                if (payload_valid_q[b]) wrap_q[0] <= wrap_class(payload_q[b].logical_word);
                for (int d = 1; d < READ_AHEAD; d++)
                    if (valid_q[d-1]) wrap_q[d] <= wrap_q[d-1];
            end
            assign response_wrap[b] = wrap_q[READ_AHEAD-1];
`ifndef SYNTHESIS
            always @(posedge clk) if (rst_n && response_valid[b])
                assert (response_wrap[b] === wrap_class(response_token[b].logical_word))
                    else $fatal(1,"Wrap class lost token alignment, bank=%0d", b);
`endif
`endif
            always_ff @(posedge clk or negedge rst_n)
                if (!rst_n) valid_q <= '0;
                else begin
                    valid_q[0] <= payload_valid_q[b];
                    for (int d = 1; d < READ_AHEAD; d++)
                        valid_q[d] <= valid_q[d-1];
                end
            always_ff @(posedge clk) begin
                if (payload_valid_q[b]) meta_q[0] <= payload_q[b];
                for (int d = 1; d < READ_AHEAD; d++)
                    if (valid_q[d-1]) meta_q[d] <= meta_q[d-1];
                if (response_valid[PREV]) begin
                    if (response_token[PREV].tail_read && src_rvalid[PREV])
                        tail_q <= src_rdata[PREV][4:0];
                    else
                        tail_q <= response_token[PREV].tail5;
                    if (response_logical_valid[PREV]) begin
                        low_q <= response_logical_data[PREV];
                        top_q <= src_rdata[PREV][127:123];
                    end else begin
`ifdef HQC_MUL_REPHASE_TAIL_CARRY
                        if (response_token[PREV].tail_read && src_rvalid[PREV])
                            low_q <= {src_rdata[PREV][4:0],
                                      response_token[PREV].low_logical[B-1:5]};
                        else
`endif
                        low_q <= response_token[PREV].low_logical;
                        top_q <= response_token[PREV].previous_top5;
                    end
                end
            end
            always_comb begin
                response_token[b] = meta_q[READ_AHEAD-1];
                response_token[b].low_logical = low_q;
                response_token[b].tail5 = tail_q;
                response_token[b].previous_top5 = top_q;
            end
            assign response_valid[b] = valid_q[READ_AHEAD-1];
        end else begin : g_direct
`ifdef HQC_MUL_WRAP_DECODE
            assign response_wrap[b] = wrap_class(response_token[b].logical_word);
`endif
            assign response_token[b] = payload_q[b];
            assign response_valid[b] = payload_valid_q[b];
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            window_cycle_q <= '0;
        else if (state != ST_RUN || window_group_done || early_issue)
            window_cycle_q <= '0;
        else
            window_cycle_q <= window_cycle_q + 1'b1;
    end

    function automatic logic [LOGN-1:0] circular_start(
        input logic [LOGN-1:0] index
    );
        if (index == 0)
            circular_start = '0;
        else
            circular_start = LOGN'(N) - index;
    endfunction

    function automatic logic [8:0] base_word(
        input logic [LOGN-1:0] index
    );
        logic [LOGN-1:0] start_bit;
        begin
            start_bit = circular_start(index);
            base_word = start_bit[LOGN-1:7];
        end
    endfunction

    function automatic logic [6:0] fine_shift(
        input logic [LOGN-1:0] index
    );
        logic [LOGN-1:0] start_bit;
        begin
            start_bit = circular_start(index);
            fine_shift = start_bit[6:0];
        end
    endfunction

    function automatic logic [2:0] injection_delay(
        input logic [LOGN-1:0] index,
        input integer lane
    );
        logic [8:0] base;
        begin
            base = base_word(index);
            injection_delay = (base[2:0] - lane[2:0]) & 3'b111;
        end
    endfunction

    function automatic logic [3:0] active_lanes(
        input logic [6:0] total_weight,
        input logic [3:0] group_number
    );
        integer remaining;
        begin
            remaining = total_weight - group_number*BANKS;
            if (remaining >= BANKS)
                active_lanes = BANKS;
            else if (remaining > 0)
                active_lanes = remaining[3:0];
            else
                active_lanes = '0;
        end
    endfunction

    function automatic logic [10:0] contribution_total(
        input logic [3:0] lanes
    );
        contribution_total = (lanes << 7) + (lanes << 3) +
                             (lanes << 1) + lanes;
    endfunction

    function automatic logic [3:0] popcount8(input logic [7:0] value);
        logic [3:0] count;
        begin
            count = '0;
            for (int bit_idx = 0; bit_idx < 8; bit_idx++)
                count = count + value[bit_idx];
            popcount8 = count;
        end
    endfunction

    function automatic logic [B-1:0] funnel_shift(
        input logic [B-1:0] low_word,
        input logic [B-1:0] high_word,
        input logic [6:0] shift
    );
        logic [2*B-1:0] joined_words;
`ifdef HQC_BINARY_FUNNEL
        logic [B+62:0] step_64;
        logic [B+30:0] step_32;
        logic [B+14:0] step_16;
        logic [B+6:0] step_8;
        logic [B+2:0] step_4;
        logic [B+0:0] step_2;
        logic [B-1:0] step_1;
`elsif HQC_NARROW_FUNNEL
        logic [B+31:0] coarse;
        logic [B+7:0] middle;
        logic [B+1:0] fine;
`endif
        begin
            joined_words = {high_word, low_word};
`ifdef HQC_BINARY_FUNNEL
            // After each coarse shift, retain only the bits reachable by finer shifts.
            step_64 = shift[6] ? joined_words[64 +: B+63] : joined_words[0 +: B+63];
            step_32 = shift[5] ? step_64[32 +: B+31] : step_64[0 +: B+31];
            step_16 = shift[4] ? step_32[16 +: B+15] : step_32[0 +: B+15];
            step_8 = shift[3] ? step_16[8 +: B+7] : step_16[0 +: B+7];
            step_4 = shift[2] ? step_8[4 +: B+3] : step_8[0 +: B+3];
            step_2 = shift[1] ? step_4[2 +: B+1] : step_4[0 +: B+1];
            step_1 = shift[0] ? step_2[1 +: B] : step_2[0 +: B];
            funnel_shift = step_1;
`elsif HQC_NARROW_FUNNEL
            // Consume the largest offset first; only keep bits that a
            // remaining offset can still move into the B-bit result.
            case (shift[6:5])
                2'd0: coarse = joined_words[0 +: B+32];
                2'd1: coarse = joined_words[32 +: B+32];
                2'd2: coarse = joined_words[64 +: B+32];
                2'd3: coarse = joined_words[96 +: B+32];
                default: coarse = 'x;
            endcase
            case (shift[4:3])
                2'd0: middle = coarse[0 +: B+8];
                2'd1: middle = coarse[8 +: B+8];
                2'd2: middle = coarse[16 +: B+8];
                2'd3: middle = coarse[24 +: B+8];
                default: middle = 'x;
            endcase
            case (shift[2:1])
                2'd0: fine = middle[0 +: B+2];
                2'd1: fine = middle[2 +: B+2];
                2'd2: fine = middle[4 +: B+2];
                2'd3: fine = middle[6 +: B+2];
                default: fine = 'x;
            endcase
            funnel_shift = shift[0] ? fine[1 +: B] : fine[0 +: B];
`else
            funnel_shift = joined_words >> shift;
`endif
        end
    endfunction

`ifdef HQC_MUL_RADIX4_FUNNEL
    wire [B-1:0] radix4_funnel [0:BANKS-1];
    logic [2*B-1:0] radix4_input [0:BANKS-1];
    for (genvar bank = 0; bank < BANKS; bank++) begin : g_radix4_bank
        for (genvar stage = 0; stage < 3; stage++) begin : g_stage
            localparam int STRIDE = 32 >> (2*stage);
            localparam int WIDTH = B + STRIDE;
            wire [WIDTH-1:0] data;
            wire [WIDTH+3*STRIDE-1:0] src;
            wire [1:0] select = response_phase[bank][6-2*stage -: 2];
            if (stage == 0) assign src = radix4_input[bank];
            else assign src = g_stage[stage-1].data;
            for (genvar i = 0; i < WIDTH; i++) begin : g_mux
                // I5:I4 selects one of I3:I0 in one six-input LUT.
                LUT6 #(.INIT(64'hff00f0f0ccccaaaa)) u_mux (
                    .I0(src[i]), .I1(src[i+STRIDE]), .I2(src[i+2*STRIDE]),
                    .I3(src[i+3*STRIDE]), .I4(select[0]), .I5(select[1]),
                    .O(data[i])
                );
            end
        end
        wire [B+1:0] fine = g_stage[2].data;
        wire select = response_phase[bank][0];
        for (genvar i = 0; i < B; i += 2) begin : g_fine
            LUT6_2 #(.INIT(64'hffaa5500e4e4e4e4)) u_mux (
                .I0(select), .I1(fine[i]), .I2(fine[i+1]), .I3(fine[i+1]),
                .I4(fine[i+2]), .I5(1'b1),
                .O5(radix4_funnel[bank][i]), .O6(radix4_funnel[bank][i+1])
            );
        end
`ifndef SYNTHESIS
        always @(posedge clk)
            if (rst_n && contribution_valid[bank])
                assert (radix4_funnel[bank] === B'(radix4_input[bank] >> response_phase[bank]))
                    else $fatal(1, "Radix-4 funnel mismatch bank=%0d", bank);
`endif
    end
`endif

`ifdef HQC_FOLD4_FUNNEL
    wire [BANKS-1:0] folded_valid;
    wire [7:0] folded_addr [0:BANKS-1];
    wire [B-1:0] folded_data [0:BANKS-1];
    logic funnel_phase_q;
    always_ff @(posedge clk_fast)
        funnel_phase_q <= rst_fast ? 1'b0 : !funnel_phase_q;

    // At +2/+6 ns capture the two fixed banks. The shared coarse and
    // fine stages complete at +10/+14 ns, for writeback at +16 ns.
    for (genvar pair = 0; pair < BANKS/2; pair++) begin : g_fold4
        localparam int LO = 2*pair;
        localparam int HI = LO+1;
        logic [2*B-1:0] joined_q;
        logic [6:0] shift_q;
        logic [B+14:0] coarse_q;
        logic [3:0] fine_q;
        logic [1:0] valid_pipe_q, half_pipe_q;
        logic [7:0] addr0_q, addr1_q;
        logic [1:0] valid_q;
        logic [7:0] addr_q [0:1];
        logic [B-1:0] data_q [0:1];
        wire [B-1:0] fine = coarse_q >> fine_q;

        always_ff @(posedge clk_fast) begin
            if (rst_fast) begin
                valid_pipe_q <= '0;
                valid_q <= '0;
            end else begin
                valid_pipe_q <= {valid_pipe_q[0], funnel_phase_q ?
                    contribution_valid[HI] : contribution_valid[LO]};
                half_pipe_q <= {half_pipe_q[0], funnel_phase_q};
                valid_q[half_pipe_q[1]] <= valid_pipe_q[1];
            end
            joined_q <= funnel_phase_q ?
                {response_logical_data[HI], response_token[HI].low_logical} :
                {response_logical_data[LO], response_token[LO].low_logical};
            shift_q <= funnel_phase_q ? response_token[HI].fine : response_token[LO].fine;
            addr0_q <= funnel_phase_q ? contribution_addr[HI] : contribution_addr[LO];
            coarse_q <= joined_q >> {shift_q[6:4], 4'b0};
            fine_q <= shift_q[3:0];
            addr1_q <= addr0_q;
            if (valid_pipe_q[1]) begin
                addr_q[half_pipe_q[1]] <= addr1_q;
                data_q[half_pipe_q[1]] <= addr1_q == WORDS-1 ? fine & LAST_MASK : fine;
            end
        end
        assign {folded_valid[HI], folded_valid[LO]} = valid_q;
        assign folded_addr[LO] = addr_q[0];
        assign folded_addr[HI] = addr_q[1];
        assign folded_data[LO] = data_q[0];
        assign folded_data[HI] = data_q[1];
    end
`endif

`ifdef HQC_MUL_PAIR_FUNNEL
    wire [B-1:0] paired_funnel [0:BANKS-1];
    for (genvar b = 0; b < BANKS; b++) begin : g_pair_funnel
        wire [B+126:0] joined = {response_logical_data[b][B-2:0],
                                response_token[b].low_logical};
        for (genvar stage = 0; stage < 7; stage++) begin : g_stage
            localparam int DIST = 64 >> stage;
            localparam int WIDTH = B + DIST - 1;
            wire [WIDTH+DIST-1:0] source_word;
            wire [WIDTH-1:0] out;
            wire select_shift = response_token[b].fine[6-stage];
            if (stage == 0) assign source_word = joined;
            else assign source_word = g_stage[stage-1].out;
            for (genvar bit_id = 0; bit_id + 1 < WIDTH; bit_id += 2) begin : g_pair
                // Both muxes share I0. I5=1 selects O6's upper truth table.
                (* DONT_TOUCH = "yes" *) LUT6_2 #(.INIT(64'hffaa5500e4e4e4e4)) u_mux (
                    .I0(select_shift), .I1(source_word[bit_id]), .I2(source_word[bit_id+DIST]),
                    .I3(source_word[bit_id+1]), .I4(source_word[bit_id+1+DIST]), .I5(1'b1),
                    .O5(out[bit_id]), .O6(out[bit_id+1]));
            end
            if (WIDTH % 2) assign out[WIDTH-1] =
                select_shift ? source_word[WIDTH-1+DIST] : source_word[WIDTH-1];
        end
        assign paired_funnel[b] = g_stage[6].out;
`ifndef SYNTHESIS
        always @(posedge clk) if (rst_n && contribution_valid[b])
            assert (paired_funnel[b] === funnel_shift(response_token[b].low_logical,
                        response_logical_data[b], response_token[b].fine))
                else $fatal(1,"Paired funnel mismatch bank=%0d", b);
`endif
    end
`endif

    always_comb begin
        idx_re = 1'b0;
        idx_group = group_q;
        if (state == ST_IDX_REQ) begin
            idx_re = 1'b1;
        end else if (state == ST_RUN && !prefetch_requested_q &&
                     group_q + 1'b1 < group_count_q) begin
            idx_re = 1'b1;
            idx_group = group_q + 1'b1;
        end

        for (int bank = 0; bank < BANKS; bank++) begin
            selected_valid[bank] = 1'b0;
            selected_read[bank] = 1'b0;
            selected_synth[bank] = 1'b0;
            selected_tail_read[bank] = 1'b0;
            selected_hops[bank] = '0;
            selected_source_word[bank] = '0;
            selected_logical_word[bank] = '0;
            selected_stream_count[bank] = '0;
            selected_fine[bank] = '0;
            selected_low_logical[bank] = '0;
            selected_tail5[bank] = '0;
            selected_previous_top5[bank] = '0;
            response_logical_valid[bank] = 1'b0;
            response_logical_data[bank] = '0;
            src_re[bank] = 1'b0;
            contribution_valid[bank] = 1'b0;
            contribution_addr[bank] = '0;
            contribution_data[bank] = '0;
            contribution_valid_vec[bank] = 1'b0;
`ifdef HQC_MUL_RADIX4_FUNNEL
            radix4_input[bank] = '0;
`endif
        end
        for (int lane = 0; lane < BANKS; lane++)
            inject_fire[lane] = 1'b0;

        request_collision = 1'b0;
        if (state == ST_RUN) begin
            // Convert each original-word response into a transient logical
            // word. The doubled stream is never written to memory.
            for (int bank = 0; bank < BANKS; bank++) begin
`ifdef HQC_MUL_PHYSICAL_REPHASE
                logic early, tail, real_word, emit;
                logic [B-1:0] low_word, high_word;
                early = response_token[bank].fine < 5;
                tail = response_token[bank].tail_read;
                real_word = response_valid[bank] && response_token[bank].read && src_rvalid[bank];
                response_logical_valid[bank] = real_word && !tail;
                response_logical_data[bank] = src_rdata[bank];
                low_word = response_token[bank].low_logical;
`ifdef HQC_MUL_REPHASE_RAW_HIGH
                high_word = src_rdata[bank];
`else
                high_word = response_token[bank].read ? src_rdata[bank] : '0;
`endif
                emit = 1'b0;
                if (real_word && !tail && early && response_token[bank].logical_word >= 138) begin
                    emit = response_token[bank].stream_count < WORDS;
                    contribution_addr[bank] = response_token[bank].stream_count;
                end else begin
                    emit = response_token[bank].stream_count != 0 &&
`ifdef HQC_MUL_REPHASE_RAW_HIGH
                        real_word && (!tail || early);
`else
                        ((real_word && (!tail || early)) ||
                         (response_valid[bank] && response_token[bank].synth && !early));
`endif
                    contribution_addr[bank] = response_token[bank].stream_count - 1'b1;
                end
                // At the head response, add the cached five tail bits above
                // the previous body. For fine < 5 only these top bits are used.
`ifndef HQC_MUL_REPHASE_TAIL_CARRY
                if (response_token[bank].logical_word == 138 && !tail)
                    low_word = {response_token[bank].tail5, low_word[B-1:5]};
`endif
                contribution_valid[bank] = emit;
`ifdef HQC_MUL_RADIX4_FUNNEL
                radix4_input[bank] = {high_word, low_word};
                contribution_data[bank] = radix4_funnel[bank];
`else
                contribution_data[bank] = funnel_shift(low_word, high_word, response_phase[bank]);
`endif
`else
                logic direct_word, shifted_word, shifted_body, first_wrap, later_wrap;
                response_logical_valid[bank] = src_rvalid[bank] &&
                    response_valid[bank] && response_token[bank].read &&
                    !response_token[bank].tail_read;
                // Decode the wrap boundaries before the wide data paths.
`ifdef HQC_MUL_WRAP_DECODE
                {direct_word, shifted_word, shifted_body, first_wrap, later_wrap} =
                    response_wrap[bank] & {5{response_logical_valid[bank]}};
`else
                direct_word = response_logical_valid[bank] &&
                    response_token[bank].logical_word < 138;
                shifted_word = response_logical_valid[bank] &&
                    response_token[bank].logical_word >= 138;
                shifted_body = shifted_word && response_token[bank].logical_word < 276;
                first_wrap = shifted_word && response_token[bank].logical_word == 138;
                later_wrap = shifted_word && response_token[bank].logical_word > 138;
`endif
                response_logical_data[bank] = (src_rdata[bank] & {B{direct_word}}) |
                    {(src_rdata[bank][122:5] & {118{shifted_body}}),
                     (src_rdata[bank][4:0] & {5{shifted_word}}),
                     ((response_token[bank].tail5 & {5{first_wrap}}) |
                      (response_token[bank].previous_top5 & {5{later_wrap}}))};

                if (response_logical_valid[bank] &&
                    (response_token[bank].stream_count != 0)) begin
                    contribution_valid[bank] = 1'b1;
                    contribution_addr[bank] =
                        response_token[bank].stream_count - 1'b1;
                    if (!SHARED_FUNNEL) contribution_data[bank] = funnel_shift(
                        response_token[bank].low_logical,
                        response_logical_data[bank],
                        response_token[bank].fine
                    );
                end else if (response_valid[bank] &&
                             !response_token[bank].read &&
                             response_token[bank].synth) begin
                    contribution_valid[bank] =
                        response_token[bank].stream_count != 0;
                    contribution_addr[bank] =
                        response_token[bank].stream_count - 1'b1;
                    if (!SHARED_FUNNEL) contribution_data[bank] = funnel_shift(
                        response_token[bank].low_logical,
                        '0,
                        response_token[bank].fine
                    );
                end

                // Share the funnel across real and synthetic responses. Moving
                // the narrow branch decision before the shifter avoids two
                // independent seven-level 128-bit selection networks per bank.
                // The window write enable already guards invalid payloads.
                if (SHARED_FUNNEL && (RETIRE_MASK || contribution_valid[bank]))
`ifdef HQC_MUL_PAIR_FUNNEL
                    contribution_data[bank] = paired_funnel[bank];
`else
                    contribution_data[bank] = funnel_shift(
                        response_token[bank].low_logical,
                        response_logical_data[bank],
                        response_token[bank].fine);
`endif
`endif

                if (!RETIRE_MASK && contribution_addr[bank] == WORDS-1)
                    contribution_data[bank] =
                        contribution_data[bank] & LAST_MASK;
                contribution_valid_vec[bank] =
                    contribution_valid[bank];
            end

            if (WINDOW_MODE) begin
                // At age t, exactly lane (bank-t) mod 8 can inject here.
                // Wide payloads only come from the fixed predecessor; the
                // dynamic selector below carries index metadata, never data.
                for (int bank = 0; bank < BANKS; bank++) begin
                    int previous_bank;
                    int injecting_lane;
                    previous_bank = (bank + BANKS-1) & (BANKS-1);
                    injecting_lane = (bank - int'(age_q[2:0])) & (BANKS-1);
                    if (payload_valid_q[previous_bank] &&
                        ((payload_q[previous_bank].read &&
                          (READ_AHEAD || src_rvalid[previous_bank])) ||
                         (!payload_q[previous_bank].read && !payload_q[previous_bank].synth))) begin
                        if (!payload_q[previous_bank].read ||
                            payload_q[previous_bank].tail_read ||
                            payload_q[previous_bank].stream_count < WORDS) begin
                            selected_valid[bank] = 1'b1;
                            selected_source_word[bank] = payload_q[previous_bank].source_word;
                            selected_logical_word[bank] = payload_q[previous_bank].logical_word;
                            selected_stream_count[bank] = payload_q[previous_bank].stream_count;
                            selected_fine[bank] = payload_q[previous_bank].fine;
                            selected_low_logical[bank] = payload_q[previous_bank].low_logical;
                            selected_tail5[bank] = payload_q[previous_bank].tail5;
                            selected_previous_top5[bank] = payload_q[previous_bank].previous_top5;
                            if (!payload_q[previous_bank].read) begin
                                selected_read[bank] = payload_q[previous_bank].hops <= 1;
                                selected_hops[bank] = payload_q[previous_bank].hops > 1 ?
                                    payload_q[previous_bank].hops - 1'b1 : '0;
                            end else if (payload_q[previous_bank].tail_read) begin
                                selected_hops[bank] = 3'd5;
                                selected_source_word[bank] = '0;
                                selected_tail5[bank] = src_rdata[previous_bank][4:0];
                            end else begin
                                selected_stream_count[bank] = payload_q[previous_bank].stream_count + 1'b1;
                                selected_low_logical[bank] = response_logical_data[previous_bank];
                                selected_previous_top5[bank] = src_rdata[previous_bank][127:123];
                                selected_logical_word[bank] = payload_q[previous_bank].logical_word + 1'b1;
                                if (payload_q[previous_bank].logical_word == 137) begin
                                    selected_read[bank] = 1'b1;
                                    selected_tail_read[bank] = 1'b1;
                                    selected_source_word[bank] = 8'd138;
                                end else if (payload_q[previous_bank].logical_word < 276) begin
                                    selected_read[bank] = 1'b1;
                                    selected_source_word[bank] = payload_q[previous_bank].source_word + 1'b1;
                                end else begin
                                    selected_synth[bank] = 1'b1;
                                end
                            end
                        end
                    end
                    if (lane_active_q[injecting_lane] &&
                        !lane_injected_q[injecting_lane] &&
                        lane_delay_q[injecting_lane] == age_q[2:0] &&
                        lane_base_q[injecting_lane][2:0] == bank[2:0]) begin
                        if (selected_valid[bank]) begin
                            request_collision = 1'b1;
                        end else begin
                            selected_valid[bank] = 1'b1;
                            selected_read[bank] = 1'b1;
                            selected_tail_read[bank] = lane_base_q[injecting_lane] == 138;
                            selected_source_word[bank] = lane_base_q[injecting_lane][7:0];
                            selected_logical_word[bank] = lane_base_q[injecting_lane];
                            selected_stream_count[bank] = '0;
                            selected_fine[bank] = lane_fine_q[injecting_lane];
                            inject_fire[injecting_lane] = 1'b1;
                        end
                    end
                end
            end else begin
            // A memory response advances only to the fixed neighboring bank.
            for (int bank = 0; bank < BANKS; bank++) begin
                int target_bank;
                target_bank = (bank + 1) & (BANKS-1);
                if (src_rvalid[bank] && payload_valid_q[bank] &&
                    payload_q[bank].read) begin
                    if (payload_q[bank].tail_read) begin
                        if (selected_valid[target_bank])
                            request_collision = 1'b1;
                        else begin
                            selected_valid[target_bank] = 1'b1;
                            selected_read[target_bank] = 1'b0;
                            selected_hops[target_bank] = 3'd5;
                            selected_source_word[target_bank] = '0;
                            selected_logical_word[target_bank] =
                                payload_q[bank].logical_word;
                            selected_stream_count[target_bank] =
                                payload_q[bank].stream_count;
                            selected_fine[target_bank] =
                                payload_q[bank].fine;
                            selected_low_logical[target_bank] =
                                payload_q[bank].low_logical;
                            selected_tail5[target_bank] =
                                src_rdata[bank][4:0];
                            selected_previous_top5[target_bank] =
                                payload_q[bank].previous_top5;
                        end
                    end else if (payload_q[bank].stream_count < WORDS) begin
                        if (selected_valid[target_bank])
                            request_collision = 1'b1;
                        else begin
                            selected_valid[target_bank] = 1'b1;
                            selected_stream_count[target_bank] =
                                payload_q[bank].stream_count + 1'b1;
                            selected_fine[target_bank] =
                                payload_q[bank].fine;
                            selected_low_logical[target_bank] =
                                response_logical_data[bank];
                            selected_tail5[target_bank] =
                                payload_q[bank].tail5;
                            selected_previous_top5[target_bank] =
                                src_rdata[bank][127:123];

                            if (payload_q[bank].logical_word < 137) begin
                                selected_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] =
                                    payload_q[bank].source_word + 1'b1;
                                selected_logical_word[target_bank] =
                                    payload_q[bank].logical_word + 1'b1;
                            end else if
                                (payload_q[bank].logical_word == 137) begin
                                selected_read[target_bank] = 1'b1;
                                selected_tail_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] = 8'd138;
                                selected_logical_word[target_bank] = 9'd138;
                            end else if
                                (payload_q[bank].logical_word < 276) begin
                                selected_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] =
                                    payload_q[bank].source_word + 1'b1;
                                selected_logical_word[target_bank] =
                                    payload_q[bank].logical_word + 1'b1;
                            end else begin
                                selected_read[target_bank] = 1'b0;
                                selected_synth[target_bank] = 1'b1;
                                selected_logical_word[target_bank] = 9'd277;
                            end
                        end
                    end
                end
            end

            // The 138-to-0 wrap crosses banks 3 through 7 as no-read hops.
            for (int bank = 0; bank < BANKS; bank++) begin
                int target_bank;
                target_bank = (bank + 1) & (BANKS-1);
                if (payload_valid_q[bank] && !payload_q[bank].read &&
                    !payload_q[bank].synth) begin
                    if (selected_valid[target_bank]) begin
                        request_collision = 1'b1;
                    end else begin
                        selected_valid[target_bank] = 1'b1;
                        selected_synth[target_bank] = 1'b0;
                        selected_source_word[target_bank] =
                            payload_q[bank].source_word;
                        selected_logical_word[target_bank] =
                            payload_q[bank].logical_word;
                        selected_stream_count[target_bank] =
                            payload_q[bank].stream_count;
                        selected_fine[target_bank] =
                            payload_q[bank].fine;
                        selected_low_logical[target_bank] =
                            payload_q[bank].low_logical;
                        selected_tail5[target_bank] =
                            payload_q[bank].tail5;
                        selected_previous_top5[target_bank] =
                            payload_q[bank].previous_top5;
                        if (payload_q[bank].hops > 1) begin
                            selected_read[target_bank] = 1'b0;
                            selected_hops[target_bank] =
                                payload_q[bank].hops - 1'b1;
                        end else begin
                            selected_read[target_bank] = 1'b1;
                            selected_hops[target_bank] = '0;
                        end
                    end
                end
            end

            // Injection selects only metadata; the bank data ports remain
            // fixed and never feed an arbitrary lane selector.
            for (int lane = 0; lane < BANKS; lane++) begin
                int target_bank;
                target_bank = lane_base_q[lane][2:0];
                if (lane_active_q[lane] && !lane_injected_q[lane] &&
                    lane_delay_q[lane] == age_q[2:0]) begin
                    if (selected_valid[target_bank]) begin
                        request_collision = 1'b1;
                    end else begin
                        selected_valid[target_bank] = 1'b1;
                        selected_read[target_bank] = 1'b1;
                        selected_tail_read[target_bank] =
                            lane_base_q[lane] == 138;
                        selected_source_word[target_bank] =
                            lane_base_q[lane][7:0];
                        selected_logical_word[target_bank] =
                            lane_base_q[lane];
                        selected_stream_count[target_bank] = '0;
                        selected_fine[target_bank] = lane_fine_q[lane];
                        selected_low_logical[target_bank] = '0;
                        selected_tail5[target_bank] = '0;
                        selected_previous_top5[target_bank] = '0;
                        inject_fire[lane] = 1'b1;
                    end
                end
            end

            end
            for (int bank = 0; bank < BANKS; bank++)
                src_re[bank] =
                    selected_valid[bank] && selected_read[bank];
        end

        contribution_increment = popcount8(contribution_valid_vec);
        partial_write_increment = popcount8(partial_write_event);
        busy = (state != ST_IDLE);
        done = (state == ST_DONE);
        merge_re = (state == ST_MERGE) &&
                   (merge_issue_addr_q < WORDS);

        merged_data = '0;
        for (int bank = 0; bank < BANKS; bank++)
            merged_data = merged_data ^ merge_rdata[bank];
    end

    generate
      if (!RETIRE_WINDOW) begin : g_full_partial
        assign product_rvalid = 1'b0;
        assign product_rdata = '0;
        assign window_output_valid = 1'b0;
        assign window_output_addr = '0;
        assign window_output_data = '0;
        for (genvar bank = 0; bank < BANKS; bank++) begin : g_partial_bank
            (* ram_style = "block" *)
            logic [B-1:0] mem [0:WORDS-1];
            logic [WORDS-1:0] valid_rows_q;
            logic stage_valid_q;
            logic [7:0] stage_addr_q;
            logic [B-1:0] stage_contribution_q;
            logic stage_base_valid_q;
            logic stage_forward_q;
            logic [B-1:0] stage_forward_data_q;
            logic [B-1:0] bank_raw_rdata_q;
            logic merge_rvalid_q;
            logic merge_row_valid_q;
            wire bank_read_en;
            wire [7:0] bank_read_addr;
            wire [B-1:0] stage_base_data;
            wire [B-1:0] stage_write_data;

            assign stage_base_data = stage_forward_q ?
                                     stage_forward_data_q :
                                     bank_raw_rdata_q;
            assign stage_write_data = stage_contribution_q ^
                                      (stage_base_valid_q ?
                                       stage_base_data : '0);
            assign bank_read_en = contribution_valid[bank] || merge_re;
            assign bank_read_addr = contribution_valid[bank] ?
                                    contribution_addr[bank] :
                                    merge_issue_addr_q;
            assign partial_write_event[bank] = stage_valid_q;
            assign merge_rdata[bank] = merge_row_valid_q ?
                                       bank_raw_rdata_q : '0;
            assign merge_rvalid[bank] = merge_rvalid_q;
            assign src_row[bank] = selected_source_word[bank][7:3];

            if (BRAM_ACCUM) begin : g_bram_mem
`ifdef HQC_VIVADO
                // Use read-first BRAM and explicit RAW forwarding. Series-7
                // SDP block RAM does not support mixed-port write-first mode.
                xpm_memory_sdpram #(
                    .ADDR_WIDTH_A(8), .ADDR_WIDTH_B(8),
                    .BYTE_WRITE_WIDTH_A(B), .CLOCKING_MODE("common_clock"),
                    .ECC_MODE("no_ecc"), .MEMORY_INIT_FILE("none"),
                    .MEMORY_INIT_PARAM("0"), .MEMORY_PRIMITIVE("block"),
                    .MEMORY_SIZE(256*B), .READ_DATA_WIDTH_B(B),
                    .READ_LATENCY_B(1), .WRITE_DATA_WIDTH_A(B),
                    .WRITE_MODE_B("read_first"), .USE_MEM_INIT(0),
                    .SIM_ASSERT_CHK(1)
                ) u_mem (
                    .clka(clk), .clkb(clk), .ena(stage_valid_q),
                    .wea(stage_valid_q), .addra(stage_addr_q), .dina(stage_write_data),
                    .enb(bank_read_en), .addrb(bank_read_addr), .doutb(bank_raw_rdata_q),
                    .rstb(1'b0), .regceb(1'b1), .sleep(1'b0),
                    .injectsbiterra(1'b0), .injectdbiterra(1'b0),
                    .sbiterrb(), .dbiterrb()
                );
`else
                always_ff @(posedge clk) begin
                    if (stage_valid_q) mem[stage_addr_q] <= stage_write_data;
                    if (bank_read_en) bank_raw_rdata_q <= mem[bank_read_addr];
                end
`endif
            end else begin : g_read_first
                always_ff @(posedge clk) begin
                    if (stage_valid_q) mem[stage_addr_q] <= stage_write_data;
                    if (bank_read_en) bank_raw_rdata_q <= mem[bank_read_addr];
                end
            end

            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    valid_rows_q <= '0;
                    stage_valid_q <= 1'b0;
                    stage_addr_q <= '0;
                    stage_contribution_q <= '0;
                    stage_base_valid_q <= 1'b0;
                    stage_forward_q <= 1'b0;
                    stage_forward_data_q <= '0;
                    merge_rvalid_q <= 1'b0;
                    merge_row_valid_q <= 1'b0;
                end else begin
                    if (start)
                        valid_rows_q <= '0;

                    if (stage_valid_q)
                        valid_rows_q[stage_addr_q] <= 1'b1;

                    merge_rvalid_q <= merge_re;
                    if (merge_re)
                        merge_row_valid_q <=
                            valid_rows_q[merge_issue_addr_q];

                    stage_valid_q <= contribution_valid[bank];
                    if (contribution_valid[bank]) begin
                        stage_addr_q <= contribution_addr[bank];
                        stage_contribution_q <= contribution_data[bank];
                        stage_base_valid_q <=
                            valid_rows_q[contribution_addr[bank]] ||
                            (stage_valid_q &&
                             stage_addr_q == contribution_addr[bank]);
                        stage_forward_q <=
                            stage_valid_q &&
                            stage_addr_q == contribution_addr[bank];
                        stage_forward_data_q <= stage_write_data;
                    end
                end
            end
        end
      end else begin : g_window
        wire [B-1:0] retiring_data [0:BANKS-1];
        logic [B-1:0] retiring_xor;
        (* ram_style = "block" *) logic [B-1:0] result_mem [0:WORDS-1];
        logic [B-1:0] result_raw_q;
        logic result_stage_valid_q;
        logic result_stage_first_q;
        logic result_stage_old_q;
        logic [7:0] result_stage_addr_q;
        logic [B-1:0] result_stage_data_q;
        logic merge_valid_q;
        logic product_valid_q;
        wire consumer_re = RESIDENT_PRODUCT && product_re;
        wire consumer_we = RESIDENT_PRODUCT && product_we;
        wire stream_select = STREAM_RESULT_PORT && stream_result && window_output_valid;
        assign product_rvalid = RESIDENT_PRODUCT && (product_valid_q || stream_select);
        // A final-group stream reuses the consumer bus and the existing RMW
        // stage. A one-group product is the only stream without a prior row.
        assign product_rdata = RESIDENT_PRODUCT ?
            ((stream_select && result_stage_first_q ? '0 : result_raw_q) ^
             (stream_select ? result_stage_data_q : '0)) : '0;
        wire [B-1:0] result_write_data = result_stage_data_q ^
                               (result_stage_first_q ? '0 : result_raw_q);
        assign window_output_valid = result_stage_valid_q && !result_stage_old_q &&
                                      group_q + 1'b1 == group_count_q;
        assign window_output_addr = result_stage_addr_q;
        assign window_output_data = result_write_data;

        always_comb begin
            retiring_xor = '0;
            for (int bank = 0; bank < BANKS; bank++)
                retiring_xor = retiring_xor ^ retiring_data[bank];
        end

        // One global partial result. Consecutive retirements use distinct
        // addresses, so the synchronous RMW does not need a forwarding mux.
        always_ff @(posedge clk) begin
            if (result_stage_valid_q || consumer_we)
                result_mem[consumer_we ? product_waddr : result_stage_addr_q] <=
                    consumer_we ? product_wdata : result_write_data;
            if (window_retire || merge_re || consumer_re)
                result_raw_q <= result_mem[consumer_re ? product_raddr :
                    (window_retire ? window_retire_addr : merge_issue_addr_q)];
        end
        always_ff @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                result_stage_valid_q <= 1'b0;
                result_stage_first_q <= 1'b0;
                result_stage_old_q <= 1'b0;
                result_stage_addr_q <= '0;
                result_stage_data_q <= '0;
                merge_valid_q <= 1'b0;
                product_valid_q <= 1'b0;
            end else begin
                result_stage_valid_q <= window_retire;
                merge_valid_q <= merge_re;
                product_valid_q <= consumer_re;
                if (window_retire) begin
                    result_stage_first_q <= early_tail ? group_q == 1 : group_q == 0;
                    result_stage_old_q <= early_tail;
                    result_stage_addr_q <= window_retire_addr;
                    // Mask after bank reduction: masking commutes with XOR.
                    result_stage_data_q <= RETIRE_MASK && window_retire_addr == WORDS-1 ?
                                           retiring_xor & LAST_MASK : retiring_xor;
                end
            end
        end

`ifndef SYNTHESIS
        always @(posedge clk)
            if (rst_n && (consumer_re || consumer_we)) begin
                assert (!window_retire && !merge_re && !result_stage_valid_q)
                    else $fatal(1, "product RAM ownership overlap");
                assert ((!consumer_re || product_raddr < WORDS) &&
                        (!consumer_we || product_waddr < WORDS))
                    else $fatal(1, "product RAM consumer address out of range");
            end
`endif

        for (genvar bank = 0; bank < BANKS; bank++) begin : g_bank
            // Two asynchronous reads (RMW and retirement), one write.
            // This is intentionally small distributed RAM, not a BRAM
            // incorrectly pretending to provide three independent ports.
            logic [WINDOW_SLOTS-1:0] valid_q;
            wire update_valid;
            wire [7:0] update_addr;
            wire [B-1:0] update_data;
`ifdef HQC_FOLD4_FUNNEL
            assign update_valid = folded_valid[bank];
            assign update_addr = folded_addr[bank];
            assign update_data = folded_data[bank];
`ifndef SYNTHESIS
            logic ref_valid_q;
            logic [7:0] ref_addr_q;
            logic [B-1:0] ref_data_q;
            always_ff @(posedge clk)
                if (rst_n && !rst_fast) begin
                    assert (update_valid === ref_valid_q &&
                        (!ref_valid_q || (update_addr === ref_addr_q && update_data === ref_data_q)))
                        else $fatal(1, "Fold4 mismatch bank=%0d", bank);
                    ref_valid_q <= contribution_valid[bank];
                    ref_addr_q <= contribution_addr[bank];
                    ref_data_q <= contribution_data[bank];
                end else ref_valid_q <= 1'b0;
`endif
`elsif HQC_WINDOW_DELAY_PROBE
            // Simulation model of one additional core cycle before writeback.
            logic delayed_valid_q;
            logic [7:0] delayed_addr_q;
            logic [B-1:0] delayed_data_q;
            always_ff @(posedge clk or negedge rst_n)
                if (!rst_n) delayed_valid_q <= 1'b0;
                else delayed_valid_q <= contribution_valid[bank];
            always_ff @(posedge clk)
                if (contribution_valid[bank]) begin
                    delayed_addr_q <= contribution_addr[bank];
                    delayed_data_q <= contribution_data[bank];
                end
            assign update_valid = delayed_valid_q;
            assign update_addr = delayed_addr_q;
            assign update_data = delayed_data_q;
`else
            assign update_valid = contribution_valid[bank];
            assign update_addr = contribution_addr[bank];
            assign update_data = contribution_data[bank];
`endif
            wire [WINDOW_ADDR_W-1:0] write_slot = update_addr[WINDOW_ADDR_W-1:0];
            wire [WINDOW_ADDR_W-1:0] retire_slot = window_retire_addr[WINDOW_ADDR_W-1:0];
`ifdef HQC_WINDOW_RETIRE_FORWARD
            wire forward_retire = update_valid && window_retire &&
                                  update_addr == window_retire_addr;
`else
            wire forward_retire = 1'b0;
`endif
            wire store_update = update_valid && !forward_retire;
            wire [B-1:0] prior_value, retire_value;
            assign retiring_data[bank] = (valid_q[retire_slot] ?
                                         retire_value : '0) ^
                                         (forward_retire ? update_data : '0);
            assign partial_write_event[bank] = update_valid;
            assign src_row[bank] = selected_source_word[bank][7:3];
            assign merge_rdata[bank] = bank == 0 ? result_raw_q : '0;
            assign merge_rvalid[bank] = merge_valid_q;

            wire [B-1:0] next_value;
`ifdef HQC_PACKED_WINDOW_XOR
            wire [B-1:0] contribution = update_data;
            wire [B-1:0] previous = prior_value;
            for (genvar bit_id = 0; bit_id < B; bit_id += 2) begin : g_xor_pair
                // Each output is incoming XOR (valid AND old); I5 selects O6's upper table.
                (* DONT_TOUCH = "yes" *) LUT6_2 #(.INIT(64'h55aaff006c6c6c6c)) u_xor (
                    .I0(valid_q[write_slot]), .I1(contribution[bit_id]), .I2(previous[bit_id]),
                    .I3(contribution[bit_id+1]), .I4(previous[bit_id+1]), .I5(1'b1),
                    .O5(next_value[bit_id]), .O6(next_value[bit_id+1])
                );
            end
`ifndef SYNTHESIS
            always @(posedge clk) if (rst_n && store_update)
                assert (next_value === (contribution ^ (valid_q[write_slot] ? previous : '0)))
                    else $fatal(1, "Packed window update differs at bank %0d", bank);
`endif
`else
            assign next_value = update_data ^ (valid_q[write_slot] ? prior_value : '0);
`endif
`ifdef HQC_PACKED_WINDOW_RAM
            // Each SLICEM stores four bits twice, with the RMW read using
            // the write address. RAM32X1D inference needs two LUTs per bit.
            for (genvar n = 0; n < B; n += 4) begin : g_ram_word
                RAM32M u_ram (
                    .ADDRA({1'b0, retire_slot}), .ADDRB({1'b0, retire_slot}),
                    .ADDRC({1'b0, write_slot}), .ADDRD({1'b0, write_slot}),
                    .DIA(next_value[n+:2]), .DIB(next_value[n+2+:2]),
                    .DIC(next_value[n+:2]), .DID(next_value[n+2+:2]),
                    .DOA(retire_value[n+:2]), .DOB(retire_value[n+2+:2]),
                    .DOC(prior_value[n+:2]), .DOD(prior_value[n+2+:2]),
                    .WCLK(clk), .WE(store_update)
                );
            end
`else
            (* ram_style = "distributed" *) logic [B-1:0] mem [0:WINDOW_SLOTS-1];
            assign prior_value = mem[write_slot];
            assign retire_value = mem[retire_slot];
            always_ff @(posedge clk)
                if (store_update) mem[write_slot] <= next_value;
`endif
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    valid_q <= '0;
                else if (start || (state == ST_RUN && window_group_done))
                    valid_q <= '0;
                else begin
                    if (window_retire)
                        valid_q[retire_slot] <= 1'b0;
                    if (store_update)
                        valid_q[write_slot] <= 1'b1;
                end
            end
`ifndef SYNTHESIS
            logic [7:0] debug_addr [0:WINDOW_SLOTS-1];
            always_ff @(posedge clk) begin
                if (rst_n && update_valid) begin
                    assert (!valid_q[write_slot] ||
                            debug_addr[write_slot] == update_addr)
                        else $fatal(1, "window overwrites live word bank=%0d", bank);
                    assert ((!early_tail && window_cycle_q < RETIRE_DELAY) ||
                            update_addr > window_retire_addr || forward_retire)
                        else $fatal(1, "late contribution bank=%0d word=%0d cycle=%0d",
                                    bank, update_addr, window_cycle_q);
                    debug_addr[write_slot] <= update_addr;
                end
                if (rst_n && window_retire && valid_q[retire_slot])
                    assert (debug_addr[retire_slot] == window_retire_addr)
                        else $fatal(1, "window retirement tag mismatch bank=%0d", bank);
                if (rst_n && state == ST_RUN && window_group_done)
                    assert (valid_q == 0)
                        else $fatal(1, "window did not drain bank=%0d", bank);
            end
`endif
        end
      end
    endgenerate

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            weight_q <= '0;
            group_q <= '0;
            group_count_q <= '0;
            age_q <= '0;
            early_started_q <= 1'b0;
            prefetch_requested_q <= 1'b0;
            prefetch_valid_q <= 1'b0;
            contribution_count_q <= '0;
            partial_write_count_q <= '0;
            expected_contributions_q <= '0;
            merge_issue_addr_q <= '0;
            merge_response_addr_q <= '0;
            merge_response_valid <= 1'b0;
            result_we <= 1'b0;
            result_waddr <= '0;
            result_wdata <= '0;
            for (int lane = 0; lane < BANKS; lane++) begin
                lane_active_q[lane] <= 1'b0;
                lane_injected_q[lane] <= 1'b0;
                lane_base_q[lane] <= '0;
                lane_fine_q[lane] <= '0;
                lane_delay_q[lane] <= '0;
                prefetch_idx_q[lane] <= '0;
                payload_valid_q[lane] <= 1'b0;
                payload_q[lane] <= '0;
            end
        end else begin
            result_we <= 1'b0;
            if (RETIRE_WINDOW && window_output_valid) begin
                result_we <= 1'b1;
                result_waddr <= window_output_addr;
                result_wdata <= window_output_data;
            end
            merge_response_valid <= merge_re;
            if (merge_re) begin
                merge_response_addr_q <= merge_issue_addr_q;
                merge_issue_addr_q <= merge_issue_addr_q + 1'b1;
            end

            for (int bank = 0; bank < BANKS; bank++) begin
                payload_valid_q[bank] <= selected_valid[bank] &&
                                         (state == ST_RUN);
                if (selected_valid[bank] && state == ST_RUN) begin
                    payload_q[bank].read <= selected_read[bank];
                    payload_q[bank].tail_read <=
                        selected_tail_read[bank];
                    payload_q[bank].synth <= selected_synth[bank];
                    payload_q[bank].hops <= selected_hops[bank];
                    payload_q[bank].source_word <=
                        selected_source_word[bank];
                    payload_q[bank].logical_word <=
                        selected_logical_word[bank];
                    payload_q[bank].stream_count <=
                        selected_stream_count[bank];
                    payload_q[bank].fine <= selected_fine[bank];
                    if (!READ_AHEAD) begin
                        payload_q[bank].low_logical <= selected_low_logical[bank];
                        payload_q[bank].tail5 <= selected_tail5[bank];
                        payload_q[bank].previous_top5 <= selected_previous_top5[bank];
                    end
                end
            end

            case (state)
                ST_IDLE: begin
                    early_started_q <= 1'b0;
                    prefetch_requested_q <= 1'b0;
                    prefetch_valid_q <= 1'b0;
                    if (start) begin
                        weight_q <= weight;
                        group_q <= '0;
                        group_count_q <= (weight + BANKS-1) >> 3;
                        state <= (weight == 0) ? ST_DONE : ST_IDX_REQ;
                    end
                end

                ST_IDX_REQ: state <= ST_IDX_WAIT;

                ST_IDX_WAIT: begin
                    if (&idx_rvalid) begin
                        for (int lane = 0; lane < BANKS; lane++) begin
                            lane_active_q[lane] <= (lane < weight_q);
                            lane_injected_q[lane] <= 1'b0;
                            lane_base_q[lane] <= base_word(idx_rdata[lane]);
                            lane_fine_q[lane] <= fine_shift(idx_rdata[lane]);
                            lane_delay_q[lane] <=
                                injection_delay(idx_rdata[lane], lane);
                        end
                        age_q <= '0;
                        contribution_count_q <= '0;
                        partial_write_count_q <= '0;
                        expected_contributions_q <=
                            contribution_total(active_lanes(weight_q, 0));
                        prefetch_requested_q <= 1'b0;
                        prefetch_valid_q <= 1'b0;
                        state <= ST_RUN;
                    end
                end

                ST_RUN: begin
                    if (age_q < 7) age_q <= age_q + 1'b1;
                    for (int lane = 0; lane < BANKS; lane++)
                        if (inject_fire[lane])
                            lane_injected_q[lane] <= 1'b1;

                    contribution_count_q <=
                        contribution_count_q + contribution_increment;
                    partial_write_count_q <=
                        partial_write_count_q + partial_write_increment;
                    // The old group owns all contributions through its final
                    // retirement; the new group's first contribution follows.
                    if (early_tail && window_cycle_q == OLD_TAIL-1) begin
                        contribution_count_q <= '0;
                        partial_write_count_q <= '0;
                        expected_contributions_q <= contribution_total(
                            active_lanes(weight_q, group_q));
                    end

                    if (idx_re) prefetch_requested_q <= 1'b1;
                    if (prefetch_requested_q && (&idx_rvalid)) begin
                        for (int lane = 0; lane < BANKS; lane++)
                            prefetch_idx_q[lane] <= idx_rdata[lane];
                        prefetch_valid_q <= 1'b1;
                    end

                    if (group_handoff) begin
                        if (group_q + 1'b1 < group_count_q) begin
                            for (int lane = 0; lane < BANKS; lane++) begin
                                lane_active_q[lane] <=
                                    group_q*BANKS + BANKS + lane < weight_q;
                                lane_injected_q[lane] <= 1'b0;
                                lane_base_q[lane] <=
                                    base_word(prefetch_idx_q[lane]);
                                lane_fine_q[lane] <=
                                    fine_shift(prefetch_idx_q[lane]);
                                lane_delay_q[lane] <=
                                    injection_delay(prefetch_idx_q[lane],
                                                    lane);
                            end
                            group_q <= group_q + 1'b1;
                            age_q <= '0;
                            early_started_q <= early_issue;
                            if (!early_issue) begin
                                contribution_count_q <= '0;
                                partial_write_count_q <= '0;
                                expected_contributions_q <= contribution_total(
                                    active_lanes(weight_q, group_q + 1'b1));
                            end
                            prefetch_requested_q <= 1'b0;
                            prefetch_valid_q <= 1'b0;
                        end else begin
                            merge_issue_addr_q <= '0;
                            merge_response_valid <= 1'b0;
                            state <= RETIRE_WINDOW ? ST_MERGE_DRAIN : ST_MERGE;
                        end
                    end
                end

                ST_MERGE: begin
                    if (merge_response_valid && (&merge_rvalid)) begin
                        result_we <= 1'b1;
                        result_waddr <= merge_response_addr_q;
                        result_wdata <=
                            (merge_response_addr_q == WORDS-1) ?
                            (merged_data & LAST_MASK) : merged_data;
                        if (merge_response_addr_q == WORDS-1)
                            state <= ST_MERGE_DRAIN;
                    end
                end

                ST_MERGE_DRAIN: state <= ST_DONE;
                ST_DONE: state <= ST_IDLE;
                default: state <= ST_IDLE;
            endcase
        end
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (rst_n && state == ST_RUN) begin
            if (FIXED_HANDOFF)
                assert (group_handoff === (early_issue || counted_group_done) &&
                        (!window_group_done || group_q + 1'b1 == group_count_q))
                    else $fatal(1, "Fixed handoff diverged from counted schedule group=%0d phase=%0d",
                                group_q, window_cycle_q);
            assert (!request_collision)
                else $fatal(1, "L8 cross-bank schedule generated a collision");
            for (int bank = 0; bank < BANKS; bank++) begin
                assert (!src_rvalid[bank] ||
                        (response_valid[bank] && response_token[bank].read))
                    else $fatal(1, "operand response without request metadata");
                if (READ_AHEAD && response_valid[bank] && response_token[bank].read)
                    assert (src_rvalid[bank])
                        else $fatal(1, "read-ahead operand response missed its slot");
`ifdef HQC_MUL_REPHASE_RAW_HIGH
                if (response_valid[bank] && response_token[bank].synth)
                    assert (response_token[bank].stream_count == 0 ||
                            response_token[bank].fine < 5)
                        else $fatal(1, "Synthetic response still owns a contribution");
`endif
                if (selected_valid[bank] && selected_read[bank]) begin
                    assert (selected_source_word[bank] < WORDS)
                        else $fatal(1, "original source word is out of range");
                    assert (selected_source_word[bank][2:0] ==
                            bank[2:0])
                        else $fatal(1, "request routed to a non-local bank");
                end
            end
        end
        if (rst_n && state == ST_RUN && early_tail &&
            window_cycle_q == OLD_TAIL-1)
`ifdef HQC_WINDOW_RETIRE_FORWARD
            assert (partial_write_count_q + partial_write_increment ==
                    expected_contributions_q)
`else
            assert (partial_write_count_q == expected_contributions_q &&
                    partial_write_increment == 0)
`endif
                else $fatal(1, "Old group contributions did not drain at handoff");
        if (rst_n && state == ST_RUN && !early_tail &&
            group_q + 1'b1 < group_count_q &&
            partial_write_count_q + partial_write_increment ==
            expected_contributions_q)
            assert (prefetch_valid_q)
                else $fatal(1, "next index group was not prefetched");
    end
`endif

    initial begin
`ifdef HQC_MUL_PHYSICAL_REPHASE
        if (!SHARED_FUNNEL || !EARLY_GROUP || !FIXED_HANDOFF || READ_AHEAD != 2)
            $error("Physical rephase requires the fixed early-group shared window");
`endif
        if (READ_AHEAD < 0 || READ_AHEAD > 2)
            $error("READ_AHEAD must be 0, 1 or 2");
        if (READ_AHEAD && !RETIRE_WINDOW)
            $error("READ_AHEAD requires the window accumulator");
        if (EARLY_GROUP && (!RETIRE_WINDOW || READ_AHEAD != 2))
            $error("Early group issue requires the two-cycle window accumulator");
        if (RESIDENT_PRODUCT && !RETIRE_WINDOW)
            $error("RESIDENT_PRODUCT requires the window accumulator");
        if (N != 17669 || B != 128 || WORDS != 139 || BANKS != 8)
            $error("hqc_sparse_mul_b128_l8 is specialized for HQC-128");
    end
endmodule
