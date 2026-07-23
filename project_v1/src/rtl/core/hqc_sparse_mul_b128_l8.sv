(* use_dsp = "no" *)
module hqc_sparse_mul_b128_l8 #(
    parameter int N = 17669,
    parameter int B = 128,
    parameter int WORDS = 139,
    parameter int LOGN = 15,
    parameter int MAX_W = 75,
    parameter int BANKS = 8
) (
    input  logic clk,
    input  logic rst_n,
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
    output logic busy,
    output logic done
);
    localparam logic [B-1:0] LAST_MASK = {{(B-5){1'b0}}, 5'b11111};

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

    logic req_valid_q [0:BANKS-1];
    logic req_tail_read_q [0:BANKS-1];
    logic [7:0] req_source_word_q [0:BANKS-1];
    logic [8:0] req_logical_word_q [0:BANKS-1];
    logic [7:0] req_stream_count_q [0:BANKS-1];
    logic [6:0] req_fine_q [0:BANKS-1];
    logic [B-1:0] req_low_logical_q [0:BANKS-1];
    logic [4:0] req_tail5_q [0:BANKS-1];
    logic [4:0] req_previous_top5_q [0:BANKS-1];

    logic token_valid_q [0:BANKS-1];
    logic token_synth_q [0:BANKS-1];
    logic [2:0] token_hops_q [0:BANKS-1];
    logic [7:0] token_source_word_q [0:BANKS-1];
    logic [8:0] token_logical_word_q [0:BANKS-1];
    logic [7:0] token_stream_count_q [0:BANKS-1];
    logic [6:0] token_fine_q [0:BANKS-1];
    logic [B-1:0] token_low_logical_q [0:BANKS-1];
    logic [4:0] token_tail5_q [0:BANKS-1];
    logic [4:0] token_previous_top5_q [0:BANKS-1];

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
        if (shift == 0)
            funnel_shift = low_word;
        else
            funnel_shift = (low_word >> shift) ^
                           (high_word << (B-shift));
    endfunction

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
        end
        for (int lane = 0; lane < BANKS; lane++)
            inject_fire[lane] = 1'b0;

        request_collision = 1'b0;
        if (state == ST_RUN) begin
            // Convert each original-word response into a transient logical
            // word. The doubled stream is never written to memory.
            for (int bank = 0; bank < BANKS; bank++) begin
                if (src_rvalid[bank] && req_valid_q[bank] &&
                    !req_tail_read_q[bank]) begin
                    response_logical_valid[bank] = 1'b1;
                    if (req_logical_word_q[bank] < 138)
                        response_logical_data[bank] = src_rdata[bank];
                    else if (req_logical_word_q[bank] == 138)
                        response_logical_data[bank] = {
                            src_rdata[bank][122:0],
                            req_tail5_q[bank]
                        };
                    else if (req_logical_word_q[bank] < 276)
                        response_logical_data[bank] = {
                            src_rdata[bank][122:0],
                            req_previous_top5_q[bank]
                        };
                    else
                        response_logical_data[bank] = {
                            118'b0,
                            src_rdata[bank][4:0],
                            req_previous_top5_q[bank]
                        };
                end

                if (response_logical_valid[bank] &&
                    (req_stream_count_q[bank] != 0)) begin
                    contribution_valid[bank] = 1'b1;
                    contribution_addr[bank] =
                        req_stream_count_q[bank] - 1'b1;
                    contribution_data[bank] = funnel_shift(
                        req_low_logical_q[bank],
                        response_logical_data[bank],
                        req_fine_q[bank]
                    );
                end else if (token_valid_q[bank] &&
                             token_synth_q[bank]) begin
                    contribution_valid[bank] =
                        token_stream_count_q[bank] != 0;
                    contribution_addr[bank] =
                        token_stream_count_q[bank] - 1'b1;
                    contribution_data[bank] = funnel_shift(
                        token_low_logical_q[bank],
                        '0,
                        token_fine_q[bank]
                    );
                end

                if (contribution_addr[bank] == WORDS-1)
                    contribution_data[bank] =
                        contribution_data[bank] & LAST_MASK;
                contribution_valid_vec[bank] =
                    contribution_valid[bank];
            end

            // A memory response advances only to the fixed neighboring bank.
            for (int bank = 0; bank < BANKS; bank++) begin
                int target_bank;
                target_bank = (bank + 1) & (BANKS-1);
                if (src_rvalid[bank] && req_valid_q[bank]) begin
                    if (req_tail_read_q[bank]) begin
                        if (selected_valid[target_bank])
                            request_collision = 1'b1;
                        else begin
                            selected_valid[target_bank] = 1'b1;
                            selected_read[target_bank] = 1'b0;
                            selected_hops[target_bank] = 3'd5;
                            selected_source_word[target_bank] = '0;
                            selected_logical_word[target_bank] =
                                req_logical_word_q[bank];
                            selected_stream_count[target_bank] =
                                req_stream_count_q[bank];
                            selected_fine[target_bank] =
                                req_fine_q[bank];
                            selected_low_logical[target_bank] =
                                req_low_logical_q[bank];
                            selected_tail5[target_bank] =
                                src_rdata[bank][4:0];
                            selected_previous_top5[target_bank] =
                                req_previous_top5_q[bank];
                        end
                    end else if (req_stream_count_q[bank] < WORDS) begin
                        if (selected_valid[target_bank])
                            request_collision = 1'b1;
                        else begin
                            selected_valid[target_bank] = 1'b1;
                            selected_stream_count[target_bank] =
                                req_stream_count_q[bank] + 1'b1;
                            selected_fine[target_bank] =
                                req_fine_q[bank];
                            selected_low_logical[target_bank] =
                                response_logical_data[bank];
                            selected_tail5[target_bank] =
                                req_tail5_q[bank];
                            selected_previous_top5[target_bank] =
                                src_rdata[bank][127:123];

                            if (req_logical_word_q[bank] < 137) begin
                                selected_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] =
                                    req_source_word_q[bank] + 1'b1;
                                selected_logical_word[target_bank] =
                                    req_logical_word_q[bank] + 1'b1;
                            end else if
                                (req_logical_word_q[bank] == 137) begin
                                selected_read[target_bank] = 1'b1;
                                selected_tail_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] = 8'd138;
                                selected_logical_word[target_bank] = 9'd138;
                            end else if
                                (req_logical_word_q[bank] < 276) begin
                                selected_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] =
                                    req_source_word_q[bank] + 1'b1;
                                selected_logical_word[target_bank] =
                                    req_logical_word_q[bank] + 1'b1;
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
                if (token_valid_q[bank] && !token_synth_q[bank]) begin
                    if (selected_valid[target_bank]) begin
                        request_collision = 1'b1;
                    end else begin
                        selected_valid[target_bank] = 1'b1;
                        selected_synth[target_bank] = 1'b0;
                        selected_source_word[target_bank] =
                            token_source_word_q[bank];
                        selected_logical_word[target_bank] =
                            token_logical_word_q[bank];
                        selected_stream_count[target_bank] =
                            token_stream_count_q[bank];
                        selected_fine[target_bank] =
                            token_fine_q[bank];
                        selected_low_logical[target_bank] =
                            token_low_logical_q[bank];
                        selected_tail5[target_bank] =
                            token_tail5_q[bank];
                        selected_previous_top5[target_bank] =
                            token_previous_top5_q[bank];
                        if (token_hops_q[bank] > 1) begin
                            selected_read[target_bank] = 1'b0;
                            selected_hops[target_bank] =
                                token_hops_q[bank] - 1'b1;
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

            // Keep the storage process free of resets and extra read ports so
            // Vivado recognizes a synchronous simple-dual-port block RAM.
            always_ff @(posedge clk) begin
                if (stage_valid_q)
                    mem[stage_addr_q] <= stage_write_data;
                if (bank_read_en)
                    bank_raw_rdata_q <= mem[bank_read_addr];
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
    endgenerate

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            weight_q <= '0;
            group_q <= '0;
            group_count_q <= '0;
            age_q <= '0;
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
                req_valid_q[lane] <= 1'b0;
                req_tail_read_q[lane] <= 1'b0;
                req_source_word_q[lane] <= '0;
                req_logical_word_q[lane] <= '0;
                req_stream_count_q[lane] <= '0;
                req_fine_q[lane] <= '0;
                req_low_logical_q[lane] <= '0;
                req_tail5_q[lane] <= '0;
                req_previous_top5_q[lane] <= '0;
                token_valid_q[lane] <= 1'b0;
                token_synth_q[lane] <= 1'b0;
                token_hops_q[lane] <= '0;
                token_source_word_q[lane] <= '0;
                token_logical_word_q[lane] <= '0;
                token_stream_count_q[lane] <= '0;
                token_fine_q[lane] <= '0;
                token_low_logical_q[lane] <= '0;
                token_tail5_q[lane] <= '0;
                token_previous_top5_q[lane] <= '0;
            end
        end else begin
            result_we <= 1'b0;
            merge_response_valid <= merge_re;
            if (merge_re) begin
                merge_response_addr_q <= merge_issue_addr_q;
                merge_issue_addr_q <= merge_issue_addr_q + 1'b1;
            end

            for (int bank = 0; bank < BANKS; bank++) begin
                req_valid_q[bank] <= selected_valid[bank] &&
                                     selected_read[bank] &&
                                     (state == ST_RUN);
                token_valid_q[bank] <= selected_valid[bank] &&
                                       !selected_read[bank] &&
                                       (state == ST_RUN);
                if (selected_valid[bank] && selected_read[bank] &&
                    state == ST_RUN) begin
                    req_tail_read_q[bank] <=
                        selected_tail_read[bank];
                    req_source_word_q[bank] <=
                        selected_source_word[bank];
                    req_logical_word_q[bank] <=
                        selected_logical_word[bank];
                    req_stream_count_q[bank] <=
                        selected_stream_count[bank];
                    req_fine_q[bank] <= selected_fine[bank];
                    req_low_logical_q[bank] <=
                        selected_low_logical[bank];
                    req_tail5_q[bank] <= selected_tail5[bank];
                    req_previous_top5_q[bank] <=
                        selected_previous_top5[bank];
                end
                if (selected_valid[bank] && !selected_read[bank] &&
                    state == ST_RUN) begin
                    token_synth_q[bank] <= selected_synth[bank];
                    token_hops_q[bank] <= selected_hops[bank];
                    token_source_word_q[bank] <=
                        selected_source_word[bank];
                    token_logical_word_q[bank] <=
                        selected_logical_word[bank];
                    token_stream_count_q[bank] <=
                        selected_stream_count[bank];
                    token_fine_q[bank] <= selected_fine[bank];
                    token_low_logical_q[bank] <=
                        selected_low_logical[bank];
                    token_tail5_q[bank] <= selected_tail5[bank];
                    token_previous_top5_q[bank] <=
                        selected_previous_top5[bank];
                end
            end

            case (state)
                ST_IDLE: begin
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

                    if (idx_re) prefetch_requested_q <= 1'b1;
                    if (prefetch_requested_q && (&idx_rvalid)) begin
                        for (int lane = 0; lane < BANKS; lane++)
                            prefetch_idx_q[lane] <= idx_rdata[lane];
                        prefetch_valid_q <= 1'b1;
                    end

                    if (expected_contributions_q != 0 &&
                        partial_write_count_q + partial_write_increment ==
                        expected_contributions_q) begin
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
                            contribution_count_q <= '0;
                            partial_write_count_q <= '0;
                            expected_contributions_q <= contribution_total(
                                active_lanes(weight_q, group_q + 1'b1));
                            prefetch_requested_q <= 1'b0;
                            prefetch_valid_q <= 1'b0;
                        end else begin
                            merge_issue_addr_q <= '0;
                            merge_response_valid <= 1'b0;
                            state <= ST_MERGE;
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
            assert (!request_collision)
                else $fatal(1, "L8 cross-bank schedule generated a collision");
            for (int bank = 0; bank < BANKS; bank++) begin
                assert (!src_rvalid[bank] || req_valid_q[bank])
                    else $fatal(1, "operand response without request metadata");
                assert (!(req_valid_q[bank] && token_valid_q[bank]))
                    else $fatal(1, "read and hop token share one bank");
                if (selected_valid[bank] && selected_read[bank]) begin
                    assert (selected_source_word[bank] < WORDS)
                        else $fatal(1, "original source word is out of range");
                    assert (selected_source_word[bank][2:0] ==
                            bank[2:0])
                        else $fatal(1, "request routed to a non-local bank");
                end
            end
        end
        if (rst_n && state == ST_RUN &&
            group_q + 1'b1 < group_count_q &&
            partial_write_count_q + partial_write_increment ==
            expected_contributions_q)
            assert (prefetch_valid_q)
                else $fatal(1, "next index group was not prefetched");
    end
`endif

    initial begin
        if (N != 17669 || B != 128 || WORDS != 139 || BANKS != 8)
            $error("hqc_sparse_mul_b128_l8 is specialized for HQC-128");
    end
endmodule
