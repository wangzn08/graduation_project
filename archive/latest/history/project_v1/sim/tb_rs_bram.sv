`timescale 1ns/1ps
// C-generated error cases, uncorrectable flags and output-backpressure checks.

module tb_rs_bram;
    localparam int DECODE_LIMIT = 2600;
    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    logic decode = 1'b0;
    logic [127:0] in_word = '0;
    logic [15:0] in_keep = '0;
    logic in_valid = 1'b0;
    logic in_last = 1'b0;
    logic in_ready;
    logic [127:0] out_word;
    logic [15:0] out_keep;
    logic out_valid;
    logic out_last;
    logic out_ready = 1'b0;
    logic uncorrectable;
    logic busy;
    logic done;

    logic [127:0] message [0:0];
    logic [127:0] rs_expected [0:2];
    logic [127:0] rs_received [0:2];
    logic [127:0] decoded_expected [0:0];
    int max_decode_cycles = 0;

    always #5 clk = ~clk;

    hqc_rs_bram dut (
        .clk, .rst_n, .start, .decode,
        .in_word, .in_keep, .in_valid, .in_last, .in_ready,
        .out_word, .out_keep, .out_valid, .out_last, .out_ready,
        .uncorrectable, .busy, .done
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
            while (busy) @(negedge clk);
            @(negedge clk);
            decode = decode_mode;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
        end
    endtask

    task automatic send_input(
        input logic [127:0] word,
        input logic [15:0] keep,
        input logic last
    );
        begin
            @(negedge clk);
            in_word = word;
            in_keep = keep;
            in_last = last;
            in_valid = 1'b1;
            while (!in_ready) @(negedge clk);
            @(negedge clk);
            in_valid = 1'b0;
            in_last = 1'b0;
        end
    endtask

    task automatic receive_output(
        input logic [127:0] expected_word,
        input logic [15:0] expected_keep,
        input logic expected_last,
        input int stall_seed
    );
        logic [127:0] held_word;
        logic [15:0] held_keep;
        logic held_last;
        logic holding;
        int cycles;
        begin
            holding = 1'b0;
            cycles = 0;
            while (cycles < 700) begin
                @(negedge clk);
                out_ready = ((cycles + stall_seed) % 4) != 1;
                if (holding) begin
                    if (!out_valid || out_word !== held_word ||
                        out_keep !== held_keep || out_last !== held_last)
                        $fatal(1, "RS output changed under backpressure");
                end
                if (out_valid && !out_ready && !holding) begin
                    held_word = out_word;
                    held_keep = out_keep;
                    held_last = out_last;
                    holding = 1'b1;
                end
                if (out_valid && out_ready) begin
                    if (out_word !== expected_word || out_keep !== expected_keep ||
                        out_last !== expected_last)
                        $fatal(1,
                            "RS output mismatch got=%032h/%04h/%0d expected=%032h/%04h/%0d",
                            out_word, out_keep, out_last,
                            expected_word, expected_keep, expected_last);
                    @(posedge clk);
                    @(negedge clk);
                    out_ready = 1'b0;
                    return;
                end
                cycles++;
            end
            $fatal(1, "RS output timeout");
        end
    endtask

    task automatic load_case(input int case_id);
        string prefix;
        begin
            prefix = case_prefix(case_id);
            $readmemh({"../module_vectors/codec/", prefix, "_message.mem"}, message);
            $readmemh({"../module_vectors/codec/", prefix, "_rs_expected.mem"}, rs_expected);
            $readmemh({"../module_vectors/codec/", prefix, "_rs_received.mem"}, rs_received);
            $readmemh({"../module_vectors/codec/", prefix,
                       "_rs_decoded_expected.mem"}, decoded_expected);
        end
    endtask

    task automatic run_encode(input int case_id);
        begin
            load_case(case_id);
            pulse_start(1'b0);
            send_input(message[0], 16'hffff, 1'b1);
            receive_output(rs_expected[0], 16'hffff, 1'b0, case_id);
            receive_output(rs_expected[1], 16'hffff, 1'b0, case_id + 1);
            receive_output(rs_expected[2], 16'h3fff, 1'b1, case_id + 2);
            while (!done) @(negedge clk);
            if (uncorrectable)
                $fatal(1, "RS encode raised uncorrectable case=%0d", case_id);
        end
    endtask

    task automatic run_decode(input int case_id);
        int cycles;
        logic expected_uncorrectable;
        begin
            load_case(case_id);
            expected_uncorrectable = ((case_id % 17) == 16);
            pulse_start(1'b1);
            send_input(rs_received[0], 16'hffff, 1'b0);
            send_input(rs_received[1], 16'hffff, 1'b0);
            send_input(rs_received[2], 16'h3fff, 1'b1);
            cycles = 0;
            while (!out_valid && cycles < DECODE_LIMIT) begin
                @(negedge clk);
                cycles++;
            end
            if (cycles >= DECODE_LIMIT)
                $fatal(1, "Folded RS decode exceeds %0d cycles case=%0d", DECODE_LIMIT, case_id);
            if (cycles > max_decode_cycles)
                max_decode_cycles = cycles;
            if (uncorrectable !== expected_uncorrectable) begin
                $display("RS DEBUG degree=%0d roots=%0d",
                         dut.degree_q, dut.root_total_q);
                for (int i = 0; i < 30; i++)
                    if (dut.check_syndrome_q[i] != 0)
                        $display("RS DEBUG syndrome[%0d]=%02h", i,
                                 dut.check_syndrome_q[i]);
                $fatal(1, "RS uncorrectable mismatch case=%0d got=%0d expected=%0d",
                       case_id, uncorrectable, expected_uncorrectable);
            end
            receive_output(decoded_expected[0], 16'hffff, 1'b1, case_id + 3);
            while (!done) @(negedge clk);
        end
    endtask

    task automatic abort_and_restart(input int delay_cycles);
        begin
            load_case(15);
            pulse_start(1'b1);
            send_input(rs_received[0], 16'hffff, 1'b0);
            send_input(rs_received[1], 16'hffff, 1'b0);
            send_input(rs_received[2], 16'h3fff, 1'b1);
`ifdef HQC_RS_PAIR_DEN
            if (delay_cycles == 1600) begin
                for (int i=0; i<1600 && dut.state_q != dut.DEN_PAIR; i++) @(negedge clk);
                if (dut.state_q != dut.DEN_PAIR) $fatal(1, "RS pair accumulation was not reached");
                repeat (17) @(negedge clk);
                if (dut.state_q != dut.DEN_PAIR) $fatal(1, "RS abort missed pair accumulation");
            end else
`endif
                repeat (delay_cycles) @(negedge clk);
            if (!busy) $fatal(1, "RS abort did not interrupt an active operation");
            rst_n = 1'b0;
            start = 1'b0;
            in_valid = 1'b0;
            out_ready = 1'b0;
            repeat (3) @(negedge clk);
            if (busy || done || out_valid) $fatal(1, "RS reset did not clear control validity");
            rst_n = 1'b1;
            repeat (2) @(negedge clk);
            run_decode(15);
            $display("RS BRAM ABORT RESET PASSED delay=%0d", delay_cycles);
        end
    endtask

    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        for (int case_id = 0; case_id < 100; case_id++)
            run_encode(case_id);
        for (int case_id = 0; case_id < 100; case_id++)
            run_decode(case_id);
        abort_and_restart(50);
        abort_and_restart(200);
        abort_and_restart(1000);
        abort_and_restart(1600);

        $display("RS BRAM MAX DECODE CYCLES: %0d", max_decode_cycles);
        $display("RS BRAM: 200/200 PASSED");
        $finish;
    end
endmodule
