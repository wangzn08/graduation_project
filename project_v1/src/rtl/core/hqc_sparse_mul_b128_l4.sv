(* use_dsp = "no" *)
module hqc_sparse_mul_b128_l4 #(
    parameter int N = 17669,
    parameter int B = 128,
    parameter int WORDS = 139,
    parameter int LOGN = 15,
    parameter int MAX_W = 75,
    parameter int INDEX_LANES = 4
) (
    input  logic clk,
    input  logic rst_n,
    input  logic start,
    input  logic [6:0] weight,
    output logic idx_re [INDEX_LANES],
    output logic [6:0] idx_addr [INDEX_LANES],
    input  logic [LOGN-1:0] idx_rdata [INDEX_LANES],
    input  logic idx_rvalid [INDEX_LANES],
    output logic src_re [INDEX_LANES],
    output logic [7:0] src_addr [INDEX_LANES],
    input  logic [B-1:0] src_rdata [INDEX_LANES],
    input  logic src_rvalid [INDEX_LANES],
    output logic acc_re,
    output logic acc_we,
    output logic [7:0] acc_raddr,
    output logic [7:0] acc_waddr,
    output logic [B-1:0] acc_wdata,
    input  logic [B-1:0] acc_rdata,
    input  logic acc_rvalid,
    output logic busy,
    output logic done
);
    localparam logic [B-1:0] LAST_MASK = {{(B-5){1'b0}}, 5'b11111};

    typedef enum logic [3:0] {
        S_IDLE,
        S_IDX_REQ,
        S_IDX_WAIT,
        S_WRAP_REQ,
        S_LOW_REQ,
        S_HIGH_REQ,
        S_HIGH_WAIT,
        S_STREAM,
        S_DRAIN_SHIFT,
        S_DRAIN,
        S_DRAIN_WRITE,
        S_DONE
    } state_t;

    state_t state;
    logic [6:0] weight_q;
    logic [4:0] group_q;
    logic [4:0] group_count_q;
    logic [7:0] word_q;
    logic [LOGN-1:0] bit_pos_q [INDEX_LANES];
    logic lane_active_q [INDEX_LANES];
    logic [B-1:0] wrap_word_q [INDEX_LANES];
    logic [B-1:0] low_word_q [INDEX_LANES];
    logic [LOGN-1:0] next_group_pos_q [INDEX_LANES];
    logic next_group_active_q [INDEX_LANES];
    logic [LOGN-1:0] request_pos_q [INDEX_LANES];
    logic [7:0] stream_src_addr_q [INDEX_LANES];

    logic [B-1:0] lane_shift_q [INDEX_LANES];
    logic [B-1:0] shift_low_q [INDEX_LANES];
    logic [B-1:0] shift_high_q [INDEX_LANES];
    logic [7:0] shift_low_addr_q [INDEX_LANES];
    logic [6:0] shift_fine_q [INDEX_LANES];
    logic shift_input_valid_q;
    logic [7:0] shift_input_addr_q;
    logic shift_input_group_zero_q;
    logic lane_stage_valid_q;
    logic [7:0] lane_stage_addr_q;
    logic lane_stage_group_zero_q;
    logic write_valid_q;
    logic [7:0] write_addr_q;
    logic [B-1:0] write_data_q;

    logic [LOGN:0] advanced_pos [INDEX_LANES];
    logic [LOGN-1:0] next_pos [INDEX_LANES];
    logic [7:0] next_low_addr [INDEX_LANES];
    logic [7:0] next_high_addr [INDEX_LANES];
    logic [LOGN:0] request_advanced [INDEX_LANES];
    logic [LOGN-1:0] request_next_pos [INDEX_LANES];
    logic [7:0] request_next_low_addr [INDEX_LANES];
    logic [7:0] request_next_high_addr [INDEX_LANES];
    logic [B-1:0] current_high [INDEX_LANES];
    logic [B-1:0] lane_shifted [INDEX_LANES];
    logic [B-1:0] contribution;
    logic [B-1:0] staged_contribution;

    function automatic logic [B-1:0] funnel_shift(
        input logic [B-1:0] lo,
        input logic [B-1:0] hi,
        input logic [6:0] shift
    );
        begin
            if (shift == 0)
                funnel_shift = lo;
            else
                funnel_shift = (lo >> shift) ^ (hi << (B-shift));
        end
    endfunction

    integer lane;
    integer index_number;
    logic [7:0] low_addr;
    logic [6:0] fine;
    logic [B-1:0] compact_high;
    always_comb begin
        for (lane = 0; lane < INDEX_LANES; lane++) begin
            idx_re[lane] = 1'b0;
            idx_addr[lane] = '0;
            src_re[lane] = 1'b0;
            src_addr[lane] = '0;

            advanced_pos[lane] = {1'b0, bit_pos_q[lane]} + (LOGN+1)'(B);
            if (advanced_pos[lane] >= (LOGN+1)'(N))
                next_pos[lane] = advanced_pos[lane] - (LOGN+1)'(N);
            else
                next_pos[lane] = advanced_pos[lane][LOGN-1:0];
            next_low_addr[lane] = next_pos[lane][LOGN-1:7];
            next_high_addr[lane] = (next_low_addr[lane] == WORDS-1) ?
                                   8'd0 : next_low_addr[lane] + 1'b1;
            request_advanced[lane] = {1'b0, request_pos_q[lane]} + (LOGN+1)'(B);
            if (request_advanced[lane] >= (LOGN+1)'(N))
                request_next_pos[lane] = request_advanced[lane] - (LOGN+1)'(N);
            else
                request_next_pos[lane] = request_advanced[lane][LOGN-1:0];
            request_next_low_addr[lane] = request_next_pos[lane][LOGN-1:7];
            request_next_high_addr[lane] = (request_next_low_addr[lane] == WORDS-1) ?
                                           8'd0 : request_next_low_addr[lane] + 1'b1;
            current_high[lane] = src_rdata[lane];

            low_addr = shift_low_addr_q[lane];
            fine = shift_fine_q[lane];
            compact_high = shift_high_q[lane];
            if (!lane_active_q[lane]) begin
                lane_shifted[lane] = '0;
            end else if (low_addr == WORDS-2 && fine > 7'd5) begin
                compact_high = (shift_high_q[lane] & LAST_MASK) |
                               (wrap_word_q[lane] << 5);
                lane_shifted[lane] = funnel_shift(shift_low_q[lane], compact_high, fine);
            end else if (low_addr == WORDS-1) begin
                case (fine[2:0])
                    3'd0: lane_shifted[lane] = (shift_low_q[lane] & LAST_MASK) |
                                                       (wrap_word_q[lane] << 5);
                    3'd1: lane_shifted[lane] = (shift_low_q[lane] >> 1) |
                                                       (wrap_word_q[lane] << 4);
                    3'd2: lane_shifted[lane] = (shift_low_q[lane] >> 2) |
                                                       (wrap_word_q[lane] << 3);
                    3'd3: lane_shifted[lane] = (shift_low_q[lane] >> 3) |
                                                       (wrap_word_q[lane] << 2);
                    default: lane_shifted[lane] = (shift_low_q[lane] >> 4) |
                                                       (wrap_word_q[lane] << 1);
                endcase
            end else begin
                lane_shifted[lane] = funnel_shift(shift_low_q[lane], shift_high_q[lane], fine);
            end
        end

        contribution = lane_shifted[0] ^ lane_shifted[1] ^
                       lane_shifted[2] ^ lane_shifted[3];
        if (word_q == WORDS-1) contribution = contribution & LAST_MASK;
        staged_contribution = lane_shift_q[0] ^ lane_shift_q[1] ^
                              lane_shift_q[2] ^ lane_shift_q[3];

        acc_re = 1'b0;
        acc_we = 1'b0;
        acc_raddr = word_q;
        acc_waddr = write_addr_q;
        acc_wdata = write_data_q;
        busy = (state != S_IDLE);
        done = (state == S_DONE);

        if (state == S_IDX_REQ) begin
            for (lane = 0; lane < INDEX_LANES; lane++) begin
                index_number = group_q * INDEX_LANES + lane;
                if (index_number < weight_q) begin
                    idx_re[lane] = 1'b1;
                    idx_addr[lane] = index_number[6:0];
                end
            end
        end
        if (state == S_STREAM && word_q == 0 &&
            group_q + 1'b1 < group_count_q) begin
            for (lane = 0; lane < INDEX_LANES; lane++) begin
                index_number = (group_q + 1'b1) * INDEX_LANES + lane;
                if (index_number < weight_q) begin
                    idx_re[lane] = 1'b1;
                    idx_addr[lane] = index_number[6:0];
                end
            end
        end

        if (state == S_WRAP_REQ || state == S_LOW_REQ ||
            state == S_HIGH_REQ || state == S_STREAM) begin
            for (lane = 0; lane < INDEX_LANES; lane++) begin
                if (lane_active_q[lane]) begin
                    src_re[lane] = (state != S_STREAM) || (word_q != WORDS-1);
                    case (state)
                        S_WRAP_REQ: src_addr[lane] = 8'd0;
                        S_LOW_REQ: src_addr[lane] = bit_pos_q[lane][LOGN-1:7];
                        S_HIGH_REQ: begin
                            low_addr = bit_pos_q[lane][LOGN-1:7];
                            src_addr[lane] = (low_addr == WORDS-1) ? 8'd0 : low_addr + 1'b1;
                        end
                        default: src_addr[lane] = stream_src_addr_q[lane];
                    endcase
                end
            end
        end
        if ((state == S_DRAIN_SHIFT || state == S_DRAIN) &&
            group_q + 1'b1 < group_count_q) begin
            for (lane = 0; lane < INDEX_LANES; lane++) begin
                if (next_group_active_q[lane]) begin
                    src_re[lane] = 1'b1;
                    low_addr = next_group_pos_q[lane][LOGN-1:7];
                    src_addr[lane] = (state == S_DRAIN_SHIFT) ? low_addr :
                                     ((low_addr == WORDS-1) ? 8'd0 :
                                      low_addr + 1'b1);
                end
            end
        end

        if ((state == S_STREAM || state == S_DRAIN_SHIFT) && shift_input_valid_q) begin
            acc_re = (group_q != 0);
            acc_raddr = shift_input_addr_q;
        end
        if ((state == S_STREAM || state == S_DRAIN_SHIFT || state == S_DRAIN ||
             state == S_DRAIN_WRITE) && write_valid_q) begin
            acc_we = 1'b1;
            acc_waddr = write_addr_q;
            if (write_addr_q == WORDS-1) acc_wdata = acc_wdata & LAST_MASK;
        end
    end

    integer q;
    integer active_index;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE;
            weight_q <= '0;
            group_q <= '0;
            group_count_q <= '0;
            word_q <= '0;
            shift_input_valid_q <= 1'b0;
            shift_input_addr_q <= '0;
            shift_input_group_zero_q <= 1'b0;
            lane_stage_valid_q <= 1'b0;
            lane_stage_addr_q <= '0;
            lane_stage_group_zero_q <= 1'b0;
            write_valid_q <= 1'b0;
            write_addr_q <= '0;
            write_data_q <= '0;
            for (q = 0; q < INDEX_LANES; q++) begin
                bit_pos_q[q] <= '0;
                lane_active_q[q] <= 1'b0;
                wrap_word_q[q] <= '0;
                low_word_q[q] <= '0;
                next_group_pos_q[q] <= '0;
                next_group_active_q[q] <= 1'b0;
                request_pos_q[q] <= '0;
                stream_src_addr_q[q] <= '0;
                shift_low_q[q] <= '0;
                shift_high_q[q] <= '0;
                shift_low_addr_q[q] <= '0;
                shift_fine_q[q] <= '0;
                lane_shift_q[q] <= '0;
            end
        end else begin
            unique case (state)
                S_IDLE: begin
                    shift_input_valid_q <= 1'b0;
                    lane_stage_valid_q <= 1'b0;
                    write_valid_q <= 1'b0;
                    if (start) begin
                        weight_q <= weight;
                        group_q <= '0;
                        group_count_q <= (weight + 3) >> 2;
                        state <= (weight == 0) ? S_DONE : S_IDX_REQ;
                    end
                end

                S_IDX_REQ: state <= S_IDX_WAIT;

                S_IDX_WAIT: begin
                    for (q = 0; q < INDEX_LANES; q++) begin
                        active_index = group_q * INDEX_LANES + q;
                        lane_active_q[q] <= (active_index < weight_q);
                        if (active_index < weight_q) begin
                            if (idx_rdata[q] == 0)
                                bit_pos_q[q] <= '0;
                            else
                                bit_pos_q[q] <= LOGN'(N) - idx_rdata[q];
                        end else begin
                            bit_pos_q[q] <= '0;
                        end
                    end
                    state <= S_WRAP_REQ;
                end

                S_WRAP_REQ: state <= S_LOW_REQ;

                S_LOW_REQ: begin
                    for (q = 0; q < INDEX_LANES; q++) begin
                        if (lane_active_q[q]) wrap_word_q[q] <= src_rdata[q];
                    end
                    state <= S_HIGH_REQ;
                end

                S_HIGH_REQ: begin
                    for (q = 0; q < INDEX_LANES; q++) begin
                        if (lane_active_q[q]) low_word_q[q] <= src_rdata[q];
                    end
                    state <= S_HIGH_WAIT;
                end

                S_HIGH_WAIT: begin
                    for (q = 0; q < INDEX_LANES; q++) begin
                        if (lane_active_q[q]) begin
                            request_pos_q[q] <= next_pos[q];
                            stream_src_addr_q[q] <= next_high_addr[q];
                        end
                    end
                    word_q <= '0;
                    shift_input_valid_q <= 1'b0;
                    lane_stage_valid_q <= 1'b0;
                    write_valid_q <= 1'b0;
                    state <= S_STREAM;
                end

                S_STREAM: begin
                    if (word_q == 1 && group_q + 1'b1 < group_count_q) begin
                        for (q = 0; q < INDEX_LANES; q++) begin
                            active_index = (group_q + 1'b1) * INDEX_LANES + q;
                            next_group_active_q[q] <= (active_index < weight_q);
                            if (active_index < weight_q) begin
                                if (idx_rdata[q] == 0)
                                    next_group_pos_q[q] <= '0;
                                else
                                    next_group_pos_q[q] <= LOGN'(N) - idx_rdata[q];
                            end else begin
                                next_group_pos_q[q] <= '0;
                            end
                        end
                    end
                    for (q = 0; q < INDEX_LANES; q++) begin
                        shift_low_q[q] <= low_word_q[q];
                        shift_high_q[q] <= current_high[q];
                        shift_low_addr_q[q] <= bit_pos_q[q][LOGN-1:7];
                        shift_fine_q[q] <= bit_pos_q[q][6:0];
                        if (shift_input_valid_q)
                            lane_shift_q[q] <= lane_shifted[q];
                    end
                    shift_input_addr_q <= word_q;
                    shift_input_group_zero_q <= (group_q == 0);
                    shift_input_valid_q <= 1'b1;
                    lane_stage_addr_q <= shift_input_addr_q;
                    lane_stage_group_zero_q <= shift_input_group_zero_q;
                    lane_stage_valid_q <= shift_input_valid_q;
                    if (lane_stage_valid_q) begin
                        write_addr_q <= lane_stage_addr_q;
                        write_data_q <= lane_stage_group_zero_q ? staged_contribution :
                                        (acc_rdata ^ staged_contribution);
                        write_valid_q <= lane_stage_group_zero_q || acc_rvalid;
                    end else begin
                        write_valid_q <= 1'b0;
                    end
                    for (q = 0; q < INDEX_LANES; q++) begin
                        if (lane_active_q[q] && word_q != WORDS-1) begin
                            if (advanced_pos[q] >= (LOGN+1)'(N))
                                low_word_q[q] <= wrap_word_q[q];
                            else
                                low_word_q[q] <= current_high[q];
                            bit_pos_q[q] <= next_pos[q];
                            request_pos_q[q] <= request_next_pos[q];
                            stream_src_addr_q[q] <= request_next_high_addr[q];
                        end
                    end
                    if (word_q == WORDS-1) begin
                        state <= S_DRAIN_SHIFT;
                    end else begin
                        word_q <= word_q + 1'b1;
                    end
                end

                S_DRAIN_SHIFT: begin
                    for (q = 0; q < INDEX_LANES; q++)
                        if (shift_input_valid_q) lane_shift_q[q] <= lane_shifted[q];
                    lane_stage_addr_q <= shift_input_addr_q;
                    lane_stage_group_zero_q <= shift_input_group_zero_q;
                    lane_stage_valid_q <= shift_input_valid_q;
                    shift_input_valid_q <= 1'b0;
                    if (lane_stage_valid_q) begin
                        write_addr_q <= lane_stage_addr_q;
                        write_data_q <= lane_stage_group_zero_q ? staged_contribution :
                                        (acc_rdata ^ staged_contribution);
                        write_valid_q <= lane_stage_group_zero_q || acc_rvalid;
                    end else begin
                        write_valid_q <= 1'b0;
                    end
                    state <= S_DRAIN;
                end

                S_DRAIN: begin
                    if (lane_stage_valid_q) begin
                        write_addr_q <= lane_stage_addr_q;
                        write_data_q <= lane_stage_group_zero_q ? staged_contribution :
                                        (acc_rdata ^ staged_contribution);
                        write_valid_q <= lane_stage_group_zero_q || acc_rvalid;
                    end else begin
                        write_valid_q <= 1'b0;
                    end
                    lane_stage_valid_q <= 1'b0;
                    if (group_q + 1'b1 < group_count_q) begin
                        for (q = 0; q < INDEX_LANES; q++) begin
                            lane_active_q[q] <= next_group_active_q[q];
                            bit_pos_q[q] <= next_group_pos_q[q];
                            if (next_group_active_q[q])
                                low_word_q[q] <= src_rdata[q];
                        end
                    end
                    state <= S_DRAIN_WRITE;
                end

                S_DRAIN_WRITE: begin
                    write_valid_q <= 1'b0;
                    if (group_q + 1'b1 == group_count_q) begin
                        state <= S_DONE;
                    end else begin
                        group_q <= group_q + 1'b1;
                        word_q <= '0;
                        shift_input_valid_q <= 1'b0;
                        lane_stage_valid_q <= 1'b0;
                        for (q = 0; q < INDEX_LANES; q++) begin
                            request_pos_q[q] <= next_pos[q];
                            stream_src_addr_q[q] <= next_high_addr[q];
                        end
                        state <= S_STREAM;
                    end
                end

                S_DONE: state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
        end
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (rst_n && state == S_IDX_WAIT) begin
            for (q = 0; q < INDEX_LANES; q++)
                assert ((group_q * INDEX_LANES + q >= weight_q) || idx_rvalid[q]);
        end
        if (rst_n && state == S_STREAM && word_q != 0) begin
            for (q = 0; q < INDEX_LANES; q++)
                assert (!lane_active_q[q] || src_rvalid[q]);
        end
        if (rst_n && state == S_STREAM && word_q == 1 &&
            group_q + 1'b1 < group_count_q) begin
            for (q = 0; q < INDEX_LANES; q++)
                assert (((group_q + 1'b1) * INDEX_LANES + q >= weight_q) ||
                        idx_rvalid[q]);
        end
        if (rst_n && (state == S_DRAIN || state == S_DRAIN_WRITE) &&
            group_q + 1'b1 < group_count_q) begin
            for (q = 0; q < INDEX_LANES; q++)
                assert (!next_group_active_q[q] || src_rvalid[q]);
        end
        if (rst_n && state == S_STREAM && group_q != 0 && write_valid_q)
            assert (acc_rvalid);
    end
`endif
endmodule
