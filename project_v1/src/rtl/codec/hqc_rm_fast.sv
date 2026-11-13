module hqc_rm_fast #(
    parameter int PEAK_LANES = 16,
    parameter bit FOLD_FHT = 1,
    parameter bit STREAM_PEAK = 0,
    parameter int TERMINAL_BITS = 0,
    parameter int TERMINAL_W = 10
) (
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

    localparam int TILES = 128 >> TERMINAL_BITS;
    localparam int TILE_SIZE = 1 << TERMINAL_BITS;
    localparam int BATCHES = TILES / PEAK_LANES;
    localparam int BATCH_W = BATCHES > 1 ? $clog2(BATCHES) : 1;
    localparam int LANE_W = $clog2(PEAK_LANES);
    rm_state_e state_q;
    logic [2:0] pass_q;
    logic subtract_q;
    logic [127:0] encoded_q;

    logic signed [9:0] metric_q [0:127];
    logic signed [9:0] metric_next [0:127];
    logic signed [9:0] butterfly_sum_q [0:63];
    logic signed [8:0] metric_adjusted [0:PEAK_LANES-1];
    logic [7:0] metric_abs [0:PEAK_LANES-1];

    // Winner format: absolute metric, positive sign, transform position.
    logic [BATCH_W-1:0] peak_batch_q;
    logic [15:0] candidate_next [0:PEAK_LANES-1];
    logic [15:0] candidate_q [0:PEAK_LANES-1];
    logic [15:0] cmp_l1 [0:PEAK_LANES/2-1];
    logic [15:0] cmp_l2 [0:PEAK_LANES/4-1];
    logic [15:0] batch8_q [0:PEAK_LANES/4-1];
    logic [15:0] cmp_l3 [0:PEAK_LANES/8-1];
    logic [15:0] batch4_q [0:PEAK_LANES/8-1];
    logic [15:0] cmp_l4 [0:(PEAK_LANES >= 16 ? PEAK_LANES/16 : 1)-1];
    logic [15:0] batch_winner;
    logic [BATCH_W-1:0] candidate_tag_q;
    logic [BATCH_W-1:0] batch8_tag_q;
    logic [BATCH_W-1:0] batch_tag_q;
    logic [15:0] batch_best_q [0:BATCHES-1];
    logic [15:0] pair_best_q [0:(BATCHES > 1 ? BATCHES/2 : 1)-1];
    logic [15:0] final_winner;
    logic [7:0] final_symbol;
    logic [15:0] stream_best_q;
    logic [2:0] peak_valid_q;
    wire [15:0] stream_next =
        (batch_winner[15:8] > stream_best_q[15:8] ||
         (batch_winner[15:8] == stream_best_q[15:8] &&
          batch_winner[6:0] < stream_best_q[6:0])) ? batch_winner : stream_best_q;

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
            // Terminal witnesses need explicit ties: their indices are not ordered.
            select_winner = (right[15:8] > left[15:8] ||
                (TERMINAL_BITS != 0 && right[15:8] == left[15:8] &&
                 right[6:0] < left[6:0])) ? right : left;
        end
    endfunction

    always_comb begin
        for (int i = 0; i < 64; i++) begin
            // Only the DC metric can exceed signed nine-bit range (up to 384).
            if (FOLD_FHT) begin
                logic [10:0] with_carry;
                // Bit zero injects subtract_q into the same carry chain.
                with_carry = {metric_q[2*i], 1'b1} +
                    {(metric_q[2*i+1] ^ {10{subtract_q}}), subtract_q};
                metric_next[i] = with_carry[10:1];
                metric_next[i+64] = $signed(9'(metric_next[i]));
            end else begin
                if (i == 0) metric_next[i] = metric_q[2*i] + metric_q[2*i+1];
                else metric_next[i] = $signed(9'(metric_q[2*i] + metric_q[2*i+1]));
                metric_next[i+64] = $signed(9'(metric_q[2*i] - metric_q[2*i+1]));
            end
        end

        for (int i = 0; i < PEAK_LANES; i++) begin
            if (TERMINAL_BITS != 0) begin
                logic signed [TERMINAL_W-1:0] tile [0:TILE_SIZE-1];
                logic signed [TERMINAL_W-1:0] temp [0:TILE_SIZE-1];
                logic [15:0] best;
                int group_id;
                group_id = int'(peak_batch_q)*PEAK_LANES+i;
                for (int k=0; k<TILE_SIZE; k++)
                    tile[k] = metric_q[group_id*TILE_SIZE+k] -
                              (group_id == 0 ? 10'(192/TILE_SIZE) : 10'd0);
                // Only the preceding local stages are materialized. The last
                // butterfly emits one exact decision witness instead of two bins.
                for (int s=0; s<TERMINAL_BITS-1; s++) begin
                    for (int k=0; k<TILE_SIZE/2; k++) begin
                        temp[k] = tile[2*k]+tile[2*k+1];
                        temp[k+TILE_SIZE/2] = tile[2*k]-tile[2*k+1];
                    end
                    for (int k=0; k<TILE_SIZE; k++) tile[k] = temp[k];
                end
                best = '0;
                for (int k=0; k<TILE_SIZE/2; k++) begin
                    logic signed [TERMINAL_W-1:0] a, b;
                    logic [TERMINAL_W-1:0] aa, bb;
                    logic branch, positive;
                    logic [6:0] position;
                    logic [15:0] witness;
                    a=tile[2*k]; b=tile[2*k+1];
                    aa=a<0 ? -a : a; bb=b<0 ? -b : b;
                    branch = a != 0 && b != 0 && a[TERMINAL_W-1] != b[TERMINAL_W-1];
                    positive = a != 0 ? a > 0 : b > 0;
                    position = 7'(group_id + (k + (branch ? TILE_SIZE/2 : 0))*TILES);
                    witness = {8'(aa+bb),positive,position};
                    best = k == 0 ? witness : select_winner(best,witness);
                end
                candidate_next[i] = best;
                metric_adjusted[i] = '0;
                metric_abs[i] = '0;
            end else begin
            metric_adjusted[i] = metric_q[{peak_batch_q, LANE_W'(i)}];
            if (peak_batch_q == 0 && i == 0)
                metric_adjusted[i] = metric_q[0] - 10'sd192;
            metric_abs[i] = metric_adjusted[i][8] ?
                            -metric_adjusted[i] : metric_adjusted[i];
            candidate_next[i] = {
                metric_abs[i],
                (metric_adjusted[i] > 0),
                peak_batch_q,
                LANE_W'(i)
            };
            end
        end

        for (int i = 0; i < PEAK_LANES/2; i++)
            cmp_l1[i] = select_winner(candidate_q[2*i], candidate_q[2*i+1]);
        for (int i = 0; i < PEAK_LANES/4; i++)
            cmp_l2[i] = select_winner(cmp_l1[2*i], cmp_l1[2*i+1]);
        for (int i = 0; i < PEAK_LANES/8; i++)
            cmp_l3[i] = select_winner(batch8_q[2*i], batch8_q[2*i+1]);
        for (int i = 0; i < PEAK_LANES/16; i++)
            cmp_l4[i] = select_winner(batch4_q[2*i], batch4_q[2*i+1]);
        if (PEAK_LANES == 8)
            batch_winner = batch4_q[0];
        else if (PEAK_LANES == 32)
            batch_winner = select_winner(cmp_l4[0], cmp_l4[1]);
        else
            batch_winner = cmp_l4[0];
        final_winner = pair_best_q[0];
        for (int i = 1; i < BATCHES/2; i++)
            final_winner = select_winner(final_winner, pair_best_q[i]);
        final_symbol = final_winner[7:0];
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
            subtract_q <= 1'b0;
            encoded_q <= '0;
            symbol_out <= '0;
        end else begin
            unique case (state_q)
                RM_IDLE: if (start) begin
                    if (decode) begin
                        pass_q <= '0;
                        subtract_q <= 1'b0;
                        state_q <= RM_FHT;
                    end else begin
                        encoded_q <= encode_symbol(symbol_in);
                        state_q <= RM_DONE;
                    end
                end

                RM_FHT: begin
                    if (FOLD_FHT) subtract_q <= !subtract_q;
                    if (!FOLD_FHT || subtract_q) begin
                        if (pass_q == 3'(6-TERMINAL_BITS)) state_q <= RM_PEAK;
                        else pass_q <= pass_q + 1'b1;
                    end
                end

                RM_PEAK: begin
                    if (peak_batch_q == BATCHES-1) begin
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
                    if (STREAM_PEAK) begin
                        symbol_out <= stream_next[7:0];
                        state_q <= RM_DONE;
                    end else state_q <= RM_PEAK_REDUCE1;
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
        if (state_q == RM_IDLE && start && decode) peak_valid_q <= '0;
        else peak_valid_q <= {peak_valid_q[1:0],state_q == RM_PEAK};
        if (state_q == RM_IDLE && start && decode)
            stream_best_q <= '0;
        else if (STREAM_PEAK && peak_valid_q[2])
            stream_best_q <= stream_next;
        if (state_q == RM_IDLE && start && decode) begin
            for (int i = 0; i < 128; i++)
                metric_q[i] <= 10'(rm_word_in[0][i]) +
                               10'(rm_word_in[1][i]) +
                               10'(rm_word_in[2][i]);
        end else if (state_q == RM_FHT) begin
            // Both phases use the original pair; commit the transform together.
            if (FOLD_FHT && !subtract_q) begin
                for (int i = 0; i < 64; i++)
                    butterfly_sum_q[i] <= (i == 0) ? metric_next[i] :
                                          $signed(9'(metric_next[i]));
            end else begin
                for (int i = 0; i < 64; i++) begin
                    metric_q[i] <= FOLD_FHT ? butterfly_sum_q[i] : metric_next[i];
                    metric_q[i+64] <= metric_next[i+64];
                end
                if (pass_q == 3'(6-TERMINAL_BITS)) peak_batch_q <= '0;
            end
        end

        if (state_q == RM_PEAK) begin
            candidate_tag_q <= peak_batch_q;
            batch8_tag_q <= candidate_tag_q;
            batch_tag_q <= batch8_tag_q;
            for (int i = 0; i < PEAK_LANES; i++)
                candidate_q[i] <= candidate_next[i];
            for (int i = 0; i < PEAK_LANES/4; i++)
                batch8_q[i] <= cmp_l2[i];
            for (int i = 0; i < PEAK_LANES/8; i++)
                batch4_q[i] <= cmp_l3[i];
            if (!STREAM_PEAK && peak_batch_q >= 3)
                batch_best_q[batch_tag_q] <= batch_winner;
            if (peak_batch_q != BATCHES-1)
                peak_batch_q <= peak_batch_q + 1'b1;
        end else if (state_q == RM_PEAK_DRAIN1) begin
            batch8_tag_q <= candidate_tag_q;
            batch_tag_q <= batch8_tag_q;
            for (int i = 0; i < PEAK_LANES/4; i++)
                batch8_q[i] <= cmp_l2[i];
            for (int i = 0; i < PEAK_LANES/8; i++)
                batch4_q[i] <= cmp_l3[i];
            if (!STREAM_PEAK) batch_best_q[batch_tag_q] <= batch_winner;
        end else if (state_q == RM_PEAK_DRAIN2) begin
            batch_tag_q <= batch8_tag_q;
            for (int i = 0; i < PEAK_LANES/8; i++)
                batch4_q[i] <= cmp_l3[i];
            if (!STREAM_PEAK) batch_best_q[batch_tag_q] <= batch_winner;
        end else if (state_q == RM_PEAK_DRAIN3) begin
            if (!STREAM_PEAK) batch_best_q[batch_tag_q] <= batch_winner;
        end else if (state_q == RM_PEAK_REDUCE1) begin
            for (int i = 0; i < BATCHES/2; i++)
                pair_best_q[i] <= select_winner(batch_best_q[2*i], batch_best_q[2*i+1]);
        end
    end

`ifndef SYNTHESIS
    initial assert (TERMINAL_BITS >= 0 && TERMINAL_BITS <= 3 &&
                    (TERMINAL_BITS == 0 || STREAM_PEAK) && BATCHES >= 1 &&
                    (TERMINAL_W == 8 || TERMINAL_W == 10))
        else $fatal(1,"Invalid RM terminal decision configuration");
    initial assert (PEAK_LANES == 8 || PEAK_LANES == 16 || PEAK_LANES == 32)
        else $fatal(1, "RM PEAK_LANES must be 8, 16 or 32");
    always @(posedge clk) begin
        if (rst_n && state_q == RM_PEAK && TERMINAL_BITS != 0)
            for (int i=0; i<128; i++) begin
                int centered;
                centered = int'($signed(metric_q[i])) - (i<TILE_SIZE ? 192/TILE_SIZE : 0);
                assert (centered >= -192/TILE_SIZE && centered <= 192/TILE_SIZE)
                    else $fatal(1,"RM terminal input range bound violated");
            end
        if (rst_n && state_q == RM_PEAK) begin
            for (int i = 0; i < PEAK_LANES; i++)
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
