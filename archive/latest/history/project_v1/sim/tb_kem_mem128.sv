`timescale 1ns/1ps

module tb_kem_mem128;
    import hqc_kem_pkg::*;
    localparam int WORDS = 139;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    mem_owner_e owner = OWN_IDLE;
    vec_slot_e seq_slot = SLOT0;
    logic [7:0] seq_addr = '0;
    logic seq_we = 1'b0;
    logic seq_re = 1'b0;
    logic [127:0] seq_wdata = '0;
    logic [127:0] seq_rdata;
    logic seq_rvalid;

    vec_slot_e result_slot = SLOT6;
    logic [7:0] result_addr = '0;
    logic result_re = 1'b0;
    logic [127:0] result_rdata;
    logic result_rvalid;

    vec_slot_e compare_slot = SLOT0;
    logic [7:0] compare_addr = '0;
    logic compare_re = 1'b0;
    logic [127:0] compare_rdata;
    logic compare_rvalid;

    vec_slot_e mul_slot = SLOT0;
    logic mul_prepare = 1'b0;
    logic mul_ready;
    logic [7:0] mul_bank_re = '0;
    logic [5:0] mul_bank_row [0:7];
    wire [127:0] mul_bank_rdata [0:7];
    logic [7:0] mul_bank_rvalid;
    logic owner_conflict;
    logic [6:0] slot_loaded;
    logic key_stream_valid = 1'b0;
    logic key_stream_ready;
    logic ct_stream_valid = 1'b0;
    logic ct_stream_ready;

    logic key_in_valid = 1'b0, key_in_ready, key_in_last = 1'b0;
    logic [63:0] key_in_data = '0;
    logic [7:0] key_in_keep = '0;
    logic key_word_valid, key_word_ready, key_word_last, key_loaded, key_abort;
    logic [127:0] key_word_data;
    logic [15:0] key_word_keep;
    logic key_out_valid, key_out_ready = 1'b0, key_out_last;
    logic [63:0] key_out_data;
    logic [7:0] key_out_keep;

    logic ct_in_valid = 1'b0, ct_in_ready, ct_in_last = 1'b0;
    logic [63:0] ct_in_data = '0;
    logic [7:0] ct_in_keep = '0;
    logic ct_word_valid, ct_word_ready, ct_word_last, ct_loaded, ct_abort;
    logic [127:0] ct_word_data;
    logic [15:0] ct_word_keep;
    logic ct_out_valid, ct_out_ready = 1'b0, ct_out_last;
    logic [63:0] ct_out_data;
    logic [7:0] ct_out_keep;

    logic early_valid = 1'b0, early_ready, early_last = 1'b0, early_loaded, early_abort;
    logic missing_valid = 1'b0, missing_ready, missing_last = 1'b0, missing_loaded, missing_abort;

    int key_out_count = 0;
    int ct_out_count = 0;

    hqc_kem_mem128 #(.IMMUTABLE_V_DUAL_READ(1)) dut (
        .clk, .rst, .owner,
        .seq_slot, .seq_addr, .seq_we, .seq_re, .seq_wdata, .seq_rdata, .seq_rvalid,
        .result_slot, .result_addr, .result_re, .result_rdata, .result_rvalid,
        .compare_slot, .compare_addr, .compare_re, .compare_rdata, .compare_rvalid,
        .mul_slot, .mul_prepare, .mul_ready, .mul_bank_re, .mul_bank_row,
        .mul_bank_rdata, .mul_bank_rvalid, .owner_conflict, .slot_loaded,
        .key_stream_valid, .key_stream_ready, .ct_stream_valid, .ct_stream_ready
    );

    hqc_stream64_pack128 #(.OBJECT_BYTES(2209)) u_key_pack (
        .clk, .rst, .in_valid(key_in_valid), .in_ready(key_in_ready),
        .in_data(key_in_data), .in_keep(key_in_keep), .in_last(key_in_last),
        .out_valid(key_word_valid), .out_ready(key_word_ready), .out_data(key_word_data),
        .out_keep(key_word_keep), .out_last(key_word_last), .object_loaded(key_loaded),
        .object_abort(key_abort)
    );
    hqc_stream128_unpack64 #(.OBJECT_BYTES(2209)) u_key_unpack (
        .clk, .rst, .in_valid(key_word_valid), .in_ready(key_word_ready),
        .in_data(key_word_data), .in_keep(key_word_keep), .in_last(key_word_last),
        .out_valid(key_out_valid), .out_ready(key_out_ready), .out_data(key_out_data),
        .out_keep(key_out_keep), .out_last(key_out_last)
    );
    hqc_stream64_pack128 #(.OBJECT_BYTES(4433)) u_ct_pack (
        .clk, .rst, .in_valid(ct_in_valid), .in_ready(ct_in_ready),
        .in_data(ct_in_data), .in_keep(ct_in_keep), .in_last(ct_in_last),
        .out_valid(ct_word_valid), .out_ready(ct_word_ready), .out_data(ct_word_data),
        .out_keep(ct_word_keep), .out_last(ct_word_last), .object_loaded(ct_loaded),
        .object_abort(ct_abort)
    );
    hqc_stream128_unpack64 #(.OBJECT_BYTES(4433)) u_ct_unpack (
        .clk, .rst, .in_valid(ct_word_valid), .in_ready(ct_word_ready),
        .in_data(ct_word_data), .in_keep(ct_word_keep), .in_last(ct_word_last),
        .out_valid(ct_out_valid), .out_ready(ct_out_ready), .out_data(ct_out_data),
        .out_keep(ct_out_keep), .out_last(ct_out_last)
    );
    hqc_stream64_pack128 #(.OBJECT_BYTES(16)) u_early_pack (
        .clk, .rst, .in_valid(early_valid), .in_ready(early_ready),
        .in_data(64'h1), .in_keep(8'hff), .in_last(early_last),
        .out_valid(), .out_ready(1'b1), .out_data(), .out_keep(), .out_last(),
        .object_loaded(early_loaded), .object_abort(early_abort)
    );
    hqc_stream64_pack128 #(.OBJECT_BYTES(16)) u_missing_pack (
        .clk, .rst, .in_valid(missing_valid), .in_ready(missing_ready),
        .in_data(64'h2), .in_keep(8'hff), .in_last(missing_last),
        .out_valid(), .out_ready(1'b1), .out_data(), .out_keep(), .out_last(),
        .object_loaded(missing_loaded), .object_abort(missing_abort)
    );

    always @(negedge clk) begin
        key_out_ready = $urandom_range(0, 1);
        ct_out_ready = $urandom_range(0, 1);
        if (key_out_valid && key_out_ready) begin
            if (key_out_data !== (64'h4b45590000000000 + key_out_count)) $fatal(1, "key unpack data mismatch at beat %0d", key_out_count);
            if (key_out_keep !== ((key_out_count == 276) ? 8'h01 : 8'hff)) $fatal(1, "key unpack keep mismatch at beat %0d", key_out_count);
            if (key_out_last !== (key_out_count == 276)) $fatal(1, "key unpack last mismatch at beat %0d", key_out_count);
            key_out_count = key_out_count + 1;
        end
        if (ct_out_valid && ct_out_ready) begin
            if (ct_out_data !== (64'h4354000000000000 + ct_out_count)) $fatal(1, "ciphertext unpack data mismatch at beat %0d", ct_out_count);
            if (ct_out_keep !== ((ct_out_count == 554) ? 8'h01 : 8'hff)) $fatal(1, "ciphertext unpack keep mismatch at beat %0d", ct_out_count);
            if (ct_out_last !== (ct_out_count == 554)) $fatal(1, "ciphertext unpack last mismatch at beat %0d", ct_out_count);
            ct_out_count = ct_out_count + 1;
        end
    end

    function automatic logic [127:0] pattern(input int slot, input int addr);
        pattern = {32'hc0de0000 | slot, 32'hface0000 | addr,
                   32'h12340000 | slot, 32'h56780000 | addr};
    endfunction

    function automatic logic [127:0] stored_pattern(input int slot, input int addr);
        if (addr == WORDS-1)
            stored_pattern = {123'b0, pattern(slot, addr)[4:0]};
        else
            stored_pattern = pattern(slot, addr);
    endfunction

    task automatic seq_write(input int slot, input int addr, input logic [127:0] data);
        begin
            owner = OWN_SEQ;
            seq_slot = vec_slot_e'(slot);
            seq_addr = addr[7:0];
            seq_wdata = data;
            seq_we = 1'b1;
            @(posedge clk);
            #1 seq_we = 1'b0;
        end
    endtask

    task automatic check_immutable_v_dual_read;
        // Same row first, then different rows in the same bank.
        for (int n = 0; n < 2; n++) begin
            @(negedge clk);
            owner = OWN_HASH;
            seq_slot = SLOT3;
            seq_addr = 8'd129;
            seq_re = 1'b1;
            compare_slot = SLOT3;
            compare_addr = n == 0 ? 8'd129 : 8'd137;
            compare_re = 1'b1;
            #1;
            if (owner_conflict) $fatal(1, "immutable V read pair was rejected");
            @(posedge clk);
            #1;
            seq_re = 1'b0;
            compare_re = 1'b0;
            @(posedge clk);
            #1;
            if (!seq_rvalid || !compare_rvalid ||
                seq_rdata !== pattern(3, 129) ||
                compare_rdata !== pattern(3, n == 0 ? 129 : 137))
                $fatal(1, "immutable V dual-read data mismatch");
        end
        // Check combinational rejection without committing the illegal write.
        @(negedge clk);
        seq_we = 1'b1;
        compare_re = 1'b1;
        #1;
        if (!owner_conflict) $fatal(1, "immutable V write conflict was not rejected");
        seq_we = 1'b0;
        compare_re = 1'b0;
        owner = OWN_SEQ;
    endtask

    task automatic check_parallel_compare_port;
        begin
            owner = OWN_SEQ;
            seq_slot = SLOT0;
            seq_addr = 8'd5;
            seq_re = 1'b1;
            compare_slot = SLOT2;
            compare_addr = 8'd6;
            compare_re = 1'b1;
            @(posedge clk);
            #1 seq_re = 1'b0;
            compare_re = 1'b0;
            if (seq_rvalid || compare_rvalid)
                $fatal(1, "parallel reads bypassed the registered command boundary");
            @(posedge clk);
            #1;
            if (!seq_rvalid || seq_rdata !== pattern(0, 5))
                $fatal(1, "parallel sequencer read mismatch");
            if (!compare_rvalid || compare_rdata !== pattern(2, 6))
                $fatal(1, "parallel compare read mismatch");
            if (owner_conflict) $fatal(1, "different-slot parallel reads reported a conflict");
            @(posedge clk);
            #1;
            if (seq_rvalid || compare_rvalid)
                $fatal(1, "parallel read valid persisted without a request");

            $assertoff(0, dut);
            seq_slot = SLOT2;
            seq_addr = 8'd7;
            seq_re = 1'b1;
            compare_slot = SLOT2;
            compare_addr = 8'd8;
            compare_re = 1'b1;
            #1;
            if (!owner_conflict) $fatal(1, "same-slot sequencer/compare collision was not rejected");
            @(posedge clk);
            #1 seq_re = 1'b0;
            compare_re = 1'b0;
            @(posedge clk);
            #1;
            if (!seq_rvalid || compare_rvalid)
                $fatal(1, "same-slot collision did not preserve sequencer ownership");
            $asserton(0, dut);
        end
    endtask

    task automatic seq_read_check(input int slot, input int addr, input logic [127:0] expected);
        begin
            owner = OWN_SEQ;
            seq_slot = vec_slot_e'(slot);
            seq_addr = addr[7:0];
            seq_re = 1'b1;
            @(posedge clk);
            #1 seq_re = 1'b0;
            if (seq_rvalid) $fatal(1, "seq read at slot %0d address %0d bypassed the command register", slot, addr);
            @(posedge clk);
            #1;
            if (!seq_rvalid) $fatal(1, "seq read at slot %0d address %0d was not valid after two cycles", slot, addr);
            if (seq_rdata !== expected) $fatal(1, "seq read mismatch slot %0d address %0d", slot, addr);
            @(posedge clk);
            #1;
            if (seq_rvalid) $fatal(1, "seq valid persisted without a request");
        end
    endtask

    task automatic check_all_slots;
        int slot;
        int addr;
        begin
            for (slot = 0; slot < 7; slot++)
                for (addr = 0; addr < WORDS; addr++)
                    seq_write(slot, addr, pattern(slot, addr));

            for (slot = 0; slot < 7; slot++)
                for (addr = 0; addr < WORDS-1; addr++)
                    seq_read_check(slot, addr, pattern(slot, addr));

            // A dense polynomial has 17669 bits.  The final word exposes five bits.
            seq_read_check(SLOT0, WORDS-1, {123'b0, pattern(SLOT0, WORDS-1)[4:0]});
            if (slot_loaded !== 7'b1111111) $fatal(1, "not every written slot was marked loaded");
        end
    endtask

    task automatic check_read_first;
        logic [127:0] old_value;
        logic [127:0] new_value;
        begin
            old_value = pattern(1, 7);
            new_value = 128'hffff_ffff_ffff_ffff_ffff_ffff_ffff_ffff;
            seq_write(1, 7, old_value);
            owner = OWN_SEQ;
            seq_slot = SLOT1;
            seq_addr = 8'd7;
            seq_wdata = new_value;
            seq_we = 1'b1;
            seq_re = 1'b1;
            @(posedge clk);
            #1 seq_we = 1'b0;
            seq_re = 1'b0;
            if (seq_rvalid) $fatal(1, "same-address read/write bypassed the command register");
            @(posedge clk);
            #1;
            if (!seq_rvalid || seq_rdata !== old_value) $fatal(1, "same-address read/write was not read-first");
            seq_read_check(1, 7, new_value);
        end
    endtask

    task automatic check_owner_exclusion;
        begin
            $assertoff(0, dut);
            owner = OWN_MUL;
            seq_slot = SLOT0;
            seq_addr = 8'd0;
            seq_re = 1'b1;
            @(posedge clk);
            #1;
            if (!owner_conflict || seq_rvalid) $fatal(1, "sequencer was not excluded by multiplier ownership");
            seq_re = 1'b0;

            owner = OWN_READ;
            result_slot = SLOT6;
            result_addr = 8'd0;
            result_re = 1'b1;
            @(posedge clk);
            #1;
            if (!result_rvalid || result_rdata !== pattern(6, 0)) $fatal(1, "result read owner failed");
            result_re = 1'b0;
            $asserton(0, dut);
        end
    endtask

    function automatic logic extended_pattern_bit(input int ext_bit);
        int ring_bit;
        begin
            if (ext_bit >= 2*17669) begin
                extended_pattern_bit = 1'b0;
            end else begin
                ring_bit = ext_bit;
                if (ring_bit >= 17669) ring_bit = ring_bit - 17669;
                extended_pattern_bit =
                    stored_pattern(2, ring_bit >> 7)[ring_bit & 127];
            end
        end
    endfunction

    function automatic logic [127:0] extended_pattern_word(input int ext_addr);
        logic [127:0] value;
        begin
            for (int bit_idx = 0; bit_idx < 128; bit_idx++)
                value[bit_idx] =
                    extended_pattern_bit(ext_addr*128 + bit_idx);
            extended_pattern_word = value;
        end
    endfunction

    task automatic check_multiplier_views;
        int prepare_cycles;
        int bank;
        begin
            owner = OWN_SEQ;
            mul_slot = SLOT2;
            mul_prepare = 1'b1;
            @(posedge clk);
            #1 mul_prepare = 1'b0;
            prepare_cycles = 0;
            while (!mul_ready) begin
                @(posedge clk);
                #1 prepare_cycles = prepare_cycles + 1;
            end
            if (prepare_cycles > 2)
                $fatal(1, "direct multiplier selection took %0d cycles",
                       prepare_cycles);

            owner = OWN_MUL;
            for (int word_addr = 0; word_addr < WORDS; word_addr++) begin
                bank = word_addr & 7;
                mul_bank_re = '0;
                mul_bank_row[bank] = word_addr >> 3;
                mul_bank_re[bank] = 1'b1;
                @(posedge clk);
                #1 mul_bank_re = '0;
                if (!mul_bank_rvalid[bank])
                    $fatal(1, "multiplier bank %0d response missing", bank);
                if (mul_bank_rdata[bank] !== pattern(2, word_addr))
                    $fatal(1, "multiplier canonical word %0d mismatch",
                           word_addr);
            end
            @(posedge clk);
            #1;
            if (mul_bank_rvalid !== '0)
                $fatal(1, "multiplier bank valid persisted");
        end
    endtask

    task automatic check_scalar_multiply_overlap;
        begin
            owner = OWN_SEQ;
            mul_slot = SLOT0;
            mul_prepare = 1'b1;
            @(posedge clk);
            #1 mul_prepare = 1'b0;
            if (!mul_ready) $fatal(1, "overlap operand not prepared");

            owner = OWN_SEQ_MUL;
            for (int row = 0; row < 17; row++) begin
                seq_slot = SLOT5;
                seq_addr = row;
                seq_wdata = pattern(5, row) ^ 128'h1234;
                seq_we = 1'b1;
                seq_re = 1'b1;
                mul_bank_re = 8'hff;
                for (int bank = 0; bank < 8; bank++) mul_bank_row[bank] = row;
                #1;
                if (owner_conflict) $fatal(1, "legal A/B overlap rejected");
                @(posedge clk);
                #1;
                for (int bank = 0; bank < 8; bank++) begin
                    if (!mul_bank_rvalid[bank] ||
                        mul_bank_rdata[bank] !== pattern(0, row*8+bank))
                        $fatal(1, "overlap B read mismatch bank=%0d row=%0d", bank, row);
                end
                seq_we = 1'b0;
                seq_re = 1'b0;
                mul_bank_re = '0;
                @(posedge clk);
                #1;
                if (!seq_rvalid || seq_rdata !== pattern(5, row))
                    $fatal(1, "overlap A read-first mismatch row=%0d", row);
                @(posedge clk);
                #1;
                if (seq_rvalid || |mul_bank_rvalid)
                    $fatal(1, "overlap response valid persisted");
            end
            owner = OWN_SEQ;
            for (int row = 0; row < 17; row++)
                seq_read_check(5, row, pattern(5, row) ^ 128'h1234);
            $display("KEM MEM128 SCALAR/MULTIPLY OVERLAP: PASSED");
        end
    endtask

    task automatic check_request_scoped_valids;
        begin
            owner = OWN_SEQ;
            seq_slot = SLOT0;
            seq_addr = 8'd3;
            seq_re = 1'b1;
            @(posedge clk);
            #1 seq_re = 1'b0;
            if (seq_rvalid) $fatal(1, "seq response bypassed the registered request");
            @(posedge clk);
            #1;
            if (!seq_rvalid || seq_rdata !== pattern(0, 3)) $fatal(1, "seq response did not follow its accepted request");
            @(posedge clk);
            #1;
            if (seq_rvalid) $fatal(1, "seq valid was not request-scoped");

            owner = OWN_READ;
            result_slot = SLOT6;
            result_addr = 8'd4;
            result_re = 1'b1;
            @(posedge clk);
            #1 result_re = 1'b0;
            if (!result_rvalid || result_rdata !== pattern(6, 4)) $fatal(1, "result response did not follow its accepted request");
            @(posedge clk);
            #1;
            if (result_rvalid) $fatal(1, "result valid was not request-scoped");
        end
    endtask

    task automatic check_registered_command_boundary;
        begin
            owner = OWN_HASH;
            seq_slot = SLOT0;
            seq_addr = 8'd9;
            seq_re = 1'b1;
            @(posedge clk);
            #1 seq_re = 1'b0;
            if (seq_rvalid)
                $fatal(1, "seq response bypassed the registered memory command boundary");
            @(posedge clk);
            #1;
            if (!seq_rvalid || seq_rdata !== pattern(0, 9))
                $fatal(1, "registered seq response was not returned after two cycles");
            @(posedge clk);
            #1;
            if (seq_rvalid)
                $fatal(1, "registered seq response valid persisted without a request");
        end
    endtask

    task automatic check_copy_traffic_valids;
        int i;
        begin
            owner = OWN_SEQ;
            mul_slot = SLOT1;
            mul_prepare = 1'b1;
            @(posedge clk);
            #1 mul_prepare = 1'b0;
            for (i = 0; i < 8; i++) begin
                @(posedge clk);
                #1;
                if (seq_rvalid || result_rvalid) $fatal(1, "copy traffic spuriously asserted sequencer/result valid");
            end
            while (!mul_ready) @(posedge clk);
        end
    endtask

    task automatic check_prepare_owner_conflict;
        begin
            $assertoff(0, dut);
            owner = OWN_MUL;
            mul_prepare = 1'b1;
            #1;
            if (!owner_conflict) $fatal(1, "mul_prepare outside the sequencer owner was not reported as a conflict");
            @(posedge clk);
            #1 mul_prepare = 1'b0;
            $asserton(0, dut);
        end
    endtask

    task automatic drive_key_object;
        int i;
        begin
            for (i = 0; i < 277; i++) begin
                while (!key_in_ready) @(negedge clk);
                key_in_data = 64'h4b45590000000000 + i;
                key_in_keep = (i == 276) ? 8'h01 : 8'hff;
                key_in_last = (i == 276);
                key_in_valid = 1'b1;
                @(posedge clk);
                #1 key_in_valid = 1'b0;
            end
            while (key_out_count != 277) @(negedge clk);
            if (!key_loaded || key_abort) $fatal(1, "2,209-byte key stream did not load cleanly");
        end
    endtask

    task automatic drive_ct_object;
        int i;
        begin
            for (i = 0; i < 555; i++) begin
                while (!ct_in_ready) @(negedge clk);
                ct_in_data = 64'h4354000000000000 + i;
                ct_in_keep = (i == 554) ? 8'h01 : 8'hff;
                ct_in_last = (i == 554);
                ct_in_valid = 1'b1;
                @(posedge clk);
                #1 ct_in_valid = 1'b0;
            end
            while (ct_out_count != 555) @(negedge clk);
            if (!ct_loaded || ct_abort) $fatal(1, "4,433-byte ciphertext stream did not load cleanly");
        end
    endtask

    task automatic check_ciphertext_priority;
        begin
            owner = OWN_LOAD;
            key_stream_valid = 1'b1;
            ct_stream_valid = 1'b1;
            #1;
            if (!ct_stream_ready || key_stream_ready) $fatal(1, "ciphertext did not win simultaneous stream arbitration");
            key_stream_valid = 1'b0;
            ct_stream_valid = 1'b0;
        end
    endtask

    task automatic check_stream_abort;
        begin
            while (!early_ready) @(negedge clk);
            early_last = 1'b1;
            early_valid = 1'b1;
            @(posedge clk);
            #1 early_valid = 1'b0;
            if (!early_abort || early_loaded) $fatal(1, "early last did not abort the object");

            while (!missing_ready) @(negedge clk);
            missing_valid = 1'b1;
            @(posedge clk);
            #1 missing_valid = 1'b0;
            while (!missing_ready) @(negedge clk);
            missing_valid = 1'b1;
            @(posedge clk);
            #1 missing_valid = 1'b0;
            if (!missing_abort || missing_loaded) $fatal(1, "missing last did not abort the object");
        end
    endtask

    initial begin
        for (int bank = 0; bank < 8; bank++) mul_bank_row[bank] = '0;
        repeat (2) @(posedge clk);
        rst = 1'b0;
        check_all_slots();
        check_registered_command_boundary();
        check_read_first();
        check_owner_exclusion();
        check_request_scoped_valids();
        check_parallel_compare_port();
        check_immutable_v_dual_read();
        check_multiplier_views();
        check_copy_traffic_valids();
        check_prepare_owner_conflict();
        check_scalar_multiply_overlap();
        check_ciphertext_priority();
        fork
            drive_key_object();
            drive_ct_object();
        join
        check_stream_abort();
        $display("KEM MEM128 TEST: PASSED");
        $finish;
    end
endmodule
