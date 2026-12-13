`timescale 1ns/1ps

module tb_hqc_kem_fast_encaps import hqc_kem_pkg::*; ();
    localparam int N = 17669;
    localparam int U_WORDS64 = 277;
    localparam int V_WORDS64 = 276;
    localparam int KEY_WORDS64 = 277;
    localparam int MAX_CYCLES = 10900;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    mode_e mode = ENCAPS;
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

    logic [63:0] seed_ek_words [0:3];
    logic [63:0] m_words [0:1];
    logic [63:0] salt_words [0:1];
    logic [63:0] s_words [0:KEY_WORDS64-1];
    logic [63:0] u_words [0:U_WORDS64-1];
    logic [63:0] v_words [0:V_WORDS64-1];
    logic [63:0] k_words [0:3];
    logic [63:0] hash_h_words [0:3];
    logic [63:0] hash_g_words [0:7];
    logic [63:0] theta_xof_words [0:112];

    bit encaps_active = 1'b0;
    int hash_h_beats;
    int hash_g_beats;
    int support_id;
    int support_words;
    int support_done_count;
    int support_raw_words;
    int mul_launch_count;
    int r2_first_count;
    int r2_second_count;
    int codec_write_count;
    logic [14:0] r2_first [0:299];
    int max_cycles = 0;
    bit issue_gates_tested = 1'b0;

    always #5 clk = ~clk;

    hqc_kem_fast_core #(
        .VARIANT(1), .N(N), .NWORDS(U_WORDS64), .MAX_W(75), .LOGN(15),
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

    function automatic logic [7:0] theta_xof_byte(input int byte_index);
        theta_xof_byte = theta_xof_words[byte_index / 8][8*(byte_index % 8) +: 8];
    endfunction

    function automatic logic [63:0] expected_hash_h_beat(input int beat);
        if (beat < 4)
            expected_hash_h_beat = seed_ek_words[beat];
        else if (beat < 280)
            expected_hash_h_beat = s_words[beat-4];
        else
            expected_hash_h_beat = {48'd0, 8'h01, s_words[276][7:0]};
    endfunction

    function automatic logic [63:0] expected_hash_g_beat(input int beat);
        if (beat < 4)
            expected_hash_g_beat = hash_h_words[beat];
        else if (beat < 6)
            expected_hash_g_beat = m_words[beat-4];
        else if (beat < 8)
            expected_hash_g_beat = salt_words[beat-6];
        else
            expected_hash_g_beat = 64'd0;
    endfunction

    task automatic require_file(input string path);
        int fd;
        begin
            fd = $fopen(path, "r");
            if (fd == 0) $fatal(1, "Cannot open encapsulation vector: %s", path);
            $fclose(fd);
        end
    endtask

    task automatic load_case(input int case_id);
        string base;
        begin
            base = case_dir(case_id);
            require_file({base, "/ekseed.mem"});
            require_file({base, "/eks.mem"});
            require_file({base, "/ekm.mem"});
            require_file({base, "/eksalt.mem"});
            require_file({base, "/eku.mem"});
            require_file({base, "/ekv.mem"});
            require_file({base, "/ekK.mem"});
            require_file({base, "/ekhashh.mem"});
            require_file({base, "/ekhashg.mem"});
            require_file({base, "/ektheta_xof.mem"});
            $readmemh({base, "/ekseed.mem"}, seed_ek_words);
            $readmemh({base, "/eks.mem"}, s_words);
            $readmemh({base, "/ekm.mem"}, m_words);
            $readmemh({base, "/eksalt.mem"}, salt_words);
            $readmemh({base, "/eku.mem"}, u_words);
            $readmemh({base, "/ekv.mem"}, v_words);
            $readmemh({base, "/ekK.mem"}, k_words);
            $readmemh({base, "/ekhashh.mem"}, hash_h_words);
            $readmemh({base, "/ekhashg.mem"}, hash_g_words);
            $readmemh({base, "/ektheta_xof.mem"}, theta_xof_words);
            for (int lane = 0; lane < 4; lane++)
                seed_ek_in[64*lane +: 64] = seed_ek_words[lane];
            for (int lane = 0; lane < 2; lane++) begin
                m_in[64*lane +: 64] = m_words[lane];
                salt_in[64*lane +: 64] = salt_words[lane];
            end
        end
    endtask

    task automatic pulse_rejected_start(input string label_text);
        begin
            @(negedge clk);
            start = 1'b1;
            @(posedge clk); #1;
            if (busy || done)
                $fatal(1, "%s start accepted without a complete 2209-byte key", label_text);
            @(negedge clk);
            start = 1'b0;
        end
    endtask

    task automatic send_key_prefix(input int words, input int last_at,
                                   input bit insert_stalls);
        int wait_cycles;
        begin
            for (int word = 0; word < words; word++) begin
                if (insert_stalls && ((word % 7) == 3)) @(posedge clk);
                @(negedge clk);
                key_data = s_words[word];
                key_last = (word == last_at);
                key_valid = 1'b1;
                wait_cycles = 0;
                do begin
                    @(posedge clk); #1;
                    wait_cycles++;
                    if (wait_cycles == 20)
                        $fatal(1, "key_ready absent while streaming word=%0d", word);
                end while (!key_ready);
                @(negedge clk);
                key_valid = 1'b0;
                key_last = 1'b0;
            end
        end
    endtask

    task automatic exercise_ct_backpressure_key_progress;
        begin
            @(negedge clk);
            ct_valid = 1'b1;
            ct_data = 64'hc1c2_c3c4_c5c6_c7c8;
            ct_last = 1'b1;
            key_data = s_words[0];
            key_valid = 1'b1;
            key_last = 1'b0;
            #1;
            if (!ct_ready || key_ready)
                $fatal(1, "ciphertext did not receive idle arbitration priority");
            @(posedge clk); #1;
            @(negedge clk);
            key_valid = 1'b0;
            key_last = 1'b0;
            ct_valid = 1'b0;
            ct_last = 1'b0;
            if (dut.u_seq.key_count_q != 0 || dut.u_seq.key_loaded_q ||
                dut.u_seq.ct_count_q != 0 || dut.u_seq.ct_loaded_q)
                $fatal(1, "Ciphertext-priority early-last cleanup left a partial frame");
        end
    endtask

    task automatic exercise_encaps_issue_gates;
        begin
            wait (dut.u_seq.state_q == dut.u_seq.EC_MUL_ISSUE);
            force dut.u_seq.r2_valid_q = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.EC_MUL_ISSUE ||
                dut.u_seq.mul_start_q || (|dut.u_seq.mem_mul_re))
                $fatal(1, "ENCAPS multiplier issued without valid r2");
            force dut.u_seq.r2_valid_q = 1'b1;
            release dut.u_seq.r2_valid_q;

            wait (dut.u_seq.state_q == dut.u_seq.EC_U_XOR_ISSUE);
            force dut.u_seq.product_valid_q = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.EC_U_XOR_ISSUE ||
                dut.u_seq.xor_result_re || dut.u_seq.mem_seq_re)
                $fatal(1, "ENCAPS u XOR issued without committed product");
            force dut.u_seq.product_valid_q = 1'b1;
            release dut.u_seq.product_valid_q;

            wait (dut.u_seq.state_q == dut.u_seq.EC_PE_XOR_ISSUE);
            force dut.u_seq.slot_owner_q[SLOT5] = OWN_MUL;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.EC_PE_XOR_ISSUE ||
                dut.u_seq.xor_result_re || dut.u_seq.mem_seq_re)
                $fatal(1, "ENCAPS product/e XOR issued with occupied e owner");
            force dut.u_seq.slot_owner_q[SLOT5] = OWN_IDLE;
            release dut.u_seq.slot_owner_q[SLOT5];

            wait (dut.u_seq.state_q == dut.u_seq.EC_V_XOR_ISSUE);
            force dut.u_seq.slot_owner_q[SLOT6] = OWN_MUL;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.EC_V_XOR_ISSUE ||
                dut.u_seq.xor_result_re || dut.u_seq.mem_seq_re)
                $fatal(1, "ENCAPS v XOR issued with occupied codec/v owner");
            force dut.u_seq.slot_owner_q[SLOT6] = OWN_IDLE;
            release dut.u_seq.slot_owner_q[SLOT6];
            issue_gates_tested = 1'b1;
        end
    endtask

    task automatic load_valid_key_with_final_collision;
        begin
            send_key_prefix(276, -1, 1'b1);
            @(negedge clk);
            key_data = s_words[276];
            key_last = 1'b1;
            key_valid = 1'b1;
            start = 1'b1;
            #1;
            if (!key_ready)
                $fatal(1, "Final key beat was not ready before collision edge");
            @(posedge clk); #1;
            if (busy || done)
                $fatal(1, "Final key beat/start collision did not backpressure start");
            @(negedge clk);
            key_valid = 1'b0;
            key_last = 1'b0;
            start = 1'b0;
        end
    endtask

    task automatic start_encaps_with_key_collision;
        begin
            @(negedge clk);
            key_valid = 1'b1;
            key_data = 64'hdead_beef_cafe_f00d;
            key_last = 1'b0;
            start = 1'b1;
            encaps_active = 1'b1;
            @(posedge clk); #1;
            if (!busy || done || key_ready)
                $fatal(1, "ENCAPS start/key collision was not accepted with key backpressure");
            @(negedge clk);
            start = 1'b0;
            key_valid = 1'b0;
        end
    endtask

    task automatic read_vector_word(input logic [1:0] vector_id,
                                    input int word_addr,
                                    output logic [63:0] data);
        begin
            rd_vec = vector_id;
            rd_addr = word_addr;
            @(posedge clk); #1;
            if (!rd_valid)
                $fatal(1, "Missing rd_valid vec=%0d word=%0d", vector_id, word_addr);
            data = rd_data;
        end
    endtask

    task automatic reset_scoreboards;
        begin
            hash_h_beats = 0;
            hash_g_beats = 0;
            support_id = -1;
            support_words = 0;
            support_done_count = 0;
            support_raw_words = 0;
            mul_launch_count = 0;
            r2_first_count = 0;
            r2_second_count = 0;
            codec_write_count = 0;
        end
    endtask

    always @(posedge clk) begin : boundary_scoreboard
        logic [63:0] expected_beat;
        int logical_byte;
        if (rst_n && encaps_active) begin
            if (support_id >= 0 && support_id < 3 &&
                dut.u_seq.sp_sq_valid && dut.u_seq.sp_sq_ready)
                support_raw_words++;

            if (dut.u_seq.msg_valid && dut.u_seq.msg_ready) begin
                if (dut.u_seq.active_desc.hash_domain == H_H) begin
                    expected_beat = expected_hash_h_beat(hash_h_beats);
                    if (dut.u_seq.msg_data !== expected_beat)
                        $fatal(1, "hash_h beat %0d got=%016h expected=%016h",
                            hash_h_beats, dut.u_seq.msg_data, expected_beat);
                    if (hash_h_beats == 280) begin
                        if (dut.u_seq.msg_keep !== 8'h03 || !dut.u_seq.msg_last)
                            $fatal(1, "hash_h tail must pack s[2208]||01 with keep=03 last=1");
                    end else if (dut.u_seq.msg_keep !== 8'hff || dut.u_seq.msg_last) begin
                        $fatal(1, "hash_h premature tail beat=%0d keep=%02h last=%b",
                            hash_h_beats, dut.u_seq.msg_keep, dut.u_seq.msg_last);
                    end
                    hash_h_beats++;
                end else if (dut.u_seq.active_desc.hash_domain == H_G) begin
                    expected_beat = expected_hash_g_beat(hash_g_beats);
                    if (dut.u_seq.msg_data !== expected_beat)
                        $fatal(1, "hash_g beat %0d got=%016h expected=%016h",
                            hash_g_beats, dut.u_seq.msg_data, expected_beat);
                    if (hash_g_beats == 8) begin
                        if (dut.u_seq.msg_keep !== 8'h01 || !dut.u_seq.msg_last)
                            $fatal(1, "hash_g domain tail must be one 00 byte");
                    end else if (dut.u_seq.msg_keep !== 8'hff || dut.u_seq.msg_last) begin
                        $fatal(1, "hash_g premature tail beat=%0d", hash_g_beats);
                    end
                    hash_g_beats++;
                end
            end

            if (dut.u_seq.samp_start_q &&
                dut.u_seq.u_sampler.stype == S_SUPPORT2) begin
                support_id++;
                support_words = 0;
                if (support_id > 2) $fatal(1, "More than three SUPPORT2 samples issued");
            end
            if (support_id >= 0 && support_id < 3 &&
                dut.u_seq.samp_rand_valid && dut.u_seq.samp_rand_ready) begin
                for (int byte_i = 0; byte_i < 8; byte_i++) begin
                    logical_byte = support_words*8 + byte_i;
                    if (logical_byte < 300 &&
                        dut.u_seq.samp_rand_data[8*byte_i +: 8] !==
                        theta_xof_byte(support_id*300 + logical_byte))
                        $fatal(1, "SUPPORT2 continuity sample=%0d byte=%0d got=%02h expected=%02h",
                            support_id, logical_byte,
                            dut.u_seq.samp_rand_data[8*byte_i +: 8],
                            theta_xof_byte(support_id*300 + logical_byte));
                end
                support_words++;
            end
            if (dut.u_seq.samp_done &&
                dut.u_seq.u_sampler.stype == S_SUPPORT2) begin
                if (support_words != 38 || dut.u_seq.samp_rand_bytes_used != 300)
                    $fatal(1, "SUPPORT2 sample=%0d words=%0d bytes=%0d expected 38/300",
                        support_id, support_words, dut.u_seq.samp_rand_bytes_used);
                case (support_id)
                    0: if (support_raw_words != 38)
                        $fatal(1, "r2 raw SHAKE handshakes=%0d expected=38", support_raw_words);
                    1: if (support_raw_words != 76)
                        $fatal(1, "e raw SHAKE cumulative handshakes=%0d expected=76", support_raw_words);
                    2: if (support_raw_words != 113)
                        $fatal(1, "r1 raw SHAKE cumulative handshakes=%0d expected=113", support_raw_words);
                    default: $fatal(1, "Unexpected SUPPORT2 completion id=%0d", support_id);
                endcase
                support_done_count++;
            end

            if (dut.u_seq.mul_start_q) mul_launch_count++;
            for (int lane = 0; lane < 4; lane++) begin
                if (dut.u_seq.y_idx_rvalid[lane]) begin
                    if (mul_launch_count == 1) begin
                        r2_first[r2_first_count] = dut.u_seq.y_idx_rdata[lane];
                        r2_first_count++;
                    end else if (mul_launch_count == 2) begin
                        if (r2_second_count >= r2_first_count ||
                            dut.u_seq.y_idx_rdata[lane] !== r2_first[r2_second_count])
                            $fatal(1, "r2 changed before second multiply at index beat=%0d",
                                r2_second_count);
                        r2_second_count++;
                    end
                end
            end

            if (dut.u_seq.mem_seq_we && dut.u_seq.mem_seq_slot == SLOT6) begin
                if (dut.u_seq.mem_seq_addr >= 138)
                    $fatal(1, "codec/v write crossed 2208-byte boundary addr=%0d",
                        dut.u_seq.mem_seq_addr);
                if (mul_launch_count == 0) codec_write_count++;
            end
        end
    end

    task automatic run_case(input int case_id, input bit framing_tests,
                            output int measured_cycles);
        int cycles;
        int errors;
        logic [63:0] got;
        begin
            load_case(case_id);
            mode = ENCAPS;
            if (framing_tests) begin
                send_key_prefix(9, 8, 1'b1);
                pulse_rejected_start("early-key-last");
                send_key_prefix(KEY_WORDS64, -1, 1'b1);
                pulse_rejected_start("missing-key-last");
            end
            load_valid_key_with_final_collision();
            reset_scoreboards();
            start_encaps_with_key_collision();

            cycles = 0;
            while (!done && cycles < MAX_CYCLES) begin
                @(posedge clk); #1;
                cycles++;
                if (!done && !busy)
                    $fatal(1, "busy dropped before ENCAPS done case=%0d cycle=%0d",
                        case_id, cycles);
                if (cycles == 31) begin
                    @(negedge clk);
                    start = 1'b1;
                    @(posedge clk); #1;
                    cycles++;
                    if (!busy || done || key_ready)
                        $fatal(1, "busy-time start disturbed ENCAPS case=%0d", case_id);
                    @(negedge clk);
                    start = 1'b0;
                end
            end
            if (!done)
                $fatal(1, "ENCAPS exceeded cycle gate case=%0d cycles=%0d state=%0d pc=%0d sp=%b samp=%b mul=%b",
                    case_id, cycles, dut.u_seq.state_q, dut.u_seq.pc_q,
                    dut.u_seq.sp_busy, dut.u_seq.samp_busy, dut.u_seq.mul_busy);
            if (busy || cycles >= MAX_CYCLES)
                $fatal(1, "ENCAPS completion protocol/cycle failure case=%0d cycles=%0d",
                    case_id, cycles);
            if (cycles > max_cycles) max_cycles = cycles;
            measured_cycles = cycles;

            if (hash_h_beats != 281 || hash_g_beats != 9)
                $fatal(1, "Hash framing counts H=%0d G=%0d expected 281/9",
                    hash_h_beats, hash_g_beats);
            if (support_done_count != 3 || support_id != 2)
                $fatal(1, "SUPPORT2 count mismatch starts=%0d done=%0d",
                    support_id+1, support_done_count);
            if (mul_launch_count != 2 || r2_first_count == 0 ||
                r2_second_count != r2_first_count)
                $fatal(1, "r2 preservation coverage failed mul=%0d first=%0d second=%0d",
                    mul_launch_count, r2_first_count, r2_second_count);
            if (codec_write_count != 138)
                $fatal(1, "codec wrote %0d 128-bit v words before multiply, expected 138",
                    codec_write_count);

            errors = 0;
            for (int lane = 0; lane < 4; lane++) begin
                if (k_out[64*lane +: 64] !== k_words[lane]) begin
                    $display("MISMATCH case=%0d K[%0d] got=%016h expected=%016h",
                        case_id, lane, k_out[64*lane +: 64], k_words[lane]);
                    errors++;
                end
            end
            for (int word = 0; word < U_WORDS64; word++) begin
                read_vector_word(2'd1, word, got);
                if (got !== u_words[word]) begin
                    if (errors < 12)
                        $display("MISMATCH case=%0d u[%0d] got=%016h expected=%016h",
                            case_id, word, got, u_words[word]);
                    errors++;
                end
            end
            for (int word = 0; word < V_WORDS64; word++) begin
                read_vector_word(2'd2, word, got);
                if (got !== v_words[word]) begin
                    if (errors < 12)
                        $display("MISMATCH case=%0d v[%0d] got=%016h expected=%016h",
                            case_id, word, got, v_words[word]);
                    errors++;
                end
            end
            if (errors != 0)
                $fatal(1, "ENCAPS case=%0d failed mismatches=%0d", case_id, errors);

            encaps_active = 1'b0;
            @(posedge clk); #1;
            if (done) $fatal(1, "ENCAPS done was not a one-cycle pulse case=%0d", case_id);
            $display("ENCAPS FAST CASE %0d: PASSED cycles=%0d hash=%0d support=%0d mul=%0d vector=%0d",
                case_id, cycles, dut.u_seq.enc_hash_cycles_q,
                dut.u_seq.enc_support_cycles_q, dut.u_seq.enc_mul_cycles_q,
                dut.u_seq.enc_vector_cycles_q);
        end
    endtask

    initial begin
        int measured_cycles;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        load_case(0);
        exercise_ct_backpressure_key_progress();

        fork
            exercise_encaps_issue_gates();
            run_case(0, 1'b0, measured_cycles);
        join
        if (!issue_gates_tested)
            $fatal(1, "ENCAPS issue predicate gates were not exercised");
        max_cycles = 0;

        for (int case_id = 0; case_id < 10; case_id++)
            run_case(case_id, case_id == 0, measured_cycles);

        $display("HQC FAST ENCAPS: 10/10 PASSED max_cycles=%0d hash_tail=PASS support_continuity=PASS r2_reuse=PASS codec_2208=PASS framing=PASS ct_isolation=PASS issue_gates=PASS",
            max_cycles);
        $finish;
    end
endmodule
