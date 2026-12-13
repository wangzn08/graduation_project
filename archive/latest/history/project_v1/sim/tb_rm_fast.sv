`timescale 1ns/1ps

module tb_rm_fast #(parameter int PEAK_LANES = 16, parameter bit FOLD_FHT = 1,
                   parameter bit STREAM_PEAK = 0, parameter int TERMINAL_BITS = 0,
                   parameter int RANDOM_CASES = 512, parameter int TERMINAL_W = 10);
    localparam int DECODE_CYCLES = 5 + (7-TERMINAL_BITS)*(FOLD_FHT ? 2 : 1) +
        (128 >> TERMINAL_BITS)/PEAK_LANES - (STREAM_PEAK ? 2 : 0);
    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    logic decode = 1'b0;
    logic [7:0] symbol_in = '0;
    logic [127:0] rm_word_in [0:2];
    logic [127:0] rm_word_out [0:2];
    logic [7:0] symbol_out;
    logic busy;
    logic done;

    logic [127:0] encode_expected [0:767];
    logic [127:0] received [0:2];
    logic [63:0] decoded_expected [0:0];
    int max_decode_cycles = 0;

    always #5 clk = ~clk;

    hqc_rm_fast #(.PEAK_LANES(PEAK_LANES), .FOLD_FHT(FOLD_FHT), .STREAM_PEAK(STREAM_PEAK),
                 .TERMINAL_BITS(TERMINAL_BITS), .TERMINAL_W(TERMINAL_W)) dut (
        .clk,
        .rst_n,
        .start,
        .decode,
        .symbol_in,
        .rm_word_in,
        .rm_word_out,
        .symbol_out,
        .busy,
        .done
    );

    function automatic string case_prefix(input int case_id);
        if (case_id < 10)
            case_prefix = $sformatf("case_00%0d", case_id);
        else if (case_id < 100)
            case_prefix = $sformatf("case_0%0d", case_id);
        else
            case_prefix = $sformatf("case_%0d", case_id);
    endfunction

    task automatic pulse_start(input logic decode_mode);
        begin
            while (done)
                @(negedge clk);
            @(negedge clk);
            decode = decode_mode;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
        end
    endtask

    task automatic run_encode(input int symbol);
        int cycles;
        begin
            symbol_in = symbol[7:0];
            pulse_start(1'b0);
            cycles = 0;
            while (!done && cycles <= DECODE_CYCLES) begin
                @(posedge clk);
                #1;
                cycles++;
            end
            if (!done)
                $fatal(1, "RM encode timeout symbol=%0d", symbol);
            for (int copy = 0; copy < 3; copy++) begin
                if (rm_word_out[copy] !== encode_expected[3*symbol+copy])
                    $fatal(1,
                        "RM encode mismatch symbol=%0d copy=%0d got=%032h expected=%032h",
                        symbol, copy, rm_word_out[copy], encode_expected[3*symbol+copy]);
            end
        end
    endtask

    task automatic run_decode(input int case_id);
        string prefix;
        string received_path;
        string expected_path;
        int cycles;
        begin
            prefix = case_prefix(case_id);
            received_path = {"../module_vectors/codec/", prefix, "_rm_received.mem"};
            expected_path = {"../module_vectors/codec/", prefix,
                             "_rm_decoded_expected.mem"};
            $readmemh(received_path, received);
            $readmemh(expected_path, decoded_expected);
            for (int copy = 0; copy < 3; copy++)
                rm_word_in[copy] = received[copy];

            pulse_start(1'b1);
            cycles = 0;
            while (!done && cycles <= DECODE_CYCLES) begin
                @(posedge clk);
                #1;
                cycles++;
            end
            if (!done)
                $fatal(1, "RM decode timeout case=%0d", case_id);
            if (cycles != DECODE_CYCLES)
                $fatal(1, "RM decode cycles=%0d expected=%0d case=%0d", cycles, DECODE_CYCLES, case_id);
            if (cycles > max_decode_cycles)
                max_decode_cycles = cycles;
            if (symbol_out !== decoded_expected[0][7:0])
                $fatal(1,
                    "RM decode mismatch case=%0d got=%02h expected=%02h",
                    case_id, symbol_out, decoded_expected[0][7:0]);
        end
    endtask

    task automatic wait_decode(
        input logic [7:0] expected,
        input string label
    );
        int cycles;
        begin
            cycles = 0;
            while (!done && cycles <= DECODE_CYCLES) begin
                @(posedge clk);
                #1;
                cycles++;
            end
            if (!done)
                $fatal(1, "RM decode timeout %s", label);
            if (cycles > DECODE_CYCLES)
                $fatal(1, "RM decode cycles=%0d expected=%0d %s", cycles, DECODE_CYCLES, label);
            if (cycles > max_decode_cycles)
                max_decode_cycles = cycles;
            if (symbol_out !== expected)
                $fatal(1, "RM decode mismatch %s got=%02h expected=%02h",
                       label, symbol_out, expected);
        end
    endtask

    task automatic run_clean_decode(input int symbol);
        begin
            for (int copy = 0; copy < 3; copy++)
                rm_word_in[copy] = encode_expected[3*symbol+copy];
            pulse_start(1'b1);
            wait_decode(symbol[7:0], $sformatf("clean symbol=%0d", symbol));
        end
    endtask

    task automatic run_boundary_decode(input int symbol);
        int linear_bit;
        int copy;
        int bit_pos;
        begin
            for (int i = 0; i < 3; i++)
                rm_word_in[i] = encode_expected[3*symbol+i];
            for (int error = 0; error < 95; error++) begin
                linear_bit = (error * 73 + symbol * 19) % 384;
                copy = linear_bit / 128;
                bit_pos = linear_bit % 128;
                rm_word_in[copy][bit_pos] = ~rm_word_in[copy][bit_pos];
            end
            pulse_start(1'b1);
            wait_decode(symbol[7:0], $sformatf("95-bit boundary symbol=%0d", symbol));
        end
    endtask

    task automatic run_tie_decode(
        input int left_symbol,
        input int right_symbol,
        input logic [7:0] expected
    );
        int changed;
        int copy;
        int bit_pos;
        begin
            for (int i = 0; i < 3; i++)
                rm_word_in[i] = encode_expected[3*left_symbol+i];
            changed = 0;
            for (int linear_bit = 0; linear_bit < 384; linear_bit++) begin
                copy = linear_bit / 128;
                bit_pos = linear_bit % 128;
                if (changed < 96 &&
                    encode_expected[3*left_symbol+copy][bit_pos] !=
                    encode_expected[3*right_symbol+copy][bit_pos]) begin
                    rm_word_in[copy][bit_pos] =
                        encode_expected[3*right_symbol+copy][bit_pos];
                    changed++;
                end
            end
            if (changed != 96)
                $fatal(1, "RM tie construction changed=%0d", changed);
            pulse_start(1'b1);
            wait_decode(expected,
                        $sformatf("tie left=%02h right=%02h",
                                  left_symbol[7:0], right_symbol[7:0]));
        end
    endtask

    task automatic check_protocol;
        begin
            for (int copy = 0; copy < 3; copy++)
                rm_word_in[copy] = encode_expected[3*8'h5a+copy];
            pulse_start(1'b1);
            repeat (3) @(posedge clk);
            if (!busy || done)
                $fatal(1, "RM busy protocol failed during decode");

            @(negedge clk);
            decode = 1'b0;
            symbol_in = 8'ha5;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            wait_decode(8'h5a, "start while busy");
            if (!busy || !done)
                $fatal(1, "RM must remain busy while done is asserted");

            @(negedge clk);
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            @(posedge clk);
            #1;
            if (busy || done)
                $fatal(1, "RM accepted a request during done");

            for (int copy = 0; copy < 3; copy++)
                rm_word_in[copy] = encode_expected[3*8'h3c+copy];
            pulse_start(1'b1);
            repeat (3) @(posedge clk);
            @(negedge clk);
            rst_n = 1'b0;
            #1;
            if (busy || done)
                $fatal(1, "RM asynchronous reset did not return idle");
            @(negedge clk);
            rst_n = 1'b1;
            run_encode(8'hc3);
            $display("RM FAST PROTOCOL: PASSED");
        end
    endtask

    function automatic logic [7:0] direct_walsh(
        input logic [127:0] a, b, c
    );
        int score, magnitude, best_magnitude, count;
        logic [7:0] best_symbol;
        best_magnitude = -1;
        best_symbol = '0;
        for (int bin = 0; bin < 128; bin++) begin
            score = bin == 0 ? -192 : 0;
            for (int position = 0; position < 128; position++) begin
                count = int'(a[position]) + int'(b[position]) + int'(c[position]);
                if (^(7'(bin) & 7'(position))) score -= count;
                else score += count;
            end
            magnitude = score < 0 ? -score : score;
            if (magnitude > best_magnitude) begin
                best_magnitude = magnitude;
                best_symbol = {(score > 0), 7'(bin)};
            end
        end
        return best_symbol;
    endfunction

    task automatic random_walsh_checks;
        int seed = 32'h6312_0128;
        logic [7:0] expected_symbol;
        for (int test_id = 0; test_id < RANDOM_CASES; test_id++) begin
            @(negedge clk);
            for (int copy = 0; copy < 3; copy++) begin
                for (int word = 0; word < 4; word++)
                    rm_word_in[copy][32*word +: 32] = $random(seed);
                if (test_id == 0) rm_word_in[copy] = '0;
                if (test_id == 1) rm_word_in[copy] = '1;
            end
            expected_symbol = direct_walsh(rm_word_in[0], rm_word_in[1], rm_word_in[2]);
            pulse_start(1'b1);
            wait_decode(expected_symbol, "direct Walsh random input");
        end
        $display("RM DIRECT WALSH: %0d/%0d PASSED",RANDOM_CASES,RANDOM_CASES);
    endtask

    initial begin
        $readmemh("../module_vectors/codec/rm_all_symbols_expected.mem",
                  encode_expected);
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        for (int symbol = 0; symbol < 256; symbol++)
            run_encode(symbol);
        for (int symbol = 0; symbol < 256; symbol++)
            run_clean_decode(symbol);
        for (int case_id = 0; case_id < 100; case_id++)
            run_decode(case_id);
        for (int boundary = 0; boundary < 16; boundary++)
            run_boundary_decode((boundary * 17) & 8'hff);
        run_tie_decode(8'h01, 8'h02, 8'h01);
        run_tie_decode(8'h81, 8'h02, 8'h81);
        check_protocol();
        random_walsh_checks();

        $display("RM FAST MAX DECODE CYCLES: %0d", max_decode_cycles);
        $display("RM FAST: %0d/%0d PASSED",630+RANDOM_CASES,630+RANDOM_CASES);
        $finish;
    end
endmodule
