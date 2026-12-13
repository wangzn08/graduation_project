`timescale 1ns/1ps

module tb_codec_fast #(parameter int RM_PEAK_LANES = 16,
                       parameter bit RM_FOLD_FHT = 1,
                       parameter bit RM_STREAM_PEAK = 0,
                       parameter bit FUSED_DECODE = 0,
                       parameter bit INPUT_STALLS = 0);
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
    logic [127:0] codec_expected [0:137];
    logic [127:0] codec_received [0:137];
    logic [127:0] decoded_expected [0:0];
    longint cycle_count = 0;
    int max_encode_cycles = 0;
    int max_decode_cycles = 0;
    longint last_rm_cycle = -1, previous_rm_cycle = -1;
    int min_rm_gap = 1000000, max_rm_gap = 0, max_after_rm = 0;
    bit output_seen = 0;
    longint rs_state_cycles [0:63];
    longint rs_vector_cycles [0:7];
    logic [7:0] observed_symbols [0:45];
    int observed_count = 0;
    bit syndrome_checked = 0;
    function automatic logic [7:0] gf_mul(input logic [7:0] a, b);
        logic [7:0] x, y, product;
        begin
            x=a; y=b; product=0;
            for (int i=0; i<8; i++) begin
                if (y[0]) product ^= x;
                x = {x[6:0],1'b0} ^ (8'h1d & {8{x[7]}});
                y >>= 1;
            end
            return product;
        end
    endfunction
    always @(posedge clk) if (rst_n) begin
        if (dut.state_q == dut.CODEC_IDLE && start) begin
            last_rm_cycle = -1; previous_rm_cycle = -1; output_seen = 0;
            observed_count = 0; syndrome_checked = 0;
        end
        if (decode && dut.rs_busy) rs_state_cycles[int'(dut.u_rs.state_q)]++;
        if (decode && dut.u_rs.state_q == dut.u_rs.VECTOR_RUN)
            rs_vector_cycles[int'(dut.u_rs.vector_q)]++;
        if (dut.state_q == dut.CODEC_DEC_RM_WAIT && dut.rm_done) begin
            if (FUSED_DECODE && !dut.rs_in_ready) $fatal(1,"RS lost RM symbol");
            observed_symbols[observed_count] = dut.rm_symbol_out;
            observed_count++;
            if (previous_rm_cycle >= 0) begin
                if (cycle_count-previous_rm_cycle < min_rm_gap)
                    min_rm_gap = int'(cycle_count-previous_rm_cycle);
                if (cycle_count-previous_rm_cycle > max_rm_gap)
                    max_rm_gap = int'(cycle_count-previous_rm_cycle);
            end
            previous_rm_cycle = cycle_count;
            if (dut.symbol_q == 45) last_rm_cycle = cycle_count;
        end
        if (decode && dut.u_rs.state_q == dut.u_rs.BM_INIT && !syndrome_checked) begin
            logic [7:0] alpha, expected_syndrome;
            if (observed_count != 46) $fatal(1,"incomplete RM stream");
            alpha = 1;
            for (int j=0; j<30; j++) begin
                alpha = gf_mul(alpha, 2);
                expected_syndrome = 0;
                for (int k=45; k>=0; k--)
                    expected_syndrome = gf_mul(expected_syndrome,alpha) ^ observed_symbols[k];
                if (dut.u_rs.syndrome_q[j] !== expected_syndrome)
                    $fatal(1,"syndrome mismatch j=%0d",j);
            end
            for (int k=0; k<46; k++)
                if (dut.u_rs.codeword_q[k] !== observed_symbols[k])
                    $fatal(1,"RS codeword order mismatch k=%0d",k);
            syndrome_checked = 1;
        end
        if (decode && out_valid && !output_seen && last_rm_cycle >= 0) begin
            output_seen = 1;
            if (cycle_count-last_rm_cycle > max_after_rm)
                max_after_rm = int'(cycle_count-last_rm_cycle);
        end
    end

    always #5 clk = ~clk;
    always @(posedge clk) cycle_count <= cycle_count + 1;

    hqc_codec_fast #(.RM_PEAK_LANES(RM_PEAK_LANES), .RM_FOLD_FHT(RM_FOLD_FHT),
                     .RM_STREAM_PEAK(RM_STREAM_PEAK), .FUSED_DECODE(FUSED_DECODE)) dut (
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

    task automatic load_case(input int case_id);
        string prefix;
        begin
            prefix = case_prefix(case_id);
            $readmemh({"../module_vectors/codec/", prefix, "_message.mem"}, message);
            $readmemh({"../module_vectors/codec/", prefix,
                       "_codec_expected.mem"}, codec_expected);
            $readmemh({"../module_vectors/codec/", prefix,
                       "_codec_received.mem"}, codec_received);
            $readmemh({"../module_vectors/codec/", prefix,
                       "_codec_decoded_expected.mem"}, decoded_expected);
        end
    endtask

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
            if (INPUT_STALLS) repeat ($urandom_range(0, 25)) @(negedge clk);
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
            while (cycles < 3000) begin
                @(negedge clk);
                out_ready = ((cycles + stall_seed) % 5) != 2;
                if (holding && (!out_valid || out_word !== held_word ||
                                out_keep !== held_keep || out_last !== held_last))
                    $fatal(1, "codec output changed under backpressure");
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
                            "codec output mismatch got=%032h/%04h/%0d expected=%032h/%04h/%0d",
                            out_word, out_keep, out_last,
                            expected_word, expected_keep, expected_last);
                    @(posedge clk);
                    @(negedge clk);
                    out_ready = 1'b0;
                    return;
                end
                cycles++;
            end
            $fatal(1, "codec output timeout");
        end
    endtask

    task automatic run_encode(input int case_id);
        longint start_cycle;
        int latency;
        begin
            load_case(case_id);
            start_cycle = cycle_count;
            pulse_start(1'b0);
            send_input(message[0], 16'hffff, 1'b1);
            for (int word = 0; word < 138; word++)
                receive_output(codec_expected[word], 16'hffff,
                               1'b0, case_id + word);
            receive_output(128'd0, 16'h0001, 1'b1, case_id + 138);
            while (!done && (cycle_count - start_cycle) < 3000) @(negedge clk);
            if (!done) $fatal(1, "codec encode timeout case=%0d", case_id);
            latency = cycle_count - start_cycle;
            if (latency > max_encode_cycles) max_encode_cycles = latency;
            if (uncorrectable)
                $fatal(1, "codec encode raised uncorrectable case=%0d", case_id);
        end
    endtask

    task automatic run_decode(input int case_id);
        longint start_cycle;
        int latency;
        logic expected_uncorrectable;
        begin
            load_case(case_id);
            expected_uncorrectable = ((case_id % 17) == 16);
            start_cycle = cycle_count;
            pulse_start(1'b1);
            for (int word = 0; word < 138; word++)
                send_input(codec_received[word], 16'hffff, word == 137);
            while (!out_valid && (cycle_count - start_cycle) < 4500) @(negedge clk);
            if ((cycle_count - start_cycle) >= 4500)
                $fatal(1, "codec decode timeout case=%0d", case_id);
            if (uncorrectable !== expected_uncorrectable)
                $fatal(1,
                    "codec uncorrectable mismatch case=%0d got=%0d expected=%0d",
                    case_id, uncorrectable, expected_uncorrectable);
            receive_output(decoded_expected[0], 16'hffff, 1'b1, case_id);
            while (!done) @(negedge clk);
            latency = cycle_count - start_cycle;
            if (latency > max_decode_cycles) max_decode_cycles = latency;
        end
    endtask

    task automatic abort_decode(input bit after_last_symbol);
        begin
            load_case(0);
            pulse_start(1'b1);
            for (int word=0; word<(after_last_symbol ? 138 : 3); word++)
                send_input(codec_received[word],16'hffff,word==137);
            repeat (after_last_symbol ? 70 : 3) @(negedge clk);
            rst_n=0;
            in_valid=0; in_last=0; out_ready=0;
            repeat (3) @(negedge clk);
            rst_n=1;
            repeat (3) @(negedge clk);
            if (busy || out_valid || done) $fatal(1,"codec reset failed");
        end
    endtask

    initial begin
        for (int i=0; i<64; i++) rs_state_cycles[i]=0;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        abort_decode(0);
        run_decode(0);
        abort_decode(1);
        run_decode(0);
        min_rm_gap=1000000; max_rm_gap=0; max_after_rm=0;
        max_encode_cycles=0; max_decode_cycles=0;
        for (int i=0; i<64; i++) rs_state_cycles[i]=0;
        for (int i=0; i<8; i++) rs_vector_cycles[i]=0;

        for (int case_id = 0; case_id < 100; case_id++) run_encode(case_id);
        for (int case_id = 0; case_id < 100; case_id++) run_decode(case_id);

        $display("CODEC FAST MAX CYCLES: ENCODE=%0d DECODE=%0d",
                 max_encode_cycles, max_decode_cycles);
        $display("CODEC FAST: 200/200 PASSED");
        $display("CODEC RM GAP: MIN=%0d MAX=%0d LAST_RM_TO_VALID=%0d",
                 min_rm_gap,max_rm_gap,max_after_rm);
        for (int i=0; i<64; i++) if (rs_state_cycles[i])
            $display("RS STATE OCCUPANCY: STATE=%0d CYCLES=%0d",i,rs_state_cycles[i]);
        for (int i=0; i<8; i++) if (rs_vector_cycles[i])
            $display("RS VECTOR OCCUPANCY: KIND=%0d CYCLES=%0d",i,rs_vector_cycles[i]);
        $finish;
    end
endmodule
