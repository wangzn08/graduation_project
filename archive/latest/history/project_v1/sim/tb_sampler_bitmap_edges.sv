`timescale 1ns/1ps
module tb_sampler_bitmap_edges;
    import hqc_kem_pkg::*;
    logic clk = 0;
    always #5 clk = ~clk;
    logic rst_n = 0, start = 0;
    samp_e stype;
    logic [6:0] weight = 75;
    logic [63:0] rand_data;
    logic rand_valid = 0, rand_last, rand_ready;
    logic [3:0] idx_re = 0, idx_rvalid;
    logic [27:0] idx_raddr_flat = 0;
    logic [59:0] idx_rdata_flat;
    logic [15:0] rand_bytes_used;
    logic busy, done;
`ifdef HQC_DENSE_SUPPORT
    logic dense_re = 0;
    logic [7:0] dense_addr = 0;
    wire [127:0] dense_data;
    wire dense_valid;
`endif
    byte unsigned bytes_in [0:2047];
    int expected [0:74];
    bit [17668:0] dense;
    int length, consumed;

    hqc_sampler_fast #(.RANGE_PIPELINE(1), .BITMAP(1)) dut (.*);

    task automatic append24(input int value);
        for (int b = 0; b < 3; b++) bytes_in[length++] = 8'(value >> (8*b));
    endtask

    task automatic build(input int test_id);
        longint unsigned value, product, target;
        int candidate, count;
        bit duplicate;
        length = 0;
        dense = '0;
        stype = (test_id < 6 || test_id >= 11) ? S_SUPPORT2 : S_SUPPORT1;
        weight = (test_id == 9 || test_id == 11) ? 1 :
                 (test_id == 10 || test_id == 12) ? 2 : 75;
        if (stype == S_SUPPORT2) begin
            for (int i = 0; i < weight; i++) begin
                case (test_id)
                    0: value = 64'hffffffff;
                    1: value = 0;
                    2: value = 64'hffffffff * (i & 1);
                    default: begin
                        target = test_id == 3 ? 128 : test_id == 4 ? 127 : 17668;
                        if (target < i) target = i;
                        value = (((target-i) << 32) + (17669-i-1))/(17669-i);
                    end
                endcase
                for (int b = 0; b < 4; b++) bytes_in[length++] = 8'(value >> (8*b));
                product = value * (17669-i);
                expected[i] = i + int'(product >> 32);
            end
            for (int i = int'(weight)-2; i >= 0; i--) begin
                duplicate = 0;
                for (int j = i+1; j < weight; j++)
                    duplicate |= expected[i] == expected[j];
                if (duplicate) expected[i] = i;
            end
            consumed = length;
        end else begin
            append24(16767881);
            append24(16767882);
            append24(16777215);
            for (int i = 0; i < 24; i++) append24(test_id == 7 ? 17668 : 128);
            append24(0); append24(63); append24(64); append24(127);
            append24(128); append24(129); append24(17668);
            for (int i = 0; i < 90; i++) append24((i*257+63)%17669);
            count = 0;
            consumed = 0;
            while (count < weight) begin
                candidate = int'(bytes_in[consumed]) | (int'(bytes_in[consumed+1]) << 8) |
                            (int'(bytes_in[consumed+2]) << 16);
                consumed += 3;
                if (candidate < 16767881) begin
                    candidate %= 17669;
                    duplicate = 0;
                    for (int j = 0; j < count; j++) duplicate |= expected[j] == candidate;
                    if (!duplicate) expected[count++] = candidate;
                end
            end
        end
        for (int i = 0; i < weight; i++) dense[expected[i]] = 1;
        for (int i = length; i < ((length+7)/8)*8; i++) bytes_in[i] = 0;
    endtask

    task automatic launch;
        @(negedge clk); start = 1;
        @(negedge clk); start = 0;
    endtask

    task automatic drive(input int cursor, input int cycle);
        rand_valid = cursor*8 < length && cycle%5 != 0;
        rand_last = cursor == (length+7)/8-1;
        rand_data = 0;
        if (cursor*8 < length)
            for (int b = 0; b < 8; b++) rand_data[8*b +: 8] = bytes_in[cursor*8+b];
    endtask

    task automatic run_case(input int test_id, input bit abort_first);
        int cursor, cycles;
        bit fire, aborted;
`ifdef HQC_DENSE_SUPPORT
        logic [127:0] expected_word;
`else
        logic [63:0] expected_word;
`endif
        build(test_id);
        if (abort_first) begin
            launch();
            cursor = 0; cycles = 0; aborted = 0;
            while (!aborted && !done && cycles < 5000) begin
                @(negedge clk);
                drive(cursor, cycles);
                if (dut.state_q == dut.SA_BM_COMMIT && dut.bitmap_target_q >= 128) begin
                    rst_n = 0; rand_valid = 0; aborted = 1;
                end
                #1; fire = rand_valid && rand_ready;
                @(posedge clk); #1;
                if (fire) cursor++;
                cycles++;
            end
            if (!aborted) $fatal(1, "Did not reach bitmap reset coverage");
            repeat (3) @(negedge clk);
            rst_n = 1;
        end
        launch();
        cursor = 0; cycles = 0;
        while (!done && cycles < 10000) begin
            @(negedge clk); drive(cursor, cycles);
            #1; fire = rand_valid && rand_ready;
            @(posedge clk); #1;
            if (fire) cursor++;
            cycles++;
        end
        if (!done) $fatal(1, "Bitmap timeout");
        @(negedge clk); rand_valid = 0;
        if (rand_bytes_used != consumed)
            $fatal(1, "Byte consumption test=%0d got=%0d expected=%0d", test_id, rand_bytes_used, consumed);
        for (int base = 0; base < weight; base += 4) begin
            idx_re = 0;
            for (int lane = 0; lane < 4; lane++) begin
                idx_raddr_flat[7*lane +: 7] = 7'(base+lane);
                if (base+lane < weight) idx_re[lane] = 1;
            end
            @(posedge clk); #1;
            if (idx_rvalid !== idx_re) $fatal(1, "Bitmap idx valid");
            for (int lane = 0; lane < 4; lane++)
                if (idx_re[lane] && idx_rdata_flat[15*lane +: 15] !== 15'(expected[base+lane]))
                    $fatal(1, "Bitmap index test=%0d index=%0d", test_id, base+lane);
            @(negedge clk);
        end
        idx_re = 0;
        if (dut.bitmap_low_q !== dense[127:0]) $fatal(1, "Low mask does not match support");
`ifdef HQC_DENSE_SUPPORT
        for (int row = 0; row < 139; row++) begin
            dense_re = 1;
            dense_addr = 8'(row);
            expected_word = '0;
            for (int b = 0; b < 128; b++)
                if (row*128+b < 17669) expected_word[b] = dense[row*128+b];
            @(posedge clk); #1;
            if (dense_valid !== 1'b1 || dense_data !== expected_word)
                $fatal(1, "Dense mask mismatch test=%0d row=%0d", test_id, row);
            @(negedge clk);
        end
        dense_re = 0;
        @(posedge clk); #1;
        if (dense_valid !== 1'b0) $fatal(1, "Dense valid did not clear");
`else
        for (int word_addr = 2; word_addr < 277; word_addr++) begin
            expected_word = 0;
            for (int b = 0; b < 64; b++)
                if (word_addr*64+b < 17669) expected_word[b] = dense[word_addr*64+b];
            if (dut.bitmap_valid_q[word_addr]) begin
                if (dut.g_bitmap.words[word_addr] !== expected_word)
                    $fatal(1, "High mask mismatch test=%0d word=%0d", test_id, word_addr);
            end else if (expected_word != 0) $fatal(1, "Missing high mask word");
        end
`endif
        $display("BITMAP EDGE PASS test=%0d abort=%0d cycles=%0d", test_id, abort_first, cycles);
    endtask

    initial begin
        repeat (4) @(negedge clk);
        rst_n = 1;
        for (int test_id = 0; test_id < 13; test_id++) run_case(test_id, 0);
        run_case(0, 1);
        run_case(6, 1);
        $display("BITMAP EDGES: 15/15 PASSED");
        $finish;
    end
endmodule
