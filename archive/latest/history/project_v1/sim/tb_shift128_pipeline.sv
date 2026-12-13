`timescale 1ns/1ps
module tb_shift128_pipeline;
    logic clk = 0; always #3 clk = ~clk;
    logic rst_n = 0, in_valid = 0;
    logic [127:0] low_word [0:7], high_word [0:7];
    logic [6:0] shift [0:7];
    logic [7:0] synthetic;
    logic [2:0] rotation;
    wire [127:0] result [0:2][0:7], rotated [0:7];
    wire [2:0] valid;
    wire rotate_valid;
    logic [127:0] expected1 [0:7], expected2 [0:7];
    logic [127:0] rotate1 [0:7], rotate2 [0:7], rotate3 [0:7];
    logic expected_valid1 = 0, expected_valid2 = 0, expected_valid3 = 0;
    int shift_checks = 0, rotate_checks = 0;
    for (genvar v = 0; v < 3; v++) begin : g_dut
        hqc_shift128_pipeline #(.VARIANT(v)) dut (
            .clk, .rst_n, .in_valid, .low_word, .high_word, .shift,
            .synthetic, .out_valid(valid[v]), .out_word(result[v]));
    end
    hqc_bank_rotate8_pipeline rotate_dut (
        .clk, .rst_n, .in_valid, .in_word(low_word), .rotation,
        .out_valid(rotate_valid), .out_word(rotated));
    always @(posedge clk) begin
        if (!rst_n) begin
            expected_valid1 <= 0; expected_valid2 <= 0; expected_valid3 <= 0;
        end else begin
            expected_valid1 <= in_valid;
            expected_valid2 <= expected_valid1;
            expected_valid3 <= expected_valid2;
        end
        for (int lane = 0; lane < 8; lane++) begin
            expected1[lane] <= synthetic[lane] ? low_word[lane] >> shift[lane] :
                (shift[lane] == 0 ? low_word[lane] :
                 (low_word[lane] >> shift[lane]) | (high_word[lane] << (128-shift[lane])));
            expected2[lane] <= expected1[lane];
            rotate1[lane] <= low_word[(lane+rotation)%8];
            rotate2[lane] <= rotate1[lane];
            rotate3[lane] <= rotate2[lane];
        end
        #1;
        if (valid !== {3{expected_valid2}} || rotate_valid !== expected_valid3)
            $fatal(1, "valid pipeline mismatch");
        if (expected_valid2) begin
            for (int v = 0; v < 3; v++)
                for (int lane = 0; lane < 8; lane++)
                    if (result[v][lane] !== expected2[lane])
                        $fatal(1, "shift mismatch variant=%0d lane=%0d", v, lane);
            shift_checks++;
        end
        if (expected_valid3) begin
            for (int lane = 0; lane < 8; lane++)
                if (rotated[lane] !== rotate3[lane]) $fatal(1, "rotation mismatch");
            rotate_checks++;
        end
    end
    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1;
        for (int test = 0; test < 20000; test++) begin
            @(negedge clk);
            in_valid = (test % 11 != 0);
            // Includes all 128 shifts, all rotations, bubbles and mid-stream reset.
            rst_n = (test != 10000);
            rotation = test % 8;
            synthetic = test % 256;
            for (int lane = 0; lane < 8; lane++) begin
                shift[lane] = (test + lane) % 128;
                low_word[lane] = {$urandom,$urandom,$urandom,$urandom};
                high_word[lane] = {$urandom,$urandom,$urandom,$urandom};
            end
        end
        @(negedge clk); in_valid = 0;
        repeat (5) @(negedge clk);
        if (shift_checks < 18000 || rotate_checks < 18000) $fatal(1, "missing checks");
        $display("S2 PIPELINE TEST PASSED shift=%0d rotation=%0d", shift_checks, rotate_checks);
        $finish;
    end
endmodule
