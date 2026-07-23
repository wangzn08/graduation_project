`timescale 1ns/1ps

module tb_sparse_mul_b128_l8;
    localparam int N = 17669;
    localparam int WORDS = 139;
    localparam int LOGN = 15;
    localparam int MAX_W = 75;
    localparam int BANKS = 8;
    localparam int MAX_CYCLES = 1650;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    always #3 clk = ~clk;

    logic [127:0] src_mem [0:WORDS-1];
    logic [127:0] result_mem [0:WORDS-1];
    logic [127:0] expected [0:WORDS-1];
    logic [LOGN-1:0] idx_mem [0:MAX_W-1];

    logic prepare_start = 1'b0;
    logic prepare_busy, prepare_done;
    logic prepare_src_re;
    logic [7:0] prepare_src_addr;
    logic [127:0] prepare_src_rdata = '0;
    logic prepare_src_rvalid = 1'b0;
    logic [BANKS-1:0] bank_re;
    logic [5:0] bank_row [0:BANKS-1];
    wire [127:0] bank_rdata [0:BANKS-1];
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

    hqc_mul_operand_banked8 u_operand (
        .clk,
        .rst(!rst_n),
        .prepare_start,
        .prepare_busy,
        .prepare_done,
        .src_re(prepare_src_re),
        .src_addr(prepare_src_addr),
        .src_rdata(prepare_src_rdata),
        .src_rvalid(prepare_src_rvalid),
        .bank_re,
        .bank_row,
        .bank_rdata,
        .bank_rvalid
    );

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

    hqc_sparse_mul_b128_l8 u_dut (
        .clk,
        .rst_n,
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
        .busy,
        .done
    );

    always_ff @(posedge clk) begin
        prepare_src_rvalid <= prepare_src_re;
        if (prepare_src_re) prepare_src_rdata <= src_mem[prepare_src_addr];
        if (result_we) begin
            if (result_waddr >= WORDS)
                $fatal(1, "result write address %0d is out of range", result_waddr);
            result_mem[result_waddr] <= result_wdata;
        end
        for (int bank = 0; bank < BANKS; bank++) begin
            if (bank_re[bank] && bank_row[bank] >= 35)
                $fatal(1, "operand bank %0d row %0d is out of range",
                       bank, bank_row[bank]);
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

    task automatic prepare_operand;
        int cycles;
        begin
            @(negedge clk);
            prepare_start = 1'b1;
            @(negedge clk);
            prepare_start = 1'b0;
            cycles = 0;
            while (!prepare_done && cycles <= 285) begin
                @(negedge clk);
                cycles++;
            end
            if (!prepare_done) $fatal(1, "operand preparation timed out");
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
        input string label
    );
        int cycles;
        begin
            clear_case();
            set_pattern(pattern);
            set_indices(test_weight, boundary_sel, force_same_residue);
            build_expected(test_weight);
            load_indices(test_weight);
            prepare_operand();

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

    initial begin
        for (int lane = 0; lane < 4; lane++) begin
            idx_wr_addr[lane] = '0;
            idx_wr_data[lane] = '0;
        end
        random_junk = $urandom(random_seed);
        case_file = $fopen("sparse_mul_b128_l8_cases.txt", "w");
        if (case_file == 0) $fatal(1, "cannot create C-check case file");
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        run_case(1, 0, 0, 0, "zero-shift-zero");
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
        run_case(75, 1, 0, 0, "single-bit-weight-75");
        run_case(75, 2, 0, 0, "all-one-weight-75");
        run_case(75, 3, 0, 0, "alternating-weight-75");
        run_case(66, 4, 0, 1, "same-bank-residue-weight-66");
        run_case(75, 4, 0, 1, "same-bank-residue-weight-75");

        for (int i = 0; i < 100; i++) begin
            case (i % 3)
                0: run_case(1, 4, i % 5, 0, $sformatf("random-%03d", i));
                1: run_case(66, 4, 0, 0, $sformatf("random-%03d", i));
                2: run_case(75, 4, 0, 0, $sformatf("random-%03d", i));
            endcase
        end

        $fclose(case_file);
        if (failures == 0 && tests_run == 120) begin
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
