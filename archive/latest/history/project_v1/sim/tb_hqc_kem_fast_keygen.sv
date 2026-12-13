`timescale 1ns/1ps

module tb_hqc_kem_fast_keygen import hqc_kem_pkg::*; ();
    localparam int N = 17669;
    localparam int NWORDS64 = 277;
    localparam int NWORDS128 = 139;
    localparam int MAX_CYCLES = 5850;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    mode_e mode = KEYGEN;
    logic [255:0] seed = '0;
    logic [255:0] seed_ek_in = '0;
    logic [127:0] m_in = '0;
    logic [127:0] salt_in = '0;
    logic [255:0] seed_dk_in = '0;
    logic [127:0] sigma_in = '0;
    logic [63:0] key_data = '0;
    logic key_valid = 1'b0;
    logic key_ready;
    logic key_last = 1'b0;
    logic [63:0] ct_data = '0;
    logic ct_valid = 1'b0;
    logic ct_ready;
    logic ct_last = 1'b0;
    logic [255:0] seed_ek;
    logic [255:0] seed_dk;
    logic [1:0] rd_vec = '0;
    logic [9:0] rd_addr = '0;
    logic [63:0] rd_data;
    logic rd_valid;
    logic [255:0] k_out;
    logic busy;
    logic done;

    logic [63:0] seed_words [0:3];
    logic [63:0] seed_ek_words [0:3];
    logic [63:0] seed_dk_words [0:3];
    logic [63:0] s_words [0:NWORDS64-1];
    int max_cycles = 0;
    int non_aligned_y_cases = 0;
    bit scoreboard_gates_tested = 1'b0;

    always #5 clk = ~clk;

    hqc_kem_fast_core #(
        .VARIANT(1), .N(N), .NWORDS(NWORDS64), .MAX_W(75), .LOGN(15),
        .W(64), .OMEGA(66), .N1(46), .K(16), .N2(384), .MULT(3),
        .DELTA(15), .OMEGA_R(75), .OMEGA_E(75), .P(2)
    ) dut (
        .clk, .rst_n, .start, .mode, .seed, .seed_ek_in, .m_in, .salt_in,
        .seed_dk_in, .sigma_in, .key_data, .key_valid, .key_ready, .key_last,
        .ct_data, .ct_valid, .ct_ready, .ct_last, .seed_ek, .seed_dk,
        .rd_vec, .rd_addr, .rd_data, .rd_valid, .k_out, .busy, .done
    );

    always @(posedge clk)
        if (rst_n && busy && ct_ready)
            $fatal(1, "ct_ready asserted while KEM engine is busy");

    function automatic string case_dir(input int case_id);
        if (case_id < 10)
            case_dir = $sformatf("../multikem_vectors/case_0%0d", case_id);
        else
            case_dir = $sformatf("../multikem_vectors/case_%0d", case_id);
    endfunction

    function automatic int expected_y_bytes(input int case_id);
        case (case_id)
            1, 6: expected_y_bytes = 201;
            default: expected_y_bytes = 198;
        endcase
    endfunction

    function automatic int expected_x_bytes(input int case_id);
        case (case_id)
            3, 5: expected_x_bytes = 201;
            default: expected_x_bytes = 198;
        endcase
    endfunction

    task automatic check_align_offsets;
        logic [63:0] previous_word;
        logic [63:0] current_word;
        logic [63:0] expected;
        logic [63:0] got;
        begin
            previous_word = 64'h0706_0504_0302_0100;
            current_word = 64'h0f0e_0d0c_0b0a_0908;
            for (int offset = 0; offset < 8; offset++) begin
                if (offset == 0) begin
                    expected = current_word;
                end else begin
                    expected = '0;
                    for (int byte_i = 0; byte_i < 8; byte_i++) begin
                        if (byte_i + offset < 8)
                            expected[8*byte_i +: 8] =
                                previous_word[8*(byte_i+offset) +: 8];
                        else
                            expected[8*byte_i +: 8] =
                                current_word[8*(byte_i-(8-offset)) +: 8];
                    end
                end
                got = dut.u_seq.align_random_word(previous_word, current_word,
                                                  offset[2:0]);
                if (got !== expected)
                    $fatal(1, "align_random_word offset=%0d got=%016h expected=%016h",
                        offset, got, expected);
            end
        end
    endtask

    task automatic exercise_scoreboard_gates;
        begin
            wait (dut.u_seq.state_q == dut.u_seq.ST_MUL_ISSUE);

            force dut.u_seq.slot_valid_q[SLOT0] = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.ST_MUL_ISSUE || dut.u_seq.mul_start_q)
                $fatal(1, "Multiplier issued without valid h");
            force dut.u_seq.slot_valid_q[SLOT0] = 1'b1;
            release dut.u_seq.slot_valid_q[SLOT0];
            force dut.u_seq.slot_owner_q[SLOT0] = OWN_SEQ;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.ST_MUL_ISSUE || dut.u_seq.mul_start_q)
                $fatal(1, "Multiplier issued with occupied h owner");
            force dut.u_seq.slot_owner_q[SLOT0] = OWN_IDLE;
            release dut.u_seq.slot_owner_q[SLOT0];
            force dut.u_seq.mem_mul_ready = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.ST_MUL_ISSUE || dut.u_seq.mul_start_q)
                $fatal(1, "Multiplier issued before memory image ready");
            release dut.u_seq.mem_mul_ready;

            wait (dut.u_seq.state_q == dut.u_seq.ST_XOR_ISSUE);
            force dut.u_seq.product_valid_q = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.ST_XOR_ISSUE || dut.u_seq.xor_result_re)
                $fatal(1, "XOR issued without committed product");
            force dut.u_seq.product_valid_q = 1'b1;
            release dut.u_seq.product_valid_q;
            force dut.u_seq.slot_valid_q[SLOT1] = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.ST_XOR_ISSUE || dut.u_seq.xor_result_re)
                $fatal(1, "XOR issued without valid x");
            force dut.u_seq.slot_valid_q[SLOT1] = 1'b1;
            release dut.u_seq.slot_valid_q[SLOT1];
            force dut.u_seq.slot_owner_q[SLOT2] = OWN_MUL;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.ST_XOR_ISSUE || dut.u_seq.xor_result_re)
                $fatal(1, "XOR issued with occupied destination");
            force dut.u_seq.slot_owner_q[SLOT2] = OWN_IDLE;
            release dut.u_seq.slot_owner_q[SLOT2];
            scoreboard_gates_tested = 1'b1;
        end
    endtask

    task automatic require_file(input string path);
        int fd;
        begin
            fd = $fopen(path, "r");
            if (fd == 0)
                $fatal(1, "Cannot open keygen vector: %s", path);
            $fclose(fd);
        end
    endtask

    task automatic load_case(input int case_id);
        string base;
        begin
            base = case_dir(case_id);
            require_file({base, "/kgseed.mem"});
            require_file({base, "/kgseedek.mem"});
            require_file({base, "/kgseeddk.mem"});
            require_file({base, "/kgs.mem"});
            $readmemh({base, "/kgseed.mem"}, seed_words);
            $readmemh({base, "/kgseedek.mem"}, seed_ek_words);
            $readmemh({base, "/kgseeddk.mem"}, seed_dk_words);
            $readmemh({base, "/kgs.mem"}, s_words);
            for (int lane = 0; lane < 4; lane++)
                seed[64*lane +: 64] = seed_words[lane];
        end
    endtask

    task automatic read_s_word128(input int word_addr, output logic [127:0] data);
        logic [63:0] lo;
        logic [63:0] hi;
        begin
            rd_vec = 2'd0;
            rd_addr = 2*word_addr;
            @(posedge clk);
            #1;
            if (!rd_valid)
                $fatal(1, "Missing rd_valid for s word=%0d low half", word_addr);
            lo = rd_data;

            if (word_addr == NWORDS128-1) begin
                hi = '0;
            end else begin
                rd_addr = 2*word_addr + 1;
                @(posedge clk);
                #1;
                if (!rd_valid)
                    $fatal(1, "Missing rd_valid for s word=%0d high half", word_addr);
                hi = rd_data;
            end
            data = {hi, lo};
        end
    endtask

    task automatic run_case(
        input int case_id,
        input bit inject_busy_start,
        input bit count_official,
        output int measured_cycles
    );
        int cycles;
        int errors;
        logic [127:0] got;
        logic [127:0] expected;
        begin
            load_case(case_id);
            mode = KEYGEN;
            @(negedge clk);
            start = 1'b1;
            @(posedge clk);
            #1;
            if (!busy || done)
                $fatal(1, "KEYGEN start was not accepted case=%0d busy=%b done=%b",
                    case_id, busy, done);
            @(negedge clk);
            start = 1'b0;

            cycles = 0;
            while (!done && cycles < MAX_CYCLES) begin
                @(posedge clk);
                #1;
                cycles++;
                if (!done && !busy)
                    $fatal(1, "busy dropped before done case=%0d cycle=%0d", case_id, cycles);
                if (inject_busy_start && cycles == 20) begin
                    @(negedge clk);
                    start = 1'b1;
                    @(posedge clk);
                    #1;
                    cycles++;
                    if (!busy || done)
                        $fatal(1, "busy-time start disturbed operation case=%0d", case_id);
                    @(negedge clk);
                    start = 1'b0;
                end
            end
            if (!done)
                $fatal(1, "KEYGEN exceeded cycle gate case=%0d cycles=%0d limit=%0d state=%0d pc=%0d xor_addr=%0d sp=%b samp=%b mul=%b",
                    case_id, cycles, MAX_CYCLES, dut.u_seq.state_q, dut.u_seq.pc_q,
                    dut.u_seq.xor_addr_q, dut.u_seq.sp_busy, dut.u_seq.samp_busy,
                    dut.u_seq.mul_busy);
            if (busy)
                $fatal(1, "busy remained high with done case=%0d", case_id);
            if (cycles >= MAX_CYCLES)
                $fatal(1, "KEYGEN cycle gate failed case=%0d cycles=%0d", case_id, cycles);
            measured_cycles = cycles;
            if (count_official && cycles > max_cycles)
                max_cycles = cycles;

            // A non-word-aligned y sample proves that x must use the replay bridge.
            if (dut.u_seq.y_rand_bytes_used_q != expected_y_bytes(case_id))
                $fatal(1, "y byte count mismatch case=%0d got=%0d expected=%0d",
                    case_id, dut.u_seq.y_rand_bytes_used_q, expected_y_bytes(case_id));
            if (dut.u_seq.x_rand_bytes_used_q != expected_x_bytes(case_id))
                $fatal(1, "x byte count mismatch case=%0d got=%0d expected=%0d",
                    case_id, dut.u_seq.x_rand_bytes_used_q, expected_x_bytes(case_id));
            if (dut.u_seq.y_rand_bytes_used_q[2:0] == 0)
                $fatal(1, "Expected non-word-aligned y sample case=%0d", case_id);
            if (count_official)
                non_aligned_y_cases++;
            if (!dut.u_seq.y_tail_replayed_q)
                $fatal(1, "Non-aligned y tail was not replayed case=%0d bytes=%0d",
                    case_id, dut.u_seq.y_rand_bytes_used_q);

            errors = 0;
            for (int lane = 0; lane < 4; lane++) begin
                if (seed_ek[64*lane +: 64] !== seed_ek_words[lane]) begin
                    $display("MISMATCH case=%0d seed_ek[%0d] got=%016h expected=%016h",
                        case_id, lane, seed_ek[64*lane +: 64], seed_ek_words[lane]);
                    errors++;
                end
                if (seed_dk[64*lane +: 64] !== seed_dk_words[lane]) begin
                    $display("MISMATCH case=%0d seed_dk[%0d] got=%016h expected=%016h",
                        case_id, lane, seed_dk[64*lane +: 64], seed_dk_words[lane]);
                    errors++;
                end
            end

            for (int word_addr = 0; word_addr < NWORDS128; word_addr++) begin
                read_s_word128(word_addr, got);
                if (word_addr == NWORDS128-1)
                    expected = {64'd0, s_words[2*word_addr]};
                else
                    expected = {s_words[2*word_addr+1], s_words[2*word_addr]};
                if (got !== expected) begin
                    if (errors < 12)
                        $display("MISMATCH case=%0d s128[%0d] got=%032h expected=%032h",
                            case_id, word_addr, got, expected);
                    errors++;
                end
            end
            if (errors != 0)
                $fatal(1, "KEYGEN case=%0d failed mismatches=%0d", case_id, errors);

            @(posedge clk);
            #1;
            if (done)
                $fatal(1, "done was not a one-cycle pulse case=%0d", case_id);
            if (count_official)
                $display("KEYGEN FAST CASE %0d: PASSED cycles=%0d y_bytes=%0d",
                    case_id, cycles, dut.u_seq.y_rand_bytes_used_q);
            else
                $display("KEYGEN FAST AUX CASE %0d: PASSED cycles=%0d",
                    case_id, cycles);
        end
    endtask

    initial begin
        int directed_cycles;
        int baseline_cycles;
        int official_cycles;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        check_align_offsets();

        fork
            exercise_scoreboard_gates();
            run_case(0, 1'b0, 1'b0, directed_cycles);
        join
        if (!scoreboard_gates_tested)
            $fatal(1, "Dependency scoreboard gates were not exercised");

        run_case(0, 1'b0, 1'b0, baseline_cycles);

        for (int case_id = 0; case_id < 10; case_id++) begin
            run_case(case_id, 1'b1, 1'b1, official_cycles);
            if (case_id == 0 && official_cycles != baseline_cycles)
                $fatal(1, "Busy-time start changed case0 latency got=%0d baseline=%0d",
                    official_cycles, baseline_cycles);
        end

        if (non_aligned_y_cases != 10)
            $fatal(1, "Replay coverage missing: got=%0d expected=10", non_aligned_y_cases);
        $display("HQC FAST KEYGEN: 10/10 PASSED max_cycles=%0d non_aligned_y=%0d align_offsets=8 scoreboard_gates=PASS busy_start=PASS",
            max_cycles, non_aligned_y_cases);
        $finish;
    end
endmodule
