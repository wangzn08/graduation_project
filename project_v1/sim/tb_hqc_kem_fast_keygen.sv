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

    task automatic run_case(input int case_id);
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
                if (cycles == 20) begin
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
            if (cycles > max_cycles)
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
            $display("KEYGEN FAST CASE %0d: PASSED cycles=%0d y_bytes=%0d",
                case_id, cycles, dut.u_seq.y_rand_bytes_used_q);
        end
    endtask

    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        for (int case_id = 0; case_id < 10; case_id++)
            run_case(case_id);

        if (non_aligned_y_cases != 10)
            $fatal(1, "Replay coverage missing: got=%0d expected=10", non_aligned_y_cases);
        $display("HQC FAST KEYGEN: 10/10 PASSED max_cycles=%0d non_aligned_y=%0d",
            max_cycles, non_aligned_y_cases);
        $finish;
    end
endmodule
