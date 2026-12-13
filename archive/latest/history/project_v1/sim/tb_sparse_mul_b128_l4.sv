`timescale 1ns/1ps

module tb_sparse_mul_b128_l4;
    localparam int N = 17669;
    localparam int B = 128;
    localparam int WORDS = 139;
    localparam int LOGN = 15;
    localparam int MAX_W = 75;
    localparam int LANES = 4;
    localparam int MAX_CYCLES = 2820;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    logic [6:0] weight;
    logic idx_re [LANES];
    logic [6:0] idx_addr [LANES];
    logic [LOGN-1:0] idx_rdata [LANES];
    logic idx_rvalid [LANES];
    logic src_re [LANES];
    logic [7:0] src_addr [LANES];
    logic [B-1:0] src_rdata [LANES];
    logic src_rvalid [LANES];
    logic acc_re, acc_we;
    logic [7:0] acc_raddr, acc_waddr;
    logic [B-1:0] acc_wdata;
    logic [B-1:0] acc_rdata;
    logic acc_rvalid;
    logic busy, done;

    logic [LOGN-1:0] idx_mem [0:MAX_W-1];
    logic [B-1:0] src_mem [0:WORDS-1];
    logic [B-1:0] acc_mem [0:WORDS-1];
    logic [B-1:0] expected [0:WORDS-1];
    logic [B-1:0] random_dense_history [0:99][0:WORDS-1];

    int failures = 0;
    int tests_run = 0;
    int random_seed = 32'h1281_04a7;
    int random_junk;
    int random_dense_count = 0;
    integer case_file;

    always #3 clk = ~clk;

    hqc_sparse_mul_b128_l4 #(
        .N(N), .B(B), .WORDS(WORDS), .LOGN(LOGN),
        .MAX_W(MAX_W), .INDEX_LANES(LANES)
    ) dut (.*);

    integer lane;
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            for (lane = 0; lane < LANES; lane++) begin
                idx_rdata[lane] <= '0;
                idx_rvalid[lane] <= 1'b0;
                src_rdata[lane] <= '0;
                src_rvalid[lane] <= 1'b0;
            end
            acc_rdata <= '0;
            acc_rvalid <= 1'b0;
        end else begin
            for (lane = 0; lane < LANES; lane++) begin
                idx_rvalid[lane] <= idx_re[lane];
                if (idx_re[lane]) begin
                    assert (idx_addr[lane] < MAX_W)
                        else $fatal(1, "index read outside 0:%0d", MAX_W-1);
                    idx_rdata[lane] <= idx_mem[idx_addr[lane]];
                end

                src_rvalid[lane] <= src_re[lane];
                if (src_re[lane]) begin
                    assert (src_addr[lane] < WORDS)
                        else $fatal(1, "source read outside 0:%0d", WORDS-1);
                    src_rdata[lane] <= src_mem[src_addr[lane]];
                end
            end

            acc_rvalid <= acc_re;
            if (acc_re) begin
                assert (acc_raddr < WORDS)
                    else $fatal(1, "accumulator read outside 0:%0d", WORDS-1);
                acc_rdata <= acc_mem[acc_raddr];
            end
            if (acc_we) begin
                assert (acc_waddr < WORDS)
                    else $fatal(1, "accumulator write outside 0:%0d", WORDS-1);
                acc_mem[acc_waddr] <= acc_wdata;
            end
        end
    end

    task automatic clear_memories;
        int w;
        begin
            for (w = 0; w < WORDS; w++) begin
                src_mem[w] = '0;
                acc_mem[w] = {4{32'hdead_beef}};
                expected[w] = '0;
            end
        end
    endtask

    task automatic set_pattern(input int pattern);
        int w;
        int prior;
        int duplicate_prior;
        bit same_operand;
        begin
            case (pattern)
                0: ;
                1: src_mem[0][0] = 1'b1;
                2: begin
                    for (w = 0; w < WORDS-1; w++) src_mem[w] = '1;
                    src_mem[WORDS-1][4:0] = '1;
                end
                3: begin
                    for (w = 0; w < WORDS-1; w++) src_mem[w] = {64{2'b10}};
                    src_mem[WORDS-1][4:0] = 5'b01010;
                end
                default: begin
                    for (w = 0; w < WORDS; w++) begin
                        src_mem[w][31:0] = $urandom;
                        src_mem[w][63:32] = $urandom;
                        src_mem[w][95:64] = $urandom;
                        src_mem[w][127:96] = $urandom;
                    end
                    src_mem[WORDS-1][127:5] = '0;
                    duplicate_prior = -1;
                    for (prior = 0; prior < random_dense_count; prior++) begin
                        same_operand = 1'b1;
                        for (w = 0; w < WORDS; w++) begin
                            if (src_mem[w] !== random_dense_history[prior][w])
                                same_operand = 1'b0;
                        end
                        if (same_operand && duplicate_prior < 0) duplicate_prior = prior;
                    end
                    if (duplicate_prior >= 0) begin
                        $error("random dense operand %0d duplicates operand %0d",
                               random_dense_count, duplicate_prior);
                        failures++;
                    end
                    for (w = 0; w < WORDS; w++)
                        random_dense_history[random_dense_count][w] = src_mem[w];
                    random_dense_count++;
                end
            endcase
        end
    endtask

    task automatic set_indices(input int test_weight, input int boundary_sel);
        int k;
        int j;
        int candidate;
        bit candidate_unique;
        bit unique_set;
        begin
            for (k = 0; k < MAX_W; k++) begin
                candidate = (k * 239 + 17) % N;
                idx_mem[k] = candidate[LOGN-1:0];
            end
            if (test_weight == 1) begin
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
                for (k = 5; k < test_weight; k++) begin
                    do begin
                        candidate = $urandom % N;
                        candidate_unique = 1'b1;
                        for (j = 0; j < k; j++) begin
                            if (candidate == idx_mem[j]) candidate_unique = 1'b0;
                        end
                    end while (!candidate_unique);
                    idx_mem[k] = candidate[LOGN-1:0];
                end
            end
            unique_set = 1'b1;
            for (k = 0; k < test_weight; k++) begin
                for (j = 0; j < k; j++) begin
                    if (idx_mem[k] == idx_mem[j]) unique_set = 1'b0;
                end
            end
            if (!unique_set) begin
                $error("generated sparse index set is not unique at weight %0d", test_weight);
                failures++;
            end
        end
    endtask

    // Bit-level schoolbook oracle matching the official C ring operation.
    // It shares no word displacement, address correction, or funnel logic with RTL.
    task automatic build_expected(input int test_weight);
        int k;
        int source_bit;
        int result_bit;
        begin
            for (k = 0; k < test_weight; k++) begin
                for (source_bit = 0; source_bit < N; source_bit++) begin
                    if (src_mem[source_bit / B][source_bit % B]) begin
                        result_bit = source_bit + idx_mem[k];
                        if (result_bit >= N) result_bit = result_bit - N;
                        expected[result_bit / B][result_bit % B] =
                            ~expected[result_bit / B][result_bit % B];
                    end
                end
            end
        end
    endtask

    task automatic run_case(
        input int test_weight,
        input int pattern,
        input int boundary_sel,
        input string label
    );
        int cycles;
        int expected_cycles;
        int w;
        int b;
        int k;
        begin
            clear_memories();
            set_pattern(pattern);
            set_indices(test_weight, boundary_sel);
            build_expected(test_weight);
            weight = test_weight[6:0];

            @(negedge clk);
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
                expected_cycles = 149 +
                                  ((((test_weight + LANES - 1) / LANES) - 1) *
                                   142);
                if (cycles != expected_cycles) begin
                    $error("%s cycle count got %0d expected %0d",
                           label, cycles, expected_cycles);
                    failures++;
                end
                for (w = 0; w < WORDS; w++) begin
                    for (b = 0; b < ((w == WORDS-1) ? 5 : B); b++) begin
                        if (acc_mem[w][b] !== expected[w][b]) begin
                            $error("%s mismatch bit %0d: got %b expected %b",
                                   label, w*B+b, acc_mem[w][b], expected[w][b]);
                            failures++;
                        end
                    end
                end
                if (acc_mem[WORDS-1][127:5] !== '0) begin
                    $error("%s final-word padding is not zero", label);
                    failures++;
                end
                $display("CASE PASS %-28s weight=%0d cycles=%0d", label, test_weight, cycles);
            end
            $fwrite(case_file, "%0d\n", test_weight);
            for (k = 0; k < test_weight; k++) $fwrite(case_file, "%04x ", idx_mem[k]);
            $fwrite(case_file, "\n");
            for (w = 0; w < 277; w++) begin
                if (w[0]) $fwrite(case_file, "%016x ", src_mem[w/2][127:64]);
                else      $fwrite(case_file, "%016x ", src_mem[w/2][63:0]);
            end
            $fwrite(case_file, "\n");
            for (w = 0; w < 277; w++) begin
                if (w[0]) $fwrite(case_file, "%016x ", acc_mem[w/2][127:64]);
                else      $fwrite(case_file, "%016x ", acc_mem[w/2][63:0]);
            end
            $fwrite(case_file, "\n");
            tests_run++;
            @(negedge clk);
        end
    endtask

    initial begin
        int i;
        weight = '0;
        random_junk = $urandom(random_seed);
        case_file = $fopen("sparse_mul_b128_l4_cases.txt", "w");
        if (case_file == 0) $fatal(1, "cannot create C-check case file");
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        run_case(1, 0, 0, "zero-shift-zero");
        for (i = 0; i < 5; i++) run_case(1, 1, i, $sformatf("single-bit-boundary-%0d", i));
        run_case(1, 2, 4, "all-one-weight-1");
        run_case(1, 3, 2, "alternating-weight-1");
        run_case(5, 2, 0, "partial-last-group-weight-5");
        run_case(9, 3, 0, "partial-last-group-weight-9");

        run_case(66, 0, 0, "zero-weight-66");
        run_case(66, 1, 0, "single-bit-weight-66");
        run_case(66, 2, 0, "all-one-weight-66");
        run_case(66, 3, 0, "alternating-weight-66");

        run_case(75, 0, 0, "zero-weight-75");
        run_case(75, 1, 0, "single-bit-weight-75");
        run_case(75, 2, 0, "all-one-weight-75");
        run_case(75, 3, 0, "alternating-weight-75");

        for (i = 0; i < 100; i++) begin
            case (i % 3)
                0: run_case(1, 4, i % 5, $sformatf("random-%03d", i));
                1: run_case(66, 4, 0, $sformatf("random-%03d", i));
                2: run_case(75, 4, 0, $sformatf("random-%03d", i));
            endcase
        end

        if (random_dense_count != 100) begin
            $error("expected 100 random dense operands, generated %0d", random_dense_count);
            failures++;
        end

        if (failures == 0) begin
            $fclose(case_file);
            $display("SPARSE MUL B128 L4 TEST: PASSED (%0d cases)", tests_run);
            $finish;
        end
        $fatal(1, "SPARSE MUL B128 L4 TEST: FAILED (%0d failures)", failures);
    end
endmodule
