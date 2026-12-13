`timescale 1ns/1ps

module tb_hqc_kem_fast_decaps import hqc_kem_pkg::*; ();
    localparam int KEY_WORDS = 277;
    localparam int U_BYTES = 2209;
    localparam int V_BYTES = 2208;
    localparam int CT_BYTES = U_BYTES + V_BYTES + 16;
    localparam int CT_WORDS = 555;
    localparam int MAX_CYCLES = 18100;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    mode_e mode = DECAPS;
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
    logic [63:0] seed_dk_words [0:3];
    logic [63:0] sigma_words [0:1];
    logic [63:0] s_words [0:KEY_WORDS-1];
    logic [63:0] valid_ct_words [0:CT_WORDS-1];
    logic [63:0] reject_ct_words [0:CT_WORDS-1];
    logic [63:0] valid_k_words [0:3];
    logic [63:0] reject_k_words [0:3];
    logic [63:0] hash_h_words [0:3];
    logic [63:0] valid_u_words [0:276];
    logic [63:0] reject_u_words [0:276];
    logic [63:0] valid_v_words [0:275];
    logic [63:0] reject_v_words [0:275];
    int hj_beats;
    bit decaps_active;
    bit fo_select_stage_seen;
    bit issue_gates_tested;
    int max_valid_cycles = 0;
    int max_reject_cycles = 0;

    always #5 clk = ~clk;

    hqc_kem_fast_core #(.P(2)) dut (
        .clk, .rst_n, .start, .mode, .seed, .seed_ek_in, .m_in, .salt_in,
        .seed_dk_in, .sigma_in, .key_data, .key_valid, .key_ready, .key_last,
        .ct_data, .ct_valid, .ct_ready, .ct_last, .seed_ek, .seed_dk,
        .rd_vec, .rd_addr, .rd_data, .rd_valid, .k_out, .busy, .done
    );

    function automatic string case_dir(input int case_id);
        if (case_id < 10)
            case_dir = $sformatf("../multikem_vectors/case_0%0d", case_id);
        else
            case_dir = $sformatf("../multikem_vectors/case_%0d", case_id);
    endfunction

    function automatic int reject_mutation_byte(input int case_id);
        case (case_id)
            0: reject_mutation_byte = 0;
            1: reject_mutation_byte = U_BYTES + V_BYTES/2;
            2, 3, 4: reject_mutation_byte = U_BYTES - 1;
            5: reject_mutation_byte = U_BYTES + V_BYTES - 1;
            6: reject_mutation_byte = U_BYTES - 2;
            7: reject_mutation_byte = U_BYTES;
            8: reject_mutation_byte = U_BYTES + V_BYTES;
            9: reject_mutation_byte = CT_BYTES - 1;
            default: reject_mutation_byte = -1;
        endcase
    endfunction

    function automatic logic [7:0] reject_mutation_mask(input int case_id);
        case (case_id)
            0, 2, 5: reject_mutation_mask = 8'h01;
            1: reject_mutation_mask = 8'h04;
            3: reject_mutation_mask = 8'h20;
            4, 9: reject_mutation_mask = 8'h80;
            6: reject_mutation_mask = 8'h40;
            7: reject_mutation_mask = 8'h08;
            8: reject_mutation_mask = 8'h10;
            default: reject_mutation_mask = 8'h00;
        endcase
    endfunction

    function automatic string reject_mutation_name(input int case_id);
        case (case_id)
            0: reject_mutation_name = "u_body";
            1: reject_mutation_name = "v_body";
            2: reject_mutation_name = "u_tail_valid_bit0";
            3: reject_mutation_name = "u_tail_unused_bit5";
            4: reject_mutation_name = "u_tail_unused_bit7";
            5: reject_mutation_name = "v_last_byte";
            6: reject_mutation_name = "u_before_uv_boundary";
            7: reject_mutation_name = "v_after_uv_boundary";
            8: reject_mutation_name = "salt0_after_vs_boundary";
            9: reject_mutation_name = "salt15_last_byte";
            default: reject_mutation_name = "invalid";
        endcase
    endfunction

    task automatic require_file(input string path);
        int fd;
        begin
            fd = $fopen(path, "r");
            if (fd == 0) $fatal(1, "Cannot open decapsulation vector: %s", path);
            $fclose(fd);
        end
    endtask

    task automatic load_case(input int case_id);
        string base;
        begin
            base = case_dir(case_id);
            require_file({base, "/dseedek.mem"});
            require_file({base, "/dseeddk.mem"});
            require_file({base, "/dsigma.mem"});
            require_file({base, "/ds.mem"});
            require_file({base, "/dct.mem"});
            require_file({base, "/rdct.mem"});
            require_file({base, "/dK.mem"});
            require_file({base, "/rdK.mem"});
            require_file({base, "/ekhashh.mem"});
            require_file({base, "/du.mem"});
            require_file({base, "/rdu.mem"});
            require_file({base, "/dv.mem"});
            require_file({base, "/rdv.mem"});
            $readmemh({base, "/dseedek.mem"}, seed_ek_words);
            $readmemh({base, "/dseeddk.mem"}, seed_dk_words);
            $readmemh({base, "/dsigma.mem"}, sigma_words);
            $readmemh({base, "/ds.mem"}, s_words);
            $readmemh({base, "/dct.mem"}, valid_ct_words);
            $readmemh({base, "/rdct.mem"}, reject_ct_words);
            $readmemh({base, "/dK.mem"}, valid_k_words);
            $readmemh({base, "/rdK.mem"}, reject_k_words);
            $readmemh({base, "/ekhashh.mem"}, hash_h_words);
            $readmemh({base, "/du.mem"}, valid_u_words);
            $readmemh({base, "/rdu.mem"}, reject_u_words);
            $readmemh({base, "/dv.mem"}, valid_v_words);
            $readmemh({base, "/rdv.mem"}, reject_v_words);
            for (int lane = 0; lane < 4; lane++) begin
                seed_ek_in[64*lane +: 64] = seed_ek_words[lane];
                seed_dk_in[64*lane +: 64] = seed_dk_words[lane];
            end
            for (int lane = 0; lane < 2; lane++)
                sigma_in[64*lane +: 64] = sigma_words[lane];
        end
    endtask

    task automatic check_reject_mutation(input int case_id);
        int byte_offset;
        int target_word;
        int target_lane;
        logic [63:0] expected_diff;
        logic [63:0] actual_diff;
        begin
            byte_offset = reject_mutation_byte(case_id);
            target_word = byte_offset / 8;
            target_lane = byte_offset % 8;
            if (byte_offset < 0 || reject_mutation_mask(case_id) == 0)
                $fatal(1, "No FO-reject mutation definition for case=%0d", case_id);
            for (int word = 0; word < CT_WORDS; word++) begin
                expected_diff = '0;
                if (word == target_word)
                    expected_diff[8*target_lane +: 8] = reject_mutation_mask(case_id);
                actual_diff = valid_ct_words[word] ^ reject_ct_words[word];
                if (actual_diff !== expected_diff)
                    $fatal(1, "FO mutation mismatch case=%0d word=%0d got=%016h expected=%016h",
                        case_id, word, actual_diff, expected_diff);
            end
            $display("FO MUTATION CASE %0d name=%s byte=%0d mask=0x%02h: VERIFIED",
                case_id, reject_mutation_name(case_id), byte_offset,
                reject_mutation_mask(case_id));
        end
    endtask

    function automatic logic [63:0] expected_hj_beat(input int beat,
                                                      input bit rejected);
        logic [63:0] raw;
        begin
            if (beat < 4) expected_hj_beat = hash_h_words[beat];
            else if (beat < 6) expected_hj_beat = sigma_words[beat-4];
            else if (beat < 560)
                expected_hj_beat = rejected ? reject_ct_words[beat-6] :
                                              valid_ct_words[beat-6];
            else begin
                raw = rejected ? reject_ct_words[554] : valid_ct_words[554];
                expected_hj_beat = {48'd0, 8'h03, raw[7:0]};
            end
        end
    endfunction

    task automatic check_received_banks(input bit rejected);
        logic [127:0] expected;
        begin
            for (int addr = 0; addr < 138; addr++) begin
                expected = rejected ?
                    {reject_u_words[2*addr+1], reject_u_words[2*addr]} :
                    {valid_u_words[2*addr+1], valid_u_words[2*addr]};
                if (dut.u_seq.u_mem.g_slot[2].u_vec.mem[addr] !== expected)
                    $fatal(1, "received U unpack mismatch addr=%0d", addr);
                expected = rejected ?
                    {reject_v_words[2*addr+1], reject_v_words[2*addr]} :
                    {valid_v_words[2*addr+1], valid_v_words[2*addr]};
                if (dut.u_seq.u_mem.g_slot[3].u_vec.mem[addr] !== expected)
                    $fatal(1, "received V unpack mismatch addr=%0d", addr);
            end
            expected = rejected ? {120'd0, reject_u_words[276][7:0]} :
                                  {120'd0, valid_u_words[276][7:0]};
            if (dut.u_seq.u_mem.g_slot[2].u_vec.mem[138] !== expected)
                $fatal(1, "received U full tail byte was not preserved");
        end
    endtask

    task automatic exercise_decaps_issue_gates;
        begin
            wait (dut.u_seq.state_q == dut.u_seq.DC_MUL_ISSUE);
            force dut.u_seq.r2_valid_q = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.DC_MUL_ISSUE || dut.u_seq.mul_start_q)
                $fatal(1, "decrypt multiplier bypassed support-valid gate");
            force dut.u_seq.r2_valid_q = 1'b1;
            release dut.u_seq.r2_valid_q;

            wait (dut.u_seq.state_q == dut.u_seq.DC_EM_ISSUE);
            force dut.u_seq.product_valid_q = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.DC_EM_ISSUE ||
                dut.u_seq.mem_seq_re || dut.u_seq.xor_result_re)
                $fatal(1, "decrypt em XOR bypassed product-valid gate");
            force dut.u_seq.product_valid_q = 1'b1;
            release dut.u_seq.product_valid_q;

            wait (dut.u_seq.state_q == dut.u_seq.EC_MUL_ISSUE);
            force dut.u_seq.r2_valid_q = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.EC_MUL_ISSUE || dut.u_seq.mul_start_q)
                $fatal(1, "re-encrypt multiplier bypassed r2-valid gate");
            force dut.u_seq.r2_valid_q = 1'b1;
            release dut.u_seq.r2_valid_q;

            wait (dut.u_seq.state_q == dut.u_seq.EC_U_XOR_ISSUE);
            force dut.u_seq.product_valid_q = 1'b0;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.EC_U_XOR_ISSUE ||
                dut.u_seq.mem_compare_re || dut.u_seq.mem_seq_re)
                $fatal(1, "FO U compare bypassed product-valid gate");
            force dut.u_seq.product_valid_q = 1'b1;
            release dut.u_seq.product_valid_q;

            wait (dut.u_seq.state_q == dut.u_seq.EC_V_XOR_ISSUE);
            force dut.u_seq.slot_owner_q[SLOT6] = OWN_MUL;
            @(posedge clk); #1;
            if (dut.u_seq.state_q != dut.u_seq.EC_V_XOR_ISSUE ||
                dut.u_seq.mem_compare_re || dut.u_seq.mem_seq_re)
                $fatal(1, "FO V compare bypassed owner gate");
            force dut.u_seq.slot_owner_q[SLOT6] = OWN_IDLE;
            release dut.u_seq.slot_owner_q[SLOT6];
            issue_gates_tested = 1'b1;
        end
    endtask

    bit active_reject;
    always @(posedge clk) begin
        if (rst_n && decaps_active && dut.u_seq.mem_seq_we &&
            (dut.u_seq.mem_seq_slot == SLOT2 || dut.u_seq.mem_seq_slot == SLOT3))
            $fatal(1, "received ciphertext bank was modified during DECAPS");
        if (rst_n && decaps_active &&
            dut.u_seq.state_q == dut.u_seq.EC_V_XOR_WRITE &&
            dut.u_seq.xor_addr_q == 8'd137 &&
            dut.u_seq.mem_seq_rvalid && dut.u_seq.result_ram_rvalid) begin
            #1;
            if (done)
                $fatal(1, "final FO compare and k_dec selection were not separated by a register stage");
            fo_select_stage_seen = 1'b1;
        end
        if (rst_n && dut.u_seq.state_q == dut.u_seq.DC_HJ_RUN &&
            dut.u_seq.msg_valid && dut.u_seq.msg_ready) begin
            if (dut.u_seq.msg_data !== expected_hj_beat(hj_beats, active_reject))
                $fatal(1, "H_J beat mismatch beat=%0d got=%016h expected=%016h",
                    hj_beats, dut.u_seq.msg_data,
                    expected_hj_beat(hj_beats, active_reject));
            if (hj_beats == 560) begin
                if (dut.u_seq.msg_keep !== 8'h03 || !dut.u_seq.msg_last)
                    $fatal(1, "H_J final beat framing keep=%02h last=%0d",
                        dut.u_seq.msg_keep, dut.u_seq.msg_last);
            end else if (dut.u_seq.msg_keep !== 8'hff || dut.u_seq.msg_last)
                $fatal(1, "H_J premature tail beat=%0d keep=%02h last=%0d",
                    hj_beats, dut.u_seq.msg_keep, dut.u_seq.msg_last);
            hj_beats++;
        end
    end

    task automatic pulse_start_expect_rejected(input string label_text);
        begin
            @(negedge clk);
            start = 1'b1;
            @(posedge clk); #1;
            if (busy || done) $fatal(1, "%s was accepted", label_text);
            @(negedge clk);
            start = 1'b0;
        end
    endtask

    task automatic stream_key(input int words, input int last_at, input bit stalls);
        int waits;
        begin
            for (int word = 0; word < words; word++) begin
                if (stalls && ((word % 11) == 5)) @(posedge clk);
                @(negedge clk);
                key_data = s_words[word];
                key_last = (word == last_at);
                key_valid = 1'b1;
                waits = 0;
                while (!key_ready) begin
                    @(posedge clk); #1;
                    waits++;
                    if (waits > 40) $fatal(1, "key stream stalled at word=%0d", word);
                end
                @(posedge clk); #1;
                @(negedge clk);
                key_valid = 1'b0;
                key_last = 1'b0;
            end
        end
    endtask

    task automatic stream_ct(input bit rejected, input int words,
                             input int last_at, input bit stalls,
                             input bit final_start_collision);
        int waits;
        begin
            for (int word = 0; word < words; word++) begin
                if (stalls && ((word % 13) == 7)) repeat (2) @(posedge clk);
                @(negedge clk);
                ct_data = rejected ? reject_ct_words[word] : valid_ct_words[word];
                ct_last = (word == last_at);
                ct_valid = 1'b1;
                start = final_start_collision && (word == words-1);
                waits = 0;
                while (!ct_ready) begin
                    @(posedge clk); #1;
                    waits++;
                    if (waits > 40) $fatal(1, "ct stream stalled at word=%0d", word);
                end
                @(posedge clk); #1;
                if (start && (busy || done))
                    $fatal(1, "final ciphertext beat/start collision accepted start");
                @(negedge clk);
                ct_valid = 1'b0;
                ct_last = 1'b0;
                start = 1'b0;
            end
        end
    endtask

    task automatic start_decaps_with_stream_collision;
        begin
            @(negedge clk);
            start = 1'b1;
            ct_valid = 1'b1;
            ct_data = 64'h0123_4567_89ab_cdef;
            @(posedge clk); #1;
            if (!busy || ct_ready || key_ready)
                $fatal(1, "loaded DECAPS start did not backpressure new input streams");
            @(negedge clk);
            start = 1'b0;
            ct_valid = 1'b0;
        end
    endtask

    task automatic exercise_ciphertext_priority;
        begin
            @(negedge clk);
            key_valid = 1'b1;
            key_data = s_words[0];
            ct_valid = 1'b1;
            ct_data = valid_ct_words[0];
            #1;
            if (!ct_ready || key_ready)
                $fatal(1, "ciphertext did not have idle arbitration priority");
            @(posedge clk); #1;
            @(negedge clk);
            key_valid = 1'b0;
            ct_valid = 1'b0;
            ct_last = 1'b0;
            // End the one-beat partial ciphertext frame explicitly.
            ct_valid = 1'b1;
            ct_last = 1'b1;
            ct_data = valid_ct_words[1];
            @(posedge clk); #1;
            @(negedge clk);
            ct_valid = 1'b0;
            ct_last = 1'b0;
        end
    endtask

    task automatic compare_key(input bit rejected, input int case_id);
        logic [63:0] expected;
        begin
            for (int lane = 0; lane < 4; lane++) begin
                expected = rejected ? reject_k_words[lane] : valid_k_words[lane];
                if (k_out[64*lane +: 64] !== expected)
                    $fatal(1, "DECAPS K mismatch case=%0d reject=%0d lane=%0d got=%016h expected=%016h",
                        case_id, rejected, lane, k_out[64*lane +: 64], expected);
            end
        end
    endtask

    task automatic run_case(input int case_id, input bit rejected,
                            input bit framing_tests);
        int cycles;
        int hash_cycles;
        int support_cycles;
        int mul_cycles;
        int codec_cycles;
        int vector_cycles;
        begin
            load_case(case_id);
            if (rejected) check_reject_mutation(case_id);
            mode = DECAPS;
            active_reject = rejected;
            hj_beats = 0;
            if (framing_tests) begin
                stream_key(9, 8, 1'b1);
                stream_ct(1'b0, 8, 7, 1'b1, 1'b0);
                pulse_start_expect_rejected("early key/ciphertext last");
                stream_key(KEY_WORDS, -1, 1'b1);
                pulse_start_expect_rejected("missing key last");
                stream_key(KEY_WORDS, KEY_WORDS-1, 1'b1);
                stream_ct(1'b0, CT_WORDS, -1, 1'b1, 1'b0);
                pulse_start_expect_rejected("missing ciphertext last");
            end else begin
                stream_key(KEY_WORDS, KEY_WORDS-1, 1'b1);
            end
            stream_ct(rejected, CT_WORDS, CT_WORDS-1, 1'b1, 1'b1);
            check_received_banks(rejected);
            fo_select_stage_seen = 1'b0;
            decaps_active = 1'b1;
            start_decaps_with_stream_collision();

            cycles = 0;
            hash_cycles = 0;
            support_cycles = 0;
            mul_cycles = 0;
            codec_cycles = 0;
            vector_cycles = 0;
            while (!done && cycles < MAX_CYCLES) begin
                @(posedge clk); #1;
                cycles++;
                case (dut.u_seq.state_q)
                    dut.u_seq.DC_HH_RUN,
                    dut.u_seq.DC_HJ_RUN,
                    dut.u_seq.DC_G_START,
                    dut.u_seq.EC_G_RUN,
                    dut.u_seq.EC_H_RUN:
                        hash_cycles++;
                    dut.u_seq.DC_Y_PREP,
                    dut.u_seq.DC_Y_SAMPLE,
                    dut.u_seq.DC_Y_COPY,
                    dut.u_seq.DC_Y_STOP,
                    dut.u_seq.EC_R2_SAMPLE,
                    dut.u_seq.EC_R2_COPY,
                    dut.u_seq.EC_E_SAMPLE,
                    dut.u_seq.EC_R1_SAMPLE,
                    dut.u_seq.EC_R1_STOP:
                        support_cycles++;
                    dut.u_seq.DC_MUL_ISSUE,
                    dut.u_seq.DC_MUL_RUN,
                    dut.u_seq.EC_MUL_ISSUE,
                    dut.u_seq.EC_MUL_RUN:
                        mul_cycles++;
                    dut.u_seq.DC_CODEC_START,
                    dut.u_seq.DC_CODEC_FEED,
                    dut.u_seq.EC_CODEC_WAIT:
                        codec_cycles++;
                    default:
                        vector_cycles++;
                endcase
                if (!done && !busy)
                    $fatal(1, "busy dropped before DECAPS done case=%0d reject=%0d", case_id, rejected);
            end
            if (!done || cycles >= MAX_CYCLES)
                $fatal(1, "DECAPS cycle gate failed case=%0d reject=%0d cycles=%0d state=%0d",
                    case_id, rejected, cycles, dut.u_seq.state_q);
            compare_key(rejected, case_id);
            if (hj_beats != 561)
                $fatal(1, "H_J beat count=%0d expected=561", hj_beats);
            if (dut.u_seq.fo_mismatch_q !== rejected)
                $fatal(1, "FO mismatch accumulator got=%0d expected=%0d",
                    dut.u_seq.fo_mismatch_q, rejected);
            if (!fo_select_stage_seen)
                $fatal(1, "final FO decision register stage was not exercised");
            if (rejected) begin
                if (cycles > max_reject_cycles) max_reject_cycles = cycles;
            end else if (cycles > max_valid_cycles) max_valid_cycles = cycles;
            @(posedge clk); #1;
            decaps_active = 1'b0;
            if (done) $fatal(1, "DECAPS done was not one cycle");
            $display("DECAPS FAST CASE %0d %s: PASSED cycles=%0d hash=%0d support=%0d mul=%0d codec=%0d vector=%0d",
                case_id, rejected ? "REJECT" : "VALID", cycles, hash_cycles,
                support_cycles, mul_cycles, codec_cycles, vector_cycles);
        end
    endtask

    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        load_case(0);
        exercise_ciphertext_priority();
        fork
            exercise_decaps_issue_gates();
            run_case(0, 1'b0, 1'b0);
        join
        if (!issue_gates_tested) $fatal(1, "DECAPS issue gates were not tested");
        for (int case_id = 0; case_id < 10; case_id++) begin
            run_case(case_id, 1'b0, case_id == 0);
            run_case(case_id, 1'b1, 1'b0);
        end
        $display("HQC FAST DECAPS: 10/10 VALID + 10/10 REJECT PASSED max_valid=%0d max_reject=%0d",
            max_valid_cycles, max_reject_cycles);
        $display("FO MUTATION COVERAGE: u_body,v_body,u_tail_valid_bit0,u_tail_unused_bit5,u_tail_unused_bit7,v_last_byte,u_before_uv_boundary,v_after_uv_boundary,salt0_after_vs_boundary,salt15_last_byte");
        $finish;
    end
endmodule
