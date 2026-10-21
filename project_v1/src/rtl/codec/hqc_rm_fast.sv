module hqc_rm_fast (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  logic         decode,
    input  logic [7:0]   symbol_in,
    input  logic [127:0] rm_word_in [0:2],
    output logic [127:0] rm_word_out [0:2],
    output logic [7:0]   symbol_out,
    output logic         busy,
    output logic         done
);
    typedef enum logic [3:0] {
        RM_IDLE,
        RM_FHT,
        RM_PEAK,
        RM_PEAK_DRAIN1,
        RM_PEAK_DRAIN2,
        RM_PEAK_DRAIN3,
        RM_PEAK_REDUCE1,
        RM_PEAK_REDUCE2,
        RM_DONE
    } rm_state_e;

    rm_state_e state_q;
    logic [2:0] pass_q;
    logic [127:0] encoded_q;

    logic signed [9:0] metric_q [0:127];
    logic signed [9:0] metric_next [0:127];
    logic signed [8:0] metric_adjusted [0:31];
    logic [7:0] metric_abs [0:31];

    // Winner format: absolute metric, positive sign, transform position.
    logic [1:0] peak_batch_q;
    logic [15:0] candidate_next [0:31];
    logic [15:0] candidate_q [0:31];
    logic [15:0] cmp_l1 [0:15];
    logic [15:0] cmp_l2 [0:7];
    logic [15:0] batch8_q [0:7];
    logic [15:0] cmp_l3 [0:3];
    logic [15:0] batch4_q [0:3];
    logic [15:0] cmp_l4 [0:1];
    logic [15:0] batch_winner;
    logic [1:0] candidate_tag_q;
    logic [1:0] batch8_tag_q;
    logic [1:0] batch_tag_q;
    logic [15:0] batch_best_q [0:3];
    logic [15:0] pair_best_q [0:1];
    logic [7:0] final_symbol;

    function automatic logic [127:0] encode_symbol(input logic [7:0] m);
        logic [31:0] first_word;
        logic [31:0] word0;
        logic [31:0] word1;
        logic [31:0] word2;
        logic [31:0] word3;
        begin
            first_word  = {32{m[7]}};
            first_word ^= {32{m[0]}} & 32'haaaaaaaa;
            first_word ^= {32{m[1]}} & 32'hcccccccc;
            first_word ^= {32{m[2]}} & 32'hf0f0f0f0;
            first_word ^= {32{m[3]}} & 32'hff00ff00;
            first_word ^= {32{m[4]}} & 32'hffff0000;
            word0 = first_word;
            first_word ^= {32{m[5]}};
            word1 = first_word;
            first_word ^= {32{m[6]}};
            word3 = first_word;
            first_word ^= {32{m[5]}};
            word2 = first_word;
            encode_symbol = {word3, word2, word1, word0};
        end
    endfunction

    function automatic logic [15:0] select_winner(
        input logic [15:0] left,
        input logic [15:0] right
    );
        begin
            // Strict comparison preserves the lower transform index on ties.
            select_winner = (right[15:8] > left[15:8]) ? right : left;
        end
    endfunction

    always_comb begin
        for (int i = 0; i < 64; i++) begin
            // Only the DC metric can exceed signed nine-bit range (up to 384).
            if (i == 0) metric_next[i] = metric_q[2*i] + metric_q[2*i+1];
            else metric_next[i] = $signed(9'(metric_q[2*i] + metric_q[2*i+1]));
            metric_next[i+64] = $signed(9'(metric_q[2*i] - metric_q[2*i+1]));
        end

        for (int i = 0; i < 32; i++) begin
            metric_adjusted[i] = metric_q[{peak_batch_q, 5'(i)}];
            if (peak_batch_q == 0 && i == 0)
                metric_adjusted[i] = metric_q[0] - 10'sd192;
            metric_abs[i] = metric_adjusted[i][8] ?
                            -metric_adjusted[i] : metric_adjusted[i];
            candidate_next[i] = {
                metric_abs[i],
                (metric_adjusted[i] > 0),
                peak_batch_q,
                5'(i)
            };
        end

        for (int i = 0; i < 16; i++)
            cmp_l1[i] = select_winner(candidate_q[2*i], candidate_q[2*i+1]);
        for (int i = 0; i < 8; i++)
            cmp_l2[i] = select_winner(cmp_l1[2*i], cmp_l1[2*i+1]);
        for (int i = 0; i < 4; i++)
            cmp_l3[i] = select_winner(batch8_q[2*i], batch8_q[2*i+1]);
        for (int i = 0; i < 2; i++)
            cmp_l4[i] = select_winner(batch4_q[2*i], batch4_q[2*i+1]);
        batch_winner = select_winner(cmp_l4[0], cmp_l4[1]);
        final_symbol = (pair_best_q[1][15:8] > pair_best_q[0][15:8]) ?
                       pair_best_q[1][7:0] : pair_best_q[0][7:0];
    end

    always_comb begin
        for (int copy = 0; copy < 3; copy++)
            rm_word_out[copy] = encoded_q;
    end

    assign busy = (state_q != RM_IDLE);
    assign done = (state_q == RM_DONE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q <= RM_IDLE;
            pass_q <= '0;
            encoded_q <= '0;
            symbol_out <= '0;
        end else begin
            unique case (state_q)
                RM_IDLE: if (start) begin
                    if (decode) begin
                        pass_q <= '0;
                        state_q <= RM_FHT;
                    end else begin
                        encoded_q <= encode_symbol(symbol_in);
                        state_q <= RM_DONE;
                    end
                end

                RM_FHT: begin
                    if (pass_q == 3'd6) begin
                        state_q <= RM_PEAK;
                    end else
                        pass_q <= pass_q + 1'b1;
                end

                RM_PEAK: begin
                    if (peak_batch_q == 3) begin
                        state_q <= RM_PEAK_DRAIN1;
                    end
                end

                RM_PEAK_DRAIN1: begin
                    state_q <= RM_PEAK_DRAIN2;
                end

                RM_PEAK_DRAIN2: begin
                    state_q <= RM_PEAK_DRAIN3;
                end

                RM_PEAK_DRAIN3: begin
                    state_q <= RM_PEAK_REDUCE1;
                end

                RM_PEAK_REDUCE1: begin
                    state_q <= RM_PEAK_REDUCE2;
                end

                RM_PEAK_REDUCE2: begin
                    symbol_out <= final_symbol;
                    state_q <= RM_DONE;
                end

                RM_DONE: state_q <= RM_IDLE;
                default: state_q <= RM_IDLE;
            endcase
        end
    end

    // The datapath has no reset requirement: state_q prevents any value from
    // being observed before it has been written. Keeping it out of the
    // asynchronous-reset process avoids reset/set muxes on every FHT metric.
    always_ff @(posedge clk) begin
        if (state_q == RM_IDLE && start && decode) begin
            for (int i = 0; i < 128; i++)
                metric_q[i] <= 10'(rm_word_in[0][i]) +
                               10'(rm_word_in[1][i]) +
                               10'(rm_word_in[2][i]);
        end else if (state_q == RM_FHT) begin
            for (int i = 0; i < 128; i++)
                metric_q[i] <= metric_next[i];
            if (pass_q == 3'd6)
                peak_batch_q <= '0;
        end

        if (state_q == RM_PEAK) begin
            candidate_tag_q <= peak_batch_q;
            batch8_tag_q <= candidate_tag_q;
            batch_tag_q <= batch8_tag_q;
            for (int i = 0; i < 32; i++)
                candidate_q[i] <= candidate_next[i];
            for (int i = 0; i < 8; i++)
                batch8_q[i] <= cmp_l2[i];
            for (int i = 0; i < 4; i++)
                batch4_q[i] <= cmp_l3[i];
            if (peak_batch_q == 3)
                batch_best_q[batch_tag_q] <= batch_winner;
            if (peak_batch_q != 3)
                peak_batch_q <= peak_batch_q + 1'b1;
        end else if (state_q == RM_PEAK_DRAIN1) begin
            batch8_tag_q <= candidate_tag_q;
            batch_tag_q <= batch8_tag_q;
            for (int i = 0; i < 8; i++)
                batch8_q[i] <= cmp_l2[i];
            for (int i = 0; i < 4; i++)
                batch4_q[i] <= cmp_l3[i];
            batch_best_q[batch_tag_q] <= batch_winner;
        end else if (state_q == RM_PEAK_DRAIN2) begin
            batch_tag_q <= batch8_tag_q;
            for (int i = 0; i < 4; i++)
                batch4_q[i] <= cmp_l3[i];
            batch_best_q[batch_tag_q] <= batch_winner;
        end else if (state_q == RM_PEAK_DRAIN3) begin
            batch_best_q[batch_tag_q] <= batch_winner;
        end else if (state_q == RM_PEAK_REDUCE1) begin
            pair_best_q[0] <= select_winner(batch_best_q[0], batch_best_q[1]);
            pair_best_q[1] <= select_winner(batch_best_q[2], batch_best_q[3]);
        end
    end

`ifndef SYNTHESIS
    always @(posedge clk) begin
        if (rst_n && state_q == RM_PEAK) begin
            for (int i = 0; i < 32; i++)
                assert (metric_adjusted[i] >= -9'sd192 && metric_adjusted[i] <= 9'sd192)
                    else $fatal(1, "RM correlation width bound violated");
        end
        if (rst_n && state_q == RM_FHT) begin
            for (int i = 1; i < 64; i++)
                assert (($signed(metric_q[2*i]) + $signed(metric_q[2*i+1])) >= -10'sd192 &&
                        ($signed(metric_q[2*i]) + $signed(metric_q[2*i+1])) <= 10'sd192)
                    else $fatal(1, "RM non-DC sum bound violated");
            for (int i = 0; i < 64; i++)
                assert (($signed(metric_q[2*i]) - $signed(metric_q[2*i+1])) >= -10'sd192 &&
                        ($signed(metric_q[2*i]) - $signed(metric_q[2*i+1])) <= 10'sd192)
                    else $fatal(1, "RM difference bound violated");
        end
    end
`endif
endmodule
