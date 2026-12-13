`timescale 1ns/1ps

module tb_sparse_mul_b128_l8 #(
    parameter bit WINDOW_MODE = 0,
    parameter bit BRAM_ACCUM = 0,
    parameter int READ_AHEAD = 0,
    parameter bit SDP_OPERAND = 0,
    parameter int RANDOM_CASES = 100,
    parameter bit ALL_WEIGHTS = 0,
    parameter bit SEAM_SWEEP = 0
);
    localparam int N = 17669;
    localparam int WORDS = 139;
    localparam int LOGN = 15;
    localparam int MAX_W = 76;
    localparam int BANKS = 8;
    localparam int MAX_CYCLES = WINDOW_MODE ? 1800 : 1700;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    always #4 clk = ~clk;
    logic clk_fast = 0;
    always #2 clk_fast = ~clk_fast;
    bit phase_started;
    always @(posedge rst_n) begin
        @(posedge clk);
        #1 phase_started = 1;
    end
    always @(negedge rst_n) phase_started = 0;
    logic operand_we = 0;
    logic [7:0] operand_waddr = '0;
    logic [127:0] operand_wdata = '0;

    logic [127:0] src_mem [0:WORDS-1];
    logic [127:0] result_mem [0:WORDS-1];
    logic [127:0] expected [0:WORDS-1];
    logic [LOGN-1:0] idx_mem [0:MAX_W-1];

    logic [BANKS-1:0] bank_re;
    logic [5:0] bank_row [0:BANKS-1];
    logic [127:0] bank_rdata [0:BANKS-1];
    logic [BANKS-1:0] bank_rvalid;

    logic [3:0] idx_wr_valid = '0;
    logic [6:0] idx_wr_addr [0:3];
    logic [LOGN-1:0] idx_wr_data [0:3];
    logic idx_group_re;
    logic [3:0] idx_group;
    wire [LOGN-1:0] idx_group_data [0:BANKS-1];
    logic [BANKS-1:0] idx_group_valid;

    logic start = 1'b0;
    logic [6:0] weight = '0;
    logic result_we;
    logic [7:0] result_waddr;
    logic [127:0] result_wdata;
    logic busy, done;

    int failures = 0;
    int tests_run = 0;
    int random_seed = 32'h1288_2026;
    int random_junk;
    integer case_file;
    int maximum_phase_offset = 0;
    int maximum_live_slots [0:BANKS-1];

    generate
        if (WINDOW_MODE && !BRAM_ACCUM) begin : g_window_metrics
            for (genvar bank = 0; bank < BANKS; bank++) begin : g_bank
                always @(posedge clk) begin
                    if (rst_n) begin
                        if (u_dut.contribution_valid[bank] &&
                            int'(u_dut.window_cycle_q) -
                            int'(u_dut.contribution_addr[bank]) > maximum_phase_offset)
                            maximum_phase_offset = int'(u_dut.window_cycle_q) -
                                                   int'(u_dut.contribution_addr[bank]);
                        if ($countones(u_dut.g_window.g_bank[bank].valid_q) >
                            maximum_live_slots[bank])
                            maximum_live_slots[bank] =
                                $countones(u_dut.g_window.g_bank[bank].valid_q);
                    end
                end
            end
        end
    endgenerate

    function automatic logic [127:0] reference_funnel(
        input logic [127:0] low_word,
        input logic [127:0] high_word,
        input logic [6:0] shift
    );
        if (shift == 0)
            reference_funnel = low_word;
        else
            reference_funnel = (low_word >> shift) ^
                               (high_word << (128-shift));
    endfunction

    function automatic logic [127:0] concatenated_funnel(
        input logic [127:0] low_word,
        input logic [127:0] high_word,
        input logic [6:0] shift
    );
        logic [255:0] joined_words;
        begin
            joined_words = {high_word, low_word};
            concatenated_funnel = joined_words >> shift;
        end
    endfunction

    task automatic check_funnel_equivalence;
        logic [127:0] low_word;
        logic [127:0] high_word;
        begin
            for (int sample = 0; sample < 100; sample++) begin
                low_word = {
                    32'h9e37_79b9 ^ sample,
                    32'h7f4a_7c15 + sample*32'h0001_0201,
                    32'hd1b5_4a32 ^ (sample*32'h0101_0001),
                    32'h94d0_49bb + sample*32'h0010_0011
                };
                high_word = {
                    32'h3c6e_f372 + sample*32'h0000_1001,
                    32'ha54f_f53a ^ (sample*32'h0010_0101),
                    32'h510e_527f + sample*32'h0100_0001,
                    32'h1f83_d9ab ^ sample
                };
                for (int shift = 0; shift < 128; shift++) begin
                    if (reference_funnel(low_word, high_word, shift[6:0]) !==
                        concatenated_funnel(low_word, high_word,
                                            shift[6:0]))
                        $fatal(1,
                               "funnel mismatch sample=%0d shift=%0d low=%032h high=%032h",
                               sample, shift, low_word, high_word);
                end
            end
            $display("FUNNEL EQUIVALENCE: PASSED");
        end
    endtask

    hqc_mul_idx_store8 u_indices (
        .clk,
        .rst(!rst_n),
        .wr_valid(idx_wr_valid),
        .wr_addr(idx_wr_addr),
        .wr_data(idx_wr_data),
        .rd_en(idx_group_re),
        .rd_group(idx_group),
        .rd_data(idx_group_data),
        .rd_valid(idx_group_valid)
    );

    hqc_sparse_mul_b128_l8 #(.WINDOW_MODE(WINDOW_MODE), .BRAM_ACCUM(BRAM_ACCUM),
                             .READ_AHEAD(READ_AHEAD)) u_dut (
        .clk,
        .rst_n,
`ifdef HQC_FOLD4_FUNNEL
        .clk_fast, .rst_fast(!rst_n || !phase_started),
`endif
        .start,
        .weight,
        .idx_re(idx_group_re),
        .idx_group,
        .idx_rdata(idx_group_data),
        .idx_rvalid(idx_group_valid),
        .src_re(bank_re),
        .src_row(bank_row),
        .src_rdata(bank_rdata),
        .src_rvalid(bank_rvalid),
        .result_we,
        .result_waddr,
        .result_wdata,
        .product_re(1'b0), .product_raddr(8'd0),
        .product_we(1'b0), .product_waddr(8'd0), .product_wdata(128'd0),
        .product_rdata(), .product_rvalid(),
        .busy,
        .done
    );

    logic [BANKS-1:0] raw_valid;
    logic [127:0] raw_data [0:BANKS-1];
    if (SDP_OPERAND) begin : g_sdp
        hqc_l8_sdp_operand #(.FAST_STAGE(READ_AHEAD == 2)) u_operand (
            .clk, .clk_fast, .rst(!rst_n), .rst_fast(!rst_n || !phase_started),
            .mul_re(bank_re), .mul_row(bank_row),
            .mul_valid(bank_rvalid), .mul_data(bank_rdata),
            .we(operand_we), .write_addr(operand_waddr), .write_data(operand_wdata)
        );
    end else if (READ_AHEAD) begin : g_delay
        logic [BANKS-1:0] valid_pipe [0:READ_AHEAD];
        logic [127:0] data_pipe [0:READ_AHEAD][0:BANKS-1];
        assign valid_pipe[0] = raw_valid;
        assign data_pipe[0] = raw_data;
        for (genvar d = 1; d <= READ_AHEAD; d++) begin : g_stage
            always_ff @(posedge clk) begin
                valid_pipe[d] <= rst_n ? valid_pipe[d-1] : '0;
                for (int b = 0; b < BANKS; b++)
                    if (valid_pipe[d-1][b]) data_pipe[d][b] <= data_pipe[d-1][b];
            end
        end
        assign bank_rvalid = valid_pipe[READ_AHEAD];
        assign bank_rdata = data_pipe[READ_AHEAD];
    end else begin : g_direct
        assign bank_rvalid = raw_valid;
        assign bank_rdata = raw_data;
    end

    task automatic load_operand;
        if (SDP_OPERAND) begin
            for (int i = 0; i < WORDS; i++) begin
                @(negedge clk);
                operand_we = 1;
                operand_waddr = 8'(i);
                operand_wdata = src_mem[i];
            end
            @(negedge clk);
            operand_we = 0;
        end
    endtask

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            raw_valid <= '0;
        end else begin
            raw_valid <= bank_re;
            for (int bank = 0; bank < BANKS; bank++) begin
                int word_addr;
                word_addr = 8*bank_row[bank] + bank;
                if (bank_re[bank]) begin
                    if (word_addr >= WORDS)
                        $fatal(1,
                               "canonical request bank=%0d row=%0d word=%0d",
                               bank, bank_row[bank], word_addr);
                    raw_data[bank] <= src_mem[word_addr];
                end
            end
        end
        if (result_we) begin
            if (result_waddr >= WORDS)
                $fatal(1, "result write address %0d is out of range", result_waddr);
            result_mem[result_waddr] <= result_wdata;
        end
    end

    task automatic clear_case;
        begin
            for (int word_idx = 0; word_idx < WORDS; word_idx++) begin
                src_mem[word_idx] = '0;
                result_mem[word_idx] = {4{32'hdead_beef}};
                expected[word_idx] = '0;
            end
        end
    endtask

    task automatic set_pattern(input int pattern);
        begin
            case (pattern)
                0: ;
                1: src_mem[0][0] = 1'b1;
                2: begin
                    for (int word_idx = 0; word_idx < WORDS-1; word_idx++)
                        src_mem[word_idx] = '1;
                    src_mem[WORDS-1] = 128'h1f;
                end
                3: begin
                    for (int word_idx = 0; word_idx < WORDS-1; word_idx++)
                        src_mem[word_idx] = word_idx[0] ?
                            128'haaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa :
                            128'h55555555555555555555555555555555;
                    src_mem[WORDS-1] = 128'h0a;
                end
                default: begin
                    for (int word_idx = 0; word_idx < WORDS; word_idx++)
                        src_mem[word_idx] = {$urandom, $urandom,
                                             $urandom, $urandom};
                    src_mem[WORDS-1][127:5] = '0;
                end
            endcase
        end
    endtask

    task automatic set_indices(
        input int test_weight,
        input int boundary_sel,
        input bit force_same_residue
    );
        int candidate;
        bit unique_candidate;
        begin
            for (int k = 0; k < MAX_W; k++)
                idx_mem[k] = ((k*239 + 17) % N);

            if (force_same_residue) begin
                for (int k = 0; k < test_weight; k++) begin
                    int base_word;
                    int fine;
                    int bit_pos;
                    base_word = 2 + 8*(k % 17);
                    fine = k / 17;
                    bit_pos = base_word*128 + fine;
                    idx_mem[k] = N - bit_pos;
                end
            end else if (test_weight == 1) begin
                case (boundary_sel)
                    0: idx_mem[0] = 0;
                    1: idx_mem[0] = 1;
                    2: idx_mem[0] = 127;
                    3: idx_mem[0] = 128;
                    default: idx_mem[0] = N-1;
                endcase
            end else begin
                idx_mem[0] = 0;
                idx_mem[1] = 1;
                idx_mem[2] = 127;
                idx_mem[3] = 128;
                idx_mem[4] = N-1;
                for (int k = 5; k < test_weight; k++) begin
                    do begin
                        candidate = $urandom % N;
                        unique_candidate = 1'b1;
                        for (int prior = 0; prior < k; prior++)
                            if (candidate == idx_mem[prior])
                                unique_candidate = 1'b0;
                    end while (!unique_candidate);
                    idx_mem[k] = candidate;
                end
            end
        end
    endtask

    task automatic load_indices(input int test_weight);
        begin
            for (int base = 0; base < test_weight; base += 4) begin
                @(negedge clk);
                idx_wr_valid = '0;
                for (int lane = 0; lane < 4; lane++) begin
                    idx_wr_addr[lane] = base + lane;
                    idx_wr_data[lane] = idx_mem[base + lane];
                    if (base + lane < test_weight)
                        idx_wr_valid[lane] = 1'b1;
                end
                @(negedge clk);
                idx_wr_valid = '0;
            end
        end
    endtask

    task automatic build_expected(input int test_weight);
        int result_bit;
        begin
            for (int k = 0; k < test_weight; k++) begin
                for (int source_bit = 0; source_bit < N; source_bit++) begin
                    if (src_mem[source_bit >> 7][source_bit & 127]) begin
                        result_bit = source_bit + idx_mem[k];
                        if (result_bit >= N) result_bit = result_bit - N;
                        expected[result_bit >> 7][result_bit & 127] =
                            ~expected[result_bit >> 7][result_bit & 127];
                    end
                end
            end
        end
    endtask

    task automatic write_case_file(input int test_weight);
        begin
            $fwrite(case_file, "%0d\n", test_weight);
            for (int k = 0; k < test_weight; k++)
                $fwrite(case_file, "%04x ", idx_mem[k]);
            $fwrite(case_file, "\n");
            for (int half = 0; half < 277; half++) begin
                if (half[0])
                    $fwrite(case_file, "%016x ", src_mem[half/2][127:64]);
                else
                    $fwrite(case_file, "%016x ", src_mem[half/2][63:0]);
            end
            $fwrite(case_file, "\n");
            for (int half = 0; half < 277; half++) begin
                if (half[0])
                    $fwrite(case_file, "%016x ", result_mem[half/2][127:64]);
                else
                    $fwrite(case_file, "%016x ", result_mem[half/2][63:0]);
            end
            $fwrite(case_file, "\n");
        end
    endtask

    task automatic run_case(
        input int test_weight,
        input int pattern,
        input int boundary_sel,
        input bit force_same_residue,
        input string label,
        input int origin = -1
    );
        int cycles;
        begin
            clear_case();
            set_pattern(pattern);
            set_indices(test_weight, boundary_sel, force_same_residue);
            if (origin >= 0)
                idx_mem[0] = (N - origin) % N;
            build_expected(test_weight);
            load_operand();
            load_indices(test_weight);
            @(negedge clk);
            weight = test_weight;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            weight = '0;

            cycles = 0;
            while (!done && cycles < MAX_CYCLES) begin
                @(posedge clk);
                cycles++;
            end
            if (!done) begin
                $error("%s exceeded %0d cycles", label, MAX_CYCLES);
                failures++;
            end else begin
                if (WINDOW_MODE && !BRAM_ACCUM &&
                    cycles != 4 + ((test_weight + 7) / 8) * (158 + int'(READ_AHEAD))
`ifdef HQC_L8_EARLY_GROUP
                              - (((test_weight + 7) / 8) - 1) * 7
`endif
                    )
                    $fatal(1, "%s changed the fixed per-group service time: %0d", label, cycles);
                for (int word_idx = 0; word_idx < WORDS; word_idx++) begin
                    if (result_mem[word_idx] !== expected[word_idx]) begin
                        $error("%s word %0d mismatch: got %032h expected %032h",
                               label, word_idx, result_mem[word_idx],
                               expected[word_idx]);
                        failures++;
                    end
                end
                $display("CASE PASS %-30s weight=%0d cycles=%0d",
                         label, test_weight, cycles);
            end
            write_case_file(test_weight);
            tests_run++;
            @(negedge clk);
        end
    endtask

    task automatic abort_and_reset(input int delay_cycles);
        begin
            clear_case();
            set_pattern(4);
            set_indices(75, 0, 0);
            load_operand();
            load_indices(75);
            @(negedge clk); weight = 75; start = 1;
            @(negedge clk); start = 0;
            repeat (delay_cycles) @(negedge clk);
            rst_n = 0;
            repeat (3) @(negedge clk);
            rst_n = 1; weight = 0;
            repeat (3) @(negedge clk);
            if (busy || done) $fatal(1, "reset did not return multiplier to idle");
            $display("ABORT/RESET PASS delay=%0d", delay_cycles);
        end
    endtask

    initial begin
        for (int bank = 0; bank < BANKS; bank++)
            maximum_live_slots[bank] = 0;
        for (int lane = 0; lane < 4; lane++) begin
            idx_wr_addr[lane] = '0;
            idx_wr_data[lane] = '0;
        end
        random_junk = $urandom(random_seed);
        check_funnel_equivalence();
        case_file = $fopen("sparse_mul_b128_l8_cases.txt", "w");
        if (case_file == 0) $fatal(1, "cannot create C-check case file");
        repeat (4) @(negedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        abort_and_reset(1);
        run_case(1, 0, 0, 0, "zero-shift-zero");
        abort_and_reset(12);
        abort_and_reset(90);
        for (int i = 0; i < 5; i++)
            run_case(1, 1, i, 0, $sformatf("single-boundary-%0d", i));
        run_case(1, 2, 4, 0, "all-one-weight-1");
        run_case(1, 3, 2, 0, "alternating-weight-1");
        run_case(5, 2, 0, 0, "partial-weight-5");
        run_case(9, 3, 0, 0, "partial-weight-9");
        run_case(66, 0, 0, 0, "zero-weight-66");
        run_case(66, 1, 0, 0, "single-bit-weight-66");
        run_case(66, 2, 0, 0, "all-one-weight-66");
        run_case(66, 3, 0, 0, "alternating-weight-66");
        run_case(75, 0, 0, 0, "zero-weight-75");
        run_case(67, 3, 0, 0, "alternating-weight-67");
        run_case(76, 2, 0, 1, "all-one-weight-76");
        run_case(75, 1, 0, 0, "single-bit-weight-75");
        run_case(75, 2, 0, 0, "all-one-weight-75");
        run_case(75, 3, 0, 0, "alternating-weight-75");
        run_case(66, 4, 0, 1, "same-bank-residue-weight-66");
        run_case(75, 4, 0, 1, "same-bank-residue-weight-75");

        if (ALL_WEIGHTS)
            for (int w = 1; w <= MAX_W; w++)
                run_case(w, 4, 0, w % 2, $sformatf("all-weights-%0d", w));

        for (int i = 0; i < RANDOM_CASES; i++) begin
            case (i % 3)
                0: run_case(1, 4, i % 5, 0, $sformatf("random-%03d", i));
                1: run_case(66, 4, 0, 0, $sformatf("random-%03d", i));
                2: run_case(75, 4, 0, 0, $sformatf("random-%03d", i));
            endcase
        end
        if (SEAM_SWEEP)
            for (int origin = (WORDS-2)*128; origin < N; origin++)
                run_case(1, 4, 0, 0, $sformatf("seam-origin-%0d", origin), origin);

        $fclose(case_file);
        if (failures == 0 && tests_run == RANDOM_CASES + 22 + (ALL_WEIGHTS ? MAX_W : 0) +
                                          (SEAM_SWEEP ? N - (WORDS-2)*128 : 0)) begin
            if (WINDOW_MODE && !BRAM_ACCUM) begin
                $display("WINDOW MAX PHASE OFFSET: %0d", maximum_phase_offset);
                for (int bank = 0; bank < BANKS; bank++)
                    $display("WINDOW MAX LIVE bank=%0d slots=%0d", bank,
                             maximum_live_slots[bank]);
            end
            $display("SPARSE MUL B128 L8 TEST: PASSED (%0d cases)", tests_run);
            $finish;
        end
        $fatal(1, "SPARSE MUL B128 L8 TEST: FAILED tests=%0d failures=%0d",
               tests_run, failures);
    end

    initial begin
        #200000000;
        $fatal(1, "SPARSE MUL B128 L8 TEST: TIMEOUT");
    end
endmodule
