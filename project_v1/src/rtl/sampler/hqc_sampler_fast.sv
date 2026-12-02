module hqc_sampler_idx_ram #(
    parameter int DATA_W = 15
) (
    input  logic              clk,
    input  logic              we,
    input  logic [6:0]        waddr,
    input  logic [DATA_W-1:0] wdata,
    input  logic              re,
    input  logic [6:0]        raddr,
    output logic [DATA_W-1:0] rdata
);
    (* ram_style = "block" *) logic [DATA_W-1:0] mem [0:127];
    always_ff @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
        if (re)
            rdata <= mem[raddr];
    end
endmodule

`ifdef HQC51_S1_FOLD_REDUCE
module hqc51_support1_fold_reduce (
    input logic clk, load,
    input logic [23:0] candidate,
    output wire [14:0] residue
);
    localparam int N = 17669;
    (* rom_style = "distributed" *) logic [14:0] high_rom [0:63], mid_rom [0:63];
    logic [15:0] sum_q;
    initial for (int i=0; i<64; i++) begin
        high_rom[i] = 15'((i << 18) % N);
        mid_rom[i]  = 15'((i << 12) % N);
    end
    // The folded sum is below 3*N for every 24-bit input.
    always_ff @(posedge clk) if (load)
        sum_q <= {1'b0,high_rom[candidate[23:18]]} +
                 {1'b0,mid_rom[candidate[17:12]]} + {4'b0,candidate[11:0]};
    wire [16:0] minus_n  = {1'b0,sum_q} - 17'(N);
    wire [16:0] minus_2n = {1'b0,sum_q} - 17'(2*N);
    assign residue = !minus_2n[16] ? minus_2n[14:0] :
                      !minus_n[16] ? minus_n[14:0] : sum_q[14:0];
endmodule
`endif

module hqc_sampler_fast import hqc_kem_pkg::*; #(
    parameter int N = 17669,
    parameter int LOGN = 15,
    parameter int MAX_W = 75,
    parameter bit RANGE_PIPELINE = 0,
    parameter bit SUPPORT1_ONLY = 0,
`ifdef HQC_SAMPLER_BITMAP
    parameter bit BITMAP = 1
`else
    parameter bit BITMAP = 0
`endif
    ,parameter bit SINGLE_INDEX_SCAN = 0
) (
    input  logic                 clk,
    input  logic                 rst_n,
    input  logic                 start,
    input  samp_e                stype,
    input  logic [6:0]           weight,
    input  logic [63:0]          rand_data,
    input  logic                 rand_valid,
    input  logic                 rand_last,
    output logic                 rand_ready,
    input  logic [3:0]           idx_re,
    input  logic [4*7-1:0]       idx_raddr_flat,
    output logic [4*LOGN-1:0]    idx_rdata_flat,
    output logic [3:0]           idx_rvalid,
    output logic [15:0]          rand_bytes_used,
    output logic                 busy,
`ifdef HQC_KEM_DIRECT_INDEX
    output wire                  final_idx_valid,
    output wire                  support1_flush_committed,
    output wire [6:0]            final_idx_addr,
    output wire [LOGN-1:0]       final_idx_data,
`endif
`ifdef HQC_DENSE_SUPPORT
    input  logic                 dense_re,
    input  logic [7:0]           dense_addr,
    output wire [127:0]          dense_data,
    output logic                 dense_valid,
`endif
    output logic                 done
);
    localparam logic [23:0] REJECTION_LIMIT = 24'd16767881;
    localparam logic [15:0] N16 = N;

    typedef enum logic [3:0] {
        SA_IDLE,
        SA_S1_GET,
        SA_S1_REDUCE,
        SA_S1_SCAN_PRIME,
        SA_S1_SCAN,
        SA_S1_COMMIT,
        SA_S2_GET,
        SA_S2_MUL,
        SA_S2_FIX_PRIME,
        SA_S2_FIX_SCAN,
        SA_S2_COMMIT,
        SA_FLUSH,
        SA_DONE,
        SA_BM_INDEX_WAIT,
        SA_BM_QUERY,
        SA_BM_COMMIT
    } sampler_state_e;

    sampler_state_e state_q;
    logic [6:0] weight_q;
    logic [6:0] accepted_count_q;

    logic [63:0] rand_word_q;
    logic [3:0] rand_byte_pos_q;
    logic rand_word_valid_q;
    logic rand_last_word_q;
    logic [7:0] stream_byte;
    logic need_random;
    wire rand_fire = rand_valid && rand_ready;
`ifdef HQC51_S1_DIRECT_WORD
    localparam bit S1_DIRECT_WORD = 1'b1;
`ifndef HQC51_S1_WORD_ASSEMBLY
    initial $error("Direct Support1 word consumption requires word assembly");
`endif
`else
    localparam bit S1_DIRECT_WORD = 1'b0;
`endif
    wire s1_get_fire = rand_word_valid_q || (S1_DIRECT_WORD && rand_fire);
    wire s1_assembly_slot;
    wire s1_assembly_fire = s1_assembly_slot && s1_get_fire;
    wire [3:0] s1_byte_pos = S1_DIRECT_WORD && !rand_word_valid_q ? 4'd0 : rand_byte_pos_q;

    logic [23:0] candidate_q;
    logic [1:0] candidate_byte_q;
    logic [14:0] reduce_rem_q;
    logic [2:0] reduce_group_q;
    logic [3:0] reduce_digits;
    logic [14:0] reduce_next;
    wire [14:0] reduce_result;
    logic [23:0] completed_candidate;
    logic candidate_complete;
`ifdef HQC51_S1_EARLY_FOLD
    localparam bit S1_EARLY_FOLD = 1'b1;
`ifndef HQC51_S1_FOLD_REDUCE
    initial $error("Early Support1 fold requires the folded reducer");
`endif
`else
    localparam bit S1_EARLY_FOLD = 1'b0;
`endif
`ifdef HQC51_S1_FOLD_REDUCE
    initial if (N!=17669 || LOGN!=15) $error("Folded Support1 reduction requires HQC-1");
    hqc51_support1_fold_reduce u_fold_reduce (
        .clk,.load(S1_EARLY_FOLD ? s1_assembly_fire && candidate_complete :
                                  state_q==SA_S1_REDUCE && reduce_group_q==3'd4),
        .candidate(S1_EARLY_FOLD ? completed_candidate : candidate_q),.residue(reduce_result)
    );
`else
    assign reduce_result = reduce_next;
`endif
    logic [14:0] reduced_candidate_q;
    logic [3:0] bytes_next_pos;
    logic [1:0] bytes_take;
`ifdef HQC51_S1_FIXED_SERVICE
    logic s1_threshold_reject_q;
    wire s1_rejected = s1_threshold_reject_q;
    initial if (!BITMAP) $error("Fixed Support1 service requires bitmap duplicate checking");
`else
    wire s1_rejected = 1'b0;
`endif
`ifdef HQC51_S1_WORD_ASSEMBLY
    logic [23:0] candidate_chunk;
`endif

    logic [47:0] mul_acc_q;
    logic [47:0] mul_mcand_q;
    logic [15:0] mul_factor_q;
    logic [3:0] mul_step_q;
    logic [47:0] mul_term;
    logic [47:0] mul_sum;
    logic [47:0] mul_final_sum;
    logic [31:0] selected_u32;
    wire range_valid;
    wire [14:0] range_candidate;
    generate
        if (RANGE_PIPELINE && !SUPPORT1_ONLY) begin : g_range_pipeline
            hqc_fast_range_const u_range (
                .clk, .rst_n,
                .in_valid(state_q == SA_S2_GET && (rand_word_valid_q || rand_fire)),
                .random_word(rand_word_valid_q ? selected_u32 : rand_data[31:0]),
                .index(accepted_count_q),
                .out_valid(range_valid), .candidate(range_candidate)
            );
        end else begin : g_range_serial
            assign range_valid = 1'b0;
            assign range_candidate = '0;
        end
    endgenerate

    logic [6:0] fix_i_q;
    logic [14:0] fix_target_q;
    logic first_fix_scan_q;
    logic scan_decision_valid_q;
    logic scan_duplicate_q;
    logic scan_stop_q;
    logic [6:0] scan_base_q;
    localparam int SCAN_LANES = BITMAP ? (SINGLE_INDEX_SCAN ? 1 : 4) : 14;
    logic [LOGN-1:0] scan_rdata [0:SCAN_LANES-1];
    logic scan_re;
    logic [6:0] scan_raddr [0:SCAN_LANES-1];

    logic compare_duplicate;
    logic sample_we;
    logic [6:0] sample_waddr;
    logic [LOGN-1:0] sample_wdata;
    logic mem_we_q;
    logic [6:0] mem_waddr_q;
    logic [LOGN-1:0] mem_wdata_q;
    localparam int BITMAP_WORDS = (N + 63)/64;
    logic bitmap_support1_mode_q;
    wire bitmap_support1_q=SUPPORT1_ONLY || bitmap_support1_mode_q;
    logic [LOGN-1:0] bitmap_target_q;
    logic [127:0] bitmap_low_q;
    logic [BITMAP_WORDS-1:0] bitmap_valid_q;
    logic bitmap_word_valid_q;
    wire [63:0] bitmap_rdata;
    wire bitmap_low = bitmap_target_q < 128;
`ifdef HQC_BITMAP_LOOKAHEAD
    localparam bit BITMAP_LOOKAHEAD = BITMAP;
`else
    localparam bit BITMAP_LOOKAHEAD = 0;
`endif
    wire fix_query = BITMAP_LOOKAHEAD && state_q == SA_BM_INDEX_WAIT;
`ifdef HQC51_S1_QUERY_FOLD
    localparam bit S1_QUERY_FOLD = 1'b1;
    initial if (!(BITMAP && S1_EARLY_FOLD)) $error("Support1 query fold requires early fold and bitmap");
`else
    localparam bit S1_QUERY_FOLD = 1'b0;
`endif
    wire s1_query_fold = S1_QUERY_FOLD && state_q == SA_S1_REDUCE && reduce_group_q == 3'd5;
    wire [LOGN-1:0] s1_query_addr = s1_rejected ? '0 : reduce_result;
    // Sample the residue address on the same edge as its destination tag.
    wire bitmap_query = state_q == SA_BM_QUERY || fix_query || s1_query_fold;
    wire [LOGN-1:0] bitmap_query_target = s1_query_fold ? s1_query_addr :
                                         fix_query ? scan_rdata[0] : bitmap_target_q;
    wire bitmap_query_high = bitmap_query_target >= 128;
    wire bitmap_low_hit;
    wire bitmap_hit = bitmap_low ? bitmap_low_hit :
        (bitmap_word_valid_q && bitmap_rdata[bitmap_target_q[5:0]]);
    wire bitmap_accept = state_q == SA_BM_COMMIT &&
                          (!bitmap_support1_q || (!bitmap_hit && !s1_rejected));
`ifdef HQC51_S1_COMMIT_OVERLAP
    localparam bit S1_COMMIT_OVERLAP = 1'b1;
    initial if (!(S1_DIRECT_WORD && S1_QUERY_FOLD)) $error("Support1 commit overlap requires direct word and query fold");
`else
    localparam bit S1_COMMIT_OVERLAP = 1'b0;
`endif
    wire s1_last_commit = bitmap_accept && bitmap_support1_q && accepted_count_q==weight_q-1'b1;
    assign s1_assembly_slot = state_q == SA_S1_GET ||
                              (S1_COMMIT_OVERLAP && state_q == SA_BM_COMMIT && bitmap_support1_q && !s1_last_commit);
`ifdef HQC_KEM_DIRECT_INDEX
    // Raw Support2 candidates are provisional until the bitmap correction.
    assign final_idx_valid = BITMAP && bitmap_accept;
    assign support1_flush_committed = BITMAP && bitmap_support1_q && state_q == SA_FLUSH;
    assign final_idx_addr = sample_waddr;
    assign final_idx_data = sample_wdata;
`endif
    wire [LOGN-1:0] bitmap_chosen = (!bitmap_support1_q && bitmap_hit) ?
                                   LOGN'(fix_i_q) : bitmap_target_q;
    wire bitmap_high_write = bitmap_accept && bitmap_chosen >= 128;

`ifdef HQC_BITMAP_LOW_QUERY_PIPE
    logic [7:0] bitmap_low_hit_rows_q;
    for (genvar row = 0; row < 8; row++) begin : g_low_query
        wire [15:0] bits_in_row = bitmap_low_q[row*16 +: 16];
        always_ff @(posedge clk)
            if (bitmap_query)
                bitmap_low_hit_rows_q[row] <= bits_in_row[bitmap_query_target[3:0]];
    end
    assign bitmap_low_hit = bitmap_low_hit_rows_q[bitmap_target_q[6:4]];
`ifndef SYNTHESIS
    always @(posedge clk)
        if (rst_n && BITMAP && state_q == SA_BM_COMMIT && bitmap_low)
            assert (bitmap_low_hit === bitmap_low_q[bitmap_target_q[6:0]])
                else $fatal(1, "Pipelined bitmap read lost a committed index");
`endif
`else
    assign bitmap_low_hit = bitmap_low_q[bitmap_target_q[6:0]];
`endif

    generate
        if (BITMAP) begin : g_bitmap
`ifdef HQC_BITMAP_LOW_QUERY_PIPE
            // Select the insert or repair row separately from the bit within it.
            wire [7:0] target_row = 8'd1 << bitmap_target_q[6:4];
            wire [7:0] repair_row = 8'd1 << fix_i_q[6:4];
            wire [15:0] target_bit = 16'd1 << bitmap_target_q[3:0];
            wire [15:0] repair_bit = 16'd1 << fix_i_q[3:0];
            wire low_insert = state_q == SA_BM_COMMIT && bitmap_low && !bitmap_hit;
            wire low_repair = state_q == SA_BM_COMMIT && !bitmap_support1_q && bitmap_hit;
            wire [127:0] low_set;
            for (genvar row = 0; row < 8; row++) begin : g_write_row
                assign low_set[row*16 +: 16] =
                    (target_bit & {16{target_row[row] && low_insert}}) |
                    (repair_bit & {16{repair_row[row] && low_repair}});
            end
`ifndef SYNTHESIS
            always @(posedge clk) if (rst_n && state_q == SA_BM_COMMIT)
                assert (low_set === ((bitmap_accept && bitmap_chosen < 128) ?
                                     (128'd1 << bitmap_chosen[6:0]) : 128'd0))
                    else $fatal(1, "Pipelined bitmap write changed the committed bit");
`endif
`elsif HQC_BITMAP_LOW_MASK
            // Decode both possible destinations independently of the BRAM hit.
            wire [127:0] target_mask = 128'd1 << bitmap_target_q[6:0];
            wire [127:0] repair_mask = 128'd1 << fix_i_q;
            wire low_insert = state_q == SA_BM_COMMIT && bitmap_low && !bitmap_hit;
            wire low_repair = state_q == SA_BM_COMMIT && !bitmap_support1_q && bitmap_hit;
            wire [127:0] low_set = (target_mask & {128{low_insert}}) |
                                   (repair_mask & {128{low_repair}});
`ifndef SYNTHESIS
            always @(posedge clk) if (rst_n && state_q == SA_BM_COMMIT)
                assert (low_set === ((bitmap_accept && bitmap_chosen < 128) ?
                                     (128'd1 << bitmap_chosen[6:0]) : 128'd0))
                    else $fatal(1,"Bitmap low mask changed the committed bit");
`endif
`endif
`ifdef HQC_DENSE_SUPPORT
            localparam int ROWS = (N + 127)/128;
            wire query = bitmap_query && bitmap_query_high;
            logic query_half_q, dense_low_q;
            wire [63:0] bank_data [0:1];
            wire [63:0] dense_half [0:1];
            assign bitmap_rdata = bank_data[query_half_q];
            assign dense_data = dense_low_q ? bitmap_low_q : {dense_half[1], dense_half[0]};
            always_ff @(posedge clk) begin
                dense_valid <= rst_n && dense_re;
                if (dense_re) dense_low_q <= dense_addr == 0;
                if (query) query_half_q <= bitmap_query_target[6];
`ifndef SYNTHESIS
                if (rst_n && dense_re)
                    assert ((state_q == SA_IDLE || state_q == SA_DONE || support1_flush_committed) &&
                            !start && dense_addr < ROWS)
                        else $fatal(1, "dense support read before sampler commit or outside bounds");
`endif
            end
            for (genvar b = 0; b < 2; b++) begin : g_half
                localparam bit HALF = b != 0;
                (* ram_style = "block" *) logic [63:0] words [0:ROWS-1];
                logic [63:0] rdata_q;
                logic row_valid_q;
                wire [8:0] dense_tag = {dense_addr, HALF};
                assign bank_data[b] = rdata_q;
                assign dense_half[b] = row_valid_q ? rdata_q : 64'd0;
`ifdef HQC_BITMAP_LOCAL_WRITE
                // A duplicate never writes a high row: Support1 discards it,
                // and Support2 repairs it to its seven-bit fix_i.
                wire local_we = state_q == SA_BM_COMMIT && !bitmap_low &&
                                bitmap_target_q[6] == HALF &&
                                !(bitmap_word_valid_q && rdata_q[bitmap_target_q[5:0]]);
                wire [63:0] local_word = (bitmap_word_valid_q ? rdata_q : 64'd0) |
                                         (64'd1 << bitmap_target_q[5:0]);
`ifndef SYNTHESIS
                always @(posedge clk) if (rst_n) begin
                    assert (local_we === (bitmap_high_write && bitmap_chosen[6] == HALF))
                        else $fatal(1,"Bitmap local write changed the bank enable");
                    if (local_we)
                        assert (query_half_q == HALF &&
                                bitmap_chosen == bitmap_target_q &&
                                local_word === ((bitmap_word_valid_q ? bitmap_rdata : 64'd0) |
                                               (64'd1 << bitmap_chosen[5:0])))
                            else $fatal(1,"Bitmap local write changed the address or data");
                end
`endif
`endif
                always_ff @(posedge clk) begin
                    if (dense_re || (query && bitmap_query_target[6] == HALF))
                        rdata_q <= words[dense_re ? dense_addr : bitmap_query_target[LOGN-1:7]];
                    if (dense_re)
                        row_valid_q <= dense_tag < BITMAP_WORDS && bitmap_valid_q[dense_tag];
`ifdef HQC_BITMAP_LOCAL_WRITE
                    if (local_we) words[bitmap_target_q[LOGN-1:7]] <= local_word;
`else
                    if (bitmap_high_write && bitmap_chosen[6] == HALF)
                        words[bitmap_chosen[LOGN-1:7]] <=
                            (bitmap_word_valid_q ? bitmap_rdata : 64'd0) |
                            (64'd1 << bitmap_chosen[5:0]);
`endif
                end
            end
`else
            (* ram_style = "block" *) logic [63:0] words [0:BITMAP_WORDS-1];
            logic [63:0] rdata_q;
            assign bitmap_rdata = rdata_q;
            // Only valid tags reset between supports; payload RAM has no reset.
            always_ff @(posedge clk) begin
                if (bitmap_query && bitmap_query_high)
                    rdata_q <= words[bitmap_query_target[LOGN-1:6]];
                if (bitmap_high_write)
                    words[bitmap_chosen[LOGN-1:6]] <=
                        (bitmap_word_valid_q ? rdata_q : 64'd0) |
                        (64'd1 << bitmap_chosen[5:0]);
            end
`endif
            always_ff @(posedge clk) begin
                if (!rst_n || (state_q == SA_IDLE && start)) begin
                    bitmap_valid_q <= '0;
                    bitmap_low_q <= '0;
                    bitmap_word_valid_q <= 1'b0;
                end else begin
                    if (bitmap_query)
                        bitmap_word_valid_q <= bitmap_valid_q[bitmap_query_target[LOGN-1:6]];
`ifdef HQC_BITMAP_LOW_QUERY_PIPE
                    bitmap_low_q <= bitmap_low_q | low_set;
`elsif HQC_BITMAP_LOW_MASK
                    bitmap_low_q <= bitmap_low_q | low_set;
`else
                    if (bitmap_accept && bitmap_chosen < 128)
                        bitmap_low_q[bitmap_chosen[6:0]] <= 1'b1;
`endif
                    if (bitmap_high_write)
                        bitmap_valid_q[bitmap_chosen[LOGN-1:6]] <= 1'b1;
                end
            end
        end else begin : g_no_bitmap
`ifdef HQC_DENSE_SUPPORT
            assign dense_data = '0;
            assign dense_valid = 1'b0;
`endif
            assign bitmap_rdata = '0;
            assign bitmap_valid_q = '0;
            assign bitmap_low_q = '0;
            assign bitmap_word_valid_q = 1'b0;
        end
    endgenerate

    function automatic logic [14:0] reduce_radix4_two(
        input logic [14:0] remainder,
        input logic [3:0] digits
    );
        logic [16:0] value;
        begin
            value = remainder;
            for (int digit_i = 1; digit_i >= 0; digit_i--) begin
                value = (value << 2) + digits[2*digit_i +: 2];
                if (value >= 3*N)
                    value = value - 3*N;
                else if (value >= 2*N)
                    value = value - 2*N;
                else if (value >= N)
                    value = value - N;
            end
            return value[14:0];
        end
    endfunction

    function automatic logic [47:0] times_nibble(
        input logic [47:0] value,
        input logic [3:0] nibble
    );
        case (nibble)
            4'd0:  times_nibble = '0;
            4'd1:  times_nibble = value;
            4'd2:  times_nibble = value << 1;
            4'd3:  times_nibble = (value << 1) + value;
            4'd4:  times_nibble = value << 2;
            4'd5:  times_nibble = (value << 2) + value;
            4'd6:  times_nibble = (value << 2) + (value << 1);
            4'd7:  times_nibble = (value << 3) - value;
            4'd8:  times_nibble = value << 3;
            4'd9:  times_nibble = (value << 3) + value;
            4'd10: times_nibble = (value << 3) + (value << 1);
            4'd11: times_nibble = (value << 3) + (value << 1) + value;
            4'd12: times_nibble = (value << 3) + (value << 2);
            4'd13: times_nibble = (value << 4) - (value << 1) - value;
            4'd14: times_nibble = (value << 4) - (value << 1);
            default: times_nibble = (value << 4) - value;
        endcase
    endfunction

    always_comb begin
        case (rand_byte_pos_q[2:0])
            3'd0: stream_byte = rand_word_q[7:0];
            3'd1: stream_byte = rand_word_q[15:8];
            3'd2: stream_byte = rand_word_q[23:16];
            3'd3: stream_byte = rand_word_q[31:24];
            3'd4: stream_byte = rand_word_q[39:32];
            3'd5: stream_byte = rand_word_q[47:40];
            3'd6: stream_byte = rand_word_q[55:48];
            default: stream_byte = rand_word_q[63:56];
        endcase

        reduce_digits = candidate_q[23:20];
        reduce_next = reduce_radix4_two(reduce_rem_q, reduce_digits);
`ifdef HQC51_S1_WORD_ASSEMBLY
        // Consume only the bytes needed by this candidate; retain any
        // partial prefix across the boundary between two SHAKE words.
        // An empty buffer can use the incoming low bytes on its load edge.
        candidate_chunk = (S1_DIRECT_WORD && !rand_word_valid_q) ? rand_data[23:0] :
                          24'(rand_word_q >> (8 * s1_byte_pos[2:0]));
        bytes_take = 2'd3 - candidate_byte_q;
        if (s1_byte_pos == 4'd7) bytes_take = 2'd1;
        else if (s1_byte_pos == 4'd6 && bytes_take == 2'd3) bytes_take = 2'd2;
        case (candidate_byte_q)
            2'd0: completed_candidate = candidate_chunk;
            2'd1: completed_candidate = {candidate_chunk[15:0],candidate_q[7:0]};
            default: completed_candidate = {candidate_chunk[7:0],candidate_q[15:0]};
        endcase
`else
        bytes_take = 2'd1;
        completed_candidate = {stream_byte, candidate_q[15:0]};
`endif
        bytes_next_pos = s1_byte_pos + {2'b0,bytes_take};
        candidate_complete = candidate_byte_q + bytes_take == 2'd3;

        selected_u32 = (rand_byte_pos_q == 0) ?
                       rand_word_q[31:0] : rand_word_q[63:32];
        mul_term = times_nibble(mul_mcand_q, mul_factor_q[3:0]);
        mul_sum = mul_acc_q + mul_term;
        mul_final_sum = mul_acc_q + (mul_mcand_q << 2);

        need_random = s1_assembly_slot || (!SUPPORT1_ONLY && state_q == SA_S2_GET);
        rand_ready = need_random && !rand_word_valid_q && !rand_last_word_q;
    end

    always_comb begin
        compare_duplicate = 1'b0;
        for (int lane = 0; lane < SCAN_LANES; lane++) begin
            if (state_q == SA_S1_SCAN && scan_base_q + lane < accepted_count_q &&
                scan_rdata[lane] == reduced_candidate_q)
                compare_duplicate = 1'b1;
            if (state_q == SA_S2_FIX_SCAN && !first_fix_scan_q &&
                scan_base_q + lane < weight_q &&
                scan_rdata[lane] == fix_target_q)
                compare_duplicate = 1'b1;
            if (state_q == SA_S2_FIX_SCAN && first_fix_scan_q && lane > 0 &&
                scan_base_q + lane - 1 < weight_q &&
                scan_rdata[lane] == scan_rdata[0])
                compare_duplicate = 1'b1;
        end

        sample_we = 1'b0;
        sample_waddr = '0;
        sample_wdata = '0;
        if (BITMAP && bitmap_accept) begin
            sample_we = 1'b1;
            sample_waddr = bitmap_support1_q ? accepted_count_q : fix_i_q;
            sample_wdata = bitmap_chosen;
        end else if (state_q == SA_S1_SCAN && scan_decision_valid_q &&
            scan_stop_q && !scan_duplicate_q) begin
            sample_we = 1'b1;
            sample_waddr = accepted_count_q;
            sample_wdata = reduced_candidate_q;
        end else if (!SUPPORT1_ONLY && state_q == SA_S2_MUL &&
                     (RANGE_PIPELINE ? range_valid : mul_step_q == 4'd3)) begin
            sample_we = 1'b1;
            sample_waddr = accepted_count_q;
            sample_wdata = RANGE_PIPELINE ? range_candidate :
                           accepted_count_q + mul_final_sum[47:32];
        end else if (state_q == SA_S2_FIX_SCAN && scan_decision_valid_q &&
                     scan_stop_q && scan_duplicate_q) begin
            sample_we = 1'b1;
            sample_waddr = fix_i_q;
            sample_wdata = fix_i_q;
        end

        scan_re = 1'b0;
        for (int lane = 0; lane < SCAN_LANES; lane++)
            scan_raddr[lane] = '0;
        if (!busy && idx_re != 0) begin
            scan_re = 1'b1;
            for (int lane = 0; lane < 4 && lane < SCAN_LANES; lane++)
                scan_raddr[lane] = idx_raddr_flat[lane*7 +: 7];
        end else if (BITMAP_LOOKAHEAD && state_q == SA_BM_COMMIT &&
                     !bitmap_support1_q && fix_i_q != 0) begin
            // Commit i while reading the untouched raw index at i-1.
            scan_re = 1'b1;
            scan_raddr[0] = fix_i_q - 1'b1;
        end else if (BITMAP && state_q == SA_S2_FIX_PRIME) begin
            scan_re = 1'b1;
            scan_raddr[0] = fix_i_q;
        end else if (!BITMAP && state_q == SA_S2_FIX_PRIME) begin
            scan_re = 1'b1;
            scan_raddr[0] = fix_i_q;
            for (int lane = 1; lane < SCAN_LANES; lane++)
                scan_raddr[lane] = fix_i_q + lane;
        end else if (!BITMAP && (state_q == SA_S1_SCAN_PRIME || state_q == SA_S1_SCAN)) begin
            scan_re = 1'b1;
            for (int lane = 0; lane < SCAN_LANES; lane++)
                scan_raddr[lane] = (state_q == SA_S1_SCAN_PRIME) ?
                    lane : scan_base_q + SCAN_LANES + lane;
        end else if (!BITMAP && state_q == SA_S2_FIX_SCAN) begin
            scan_re = 1'b1;
            for (int lane = 0; lane < SCAN_LANES; lane++)
                scan_raddr[lane] = scan_base_q +
                    (first_fix_scan_q ? (SCAN_LANES-1) : SCAN_LANES) + lane;
        end
    end

    generate
        for (genvar lane = 0; lane < SCAN_LANES; lane++) begin : g_scan_read_banks
            hqc_sampler_idx_ram #(.DATA_W(LOGN)) u_mem (
                .clk,
                .we(mem_we_q),
                .waddr(mem_waddr_q),
                .wdata(mem_wdata_q),
                .re(scan_re),
                .raddr(scan_raddr[lane]),
                .rdata(scan_rdata[lane])
            );
        end
    endgenerate

    if (SINGLE_INDEX_SCAN) begin : g_single_scan
        assign idx_rdata_flat = {{3*LOGN{1'b0}},scan_rdata[0]};
`ifndef SYNTHESIS
        initial begin
            assert (BITMAP) else $fatal(1, "Single index scan requires bitmap sampling");
            $display("SINGLE SAMPLER INDEX SCAN ACTIVE");
        end
        always @(posedge clk) if (rst_n)
            assert (idx_re[3:1] == 0) else $fatal(1, "Removed sampler index lane requested");
`endif
    end else begin : g_scan_outputs
        always_comb for (int lane = 0; lane < 4; lane++)
            idx_rdata_flat[lane*LOGN +: LOGN] = scan_rdata[lane];
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            idx_rvalid <= '0;
            mem_we_q <= 1'b0;
        end else begin
            idx_rvalid <= idx_re & {4{!busy}} & (SINGLE_INDEX_SCAN ? 4'b0001 : 4'b1111);
            mem_we_q <= sample_we;
        end
    end

    always_ff @(posedge clk) begin
        if (sample_we) begin
            mem_waddr_q <= sample_waddr;
            mem_wdata_q <= sample_wdata;
        end
        if (state_q == SA_S2_FIX_SCAN && first_fix_scan_q)
            fix_target_q <= scan_rdata[0];
    end

    assign done = (state_q == SA_DONE);
    assign busy = (state_q != SA_IDLE) && (state_q != SA_DONE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q <= SA_IDLE;
            weight_q <= '0;
            accepted_count_q <= '0;
            rand_word_q <= '0;
            rand_byte_pos_q <= '0;
            rand_word_valid_q <= 1'b0;
            rand_last_word_q <= 1'b0;
            rand_bytes_used <= '0;
            candidate_q <= '0;
            candidate_byte_q <= '0;
`ifdef HQC51_S1_FIXED_SERVICE
            s1_threshold_reject_q <= 1'b0;
`endif
            reduce_rem_q <= '0;
            reduce_group_q <= '0;
            reduced_candidate_q <= '0;
            mul_acc_q <= '0;
            mul_mcand_q <= '0;
            mul_factor_q <= '0;
            mul_step_q <= '0;
            fix_i_q <= '0;
            first_fix_scan_q <= 1'b0;
            scan_decision_valid_q <= 1'b0;
            scan_duplicate_q <= 1'b0;
            scan_stop_q <= 1'b0;
            scan_base_q <= '0;
            bitmap_support1_mode_q <= 1'b0;
            bitmap_target_q <= '0;
        end else begin
            if (rand_fire) begin
                rand_word_q <= rand_data;
                rand_byte_pos_q <= '0;
                rand_word_valid_q <= 1'b1;
                rand_last_word_q <= rand_last;
            end

            unique case (state_q)
                SA_IDLE: if (start) begin
                    bitmap_support1_mode_q <= (stype == S_SUPPORT1);
                    weight_q <= weight;
                    accepted_count_q <= '0;
                    rand_word_valid_q <= 1'b0;
                    rand_last_word_q <= 1'b0;
                    rand_bytes_used <= '0;
                    candidate_byte_q <= '0;
                    state_q <= (SUPPORT1_ONLY || stype == S_SUPPORT1) ? SA_S1_GET : SA_S2_GET;
                end

                SA_S1_GET, SA_BM_COMMIT: begin
                    if (state_q == SA_BM_COMMIT) begin
                        if (bitmap_support1_q) begin
                            if (s1_last_commit) state_q <= SA_FLUSH;
                            else begin
                                if (bitmap_accept) accepted_count_q <= accepted_count_q + 1'b1;
                                state_q <= SA_S1_GET;
                            end
                        end else if (fix_i_q == 0) state_q <= SA_FLUSH;
                        else begin
                            fix_i_q <= fix_i_q - 1'b1;
                            state_q <= BITMAP_LOOKAHEAD ? SA_BM_INDEX_WAIT : SA_S2_FIX_PRIME;
                        end
                    end
                    if (s1_assembly_fire) begin
                        rand_bytes_used <= rand_bytes_used + 16'(bytes_take);
                        if (bytes_next_pos == 4'd8) begin
                            rand_byte_pos_q <= '0;
                            rand_word_valid_q <= 1'b0;
                        end else begin
                            rand_byte_pos_q <= bytes_next_pos;
                        end
`ifdef HQC51_S1_WORD_ASSEMBLY
                        candidate_q <= completed_candidate;
`else
                        case (candidate_byte_q)
                            2'd0: candidate_q[7:0] <= stream_byte;
                            2'd1: candidate_q[15:8] <= stream_byte;
                            default: candidate_q[23:16] <= stream_byte;
                        endcase
`endif
                        if (candidate_complete) begin
                            candidate_q <= completed_candidate;
                            candidate_byte_q <= '0;
`ifdef HQC51_S1_FIXED_SERVICE
                            s1_threshold_reject_q <= completed_candidate >= REJECTION_LIMIT;
`else
                            if (completed_candidate < REJECTION_LIMIT) begin
`endif
`ifdef HQC51_S1_FOLD_REDUCE
                                reduce_group_q <= S1_EARLY_FOLD ? 3'd5 : 3'd4;
`elsif HQC_S1_PRIME_RESIDUE
                                if (N > 4095) begin
                                    // The first three radix-16 digits never
                                    // reach N, so load their remainder directly.
                                    reduce_rem_q <= 15'(completed_candidate[23:12]);
                                    candidate_q <= {completed_candidate[11:0], 12'd0};
                                    reduce_group_q <= 3'd3;
                                end else begin
                                    reduce_rem_q <= '0;
                                    reduce_group_q <= '0;
                                end
`else
                                reduce_rem_q <= '0;
                                reduce_group_q <= '0;
`endif
                                state_q <= SA_S1_REDUCE;
`ifndef HQC51_S1_FIXED_SERVICE
                            end
`endif
                        end else candidate_byte_q <= candidate_byte_q + bytes_take;
                    end
                end

                SA_S1_REDUCE: begin
`ifndef HQC51_S1_FOLD_REDUCE
                    reduce_rem_q <= reduce_next;
                    candidate_q <= candidate_q << 4;
`endif
                    if (reduce_group_q == 3'd5) begin
                        reduced_candidate_q <= reduce_result;
                        scan_base_q <= '0;
                        if (BITMAP) begin
                            // Rejected words take the same service, but only
                            // query dummy position zero and never commit.
                            bitmap_target_q <= s1_query_addr;
                            state_q <= S1_QUERY_FOLD ? SA_BM_COMMIT : SA_BM_QUERY;
                        end else state_q <= SA_S1_SCAN_PRIME;
                    end else begin
                        reduce_group_q <= reduce_group_q + 1'b1;
                    end
                end

                SA_S1_SCAN_PRIME: begin
                    scan_base_q <= '0;
                    scan_decision_valid_q <= 1'b0;
                    state_q <= SA_S1_SCAN;
                end

                SA_S1_SCAN: begin
                    scan_decision_valid_q <= 1'b1;
                    scan_duplicate_q <= compare_duplicate;
                    scan_stop_q <= compare_duplicate ||
                                   (scan_base_q + SCAN_LANES >= accepted_count_q);
                    scan_base_q <= scan_base_q + SCAN_LANES;
                    if (scan_decision_valid_q && scan_stop_q) begin
                        scan_decision_valid_q <= 1'b0;
                        if (scan_duplicate_q) begin
                            state_q <= SA_S1_GET;
                        end else if (accepted_count_q == weight_q-1'b1) begin
                            state_q <= SA_FLUSH;
                        end else begin
                            accepted_count_q <= accepted_count_q + 1'b1;
                            state_q <= SA_S1_GET;
                        end
                    end
                end

                SA_S1_COMMIT: begin
                    state_q <= SA_S1_GET;
                end

                SA_S2_GET: begin
                    if (!rand_word_valid_q && rand_fire) begin
                        mul_acc_q <= '0;
                        mul_mcand_q <= {16'd0, rand_data[31:0]};
                        mul_factor_q <= N16 - accepted_count_q;
                        mul_step_q <= '0;
                        rand_bytes_used <= rand_bytes_used + 4;
                        rand_word_q <= rand_data;
                        rand_byte_pos_q <= 4'd4;
                        rand_word_valid_q <= 1'b1;
                        state_q <= SA_S2_MUL;
                    end else if (rand_word_valid_q) begin
                        mul_acc_q <= '0;
                        mul_mcand_q <= {16'd0, selected_u32};
                        mul_factor_q <= N16 - accepted_count_q;
                        mul_step_q <= '0;
                        rand_bytes_used <= rand_bytes_used + 4;
                        if (rand_byte_pos_q == 0) begin
                            rand_byte_pos_q <= 4'd4;
                        end else begin
                            rand_byte_pos_q <= '0;
                            rand_word_valid_q <= 1'b0;
                        end
                        state_q <= SA_S2_MUL;
                    end
                end

                SA_S2_MUL: begin
                    mul_acc_q <= mul_sum;
                    mul_mcand_q <= mul_mcand_q << 4;
                    mul_factor_q <= mul_factor_q >> 4;
                    if (RANGE_PIPELINE ? range_valid : mul_step_q == 4'd3) begin
                        if (accepted_count_q == weight_q-1'b1) begin
                            if (BITMAP) begin
                                fix_i_q <= weight_q - 1'b1;
                                // Drain the registered index write before reading it.
                                state_q <= SA_S2_COMMIT;
                            end else if (weight_q <= 1) begin
                                state_q <= SA_FLUSH;
                            end else begin
                                fix_i_q <= weight_q - 2;
                                state_q <= SA_S2_FIX_PRIME;
                            end
                        end else begin
                            accepted_count_q <= accepted_count_q + 1'b1;
                            state_q <= SA_S2_GET;
                        end
                    end else begin
                        mul_step_q <= mul_step_q + 1'b1;
                    end
                end

                SA_S2_FIX_PRIME: begin
                    scan_base_q <= fix_i_q + 1'b1;
                    first_fix_scan_q <= 1'b1;
                    scan_decision_valid_q <= 1'b0;
                    state_q <= BITMAP ? SA_BM_INDEX_WAIT : SA_S2_FIX_SCAN;
                end

                SA_S2_FIX_SCAN: begin
                    scan_decision_valid_q <= 1'b1;
                    scan_duplicate_q <= compare_duplicate;
                    scan_stop_q <= compare_duplicate ||
                                   (first_fix_scan_q &&
                                    scan_base_q + SCAN_LANES - 1 >= weight_q) ||
                                   (!first_fix_scan_q &&
                                    scan_base_q + SCAN_LANES >= weight_q);
                    scan_base_q <= scan_base_q +
                                   (first_fix_scan_q ? (SCAN_LANES-1) : SCAN_LANES);
                    first_fix_scan_q <= 1'b0;
                    if (scan_decision_valid_q && scan_stop_q) begin
                        scan_decision_valid_q <= 1'b0;
                        if (fix_i_q == 0) begin
                            state_q <= SA_FLUSH;
                        end else begin
                            fix_i_q <= fix_i_q - 1'b1;
                            state_q <= SA_S2_FIX_PRIME;
                        end
                    end
                end

                SA_S2_COMMIT: begin
                    state_q <= SA_S2_FIX_PRIME;
                end

                SA_BM_INDEX_WAIT: begin
                    bitmap_target_q <= scan_rdata[0];
                    state_q <= BITMAP_LOOKAHEAD ? SA_BM_COMMIT : SA_BM_QUERY;
                end
                SA_BM_QUERY: state_q <= SA_BM_COMMIT;

                SA_FLUSH: state_q <= SA_DONE;
                SA_DONE: state_q <= SA_IDLE;
                default: state_q <= SA_IDLE;
            endcase
        end
    end
endmodule
