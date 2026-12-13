`timescale 1ns/1ps
// C-vector comparison with contiguous inputs, bubbles and reset cancellation.
module tb_fast_range_const;
    logic clk = 0;
    always #3 clk = ~clk;
    logic rst_n = 0, in_valid = 0;
    logic [31:0] random_word = 0;
    logic [6:0] index = 0;
    wire out_valid;
    wire [14:0] candidate;
    logic [14:0] expected [0:9999];
    int pushed = 0, checked = 0;
    int fp, status;
    logic [31:0] vector_random;
    logic [6:0] vector_index;
    logic [14:0] vector_expected;
    logic [2:0] expected_valid = '0;
    logic [46:0] n_first, i_first, n_second, i_second;
    logic [46:0] fix_first, fix_second;
    hqc_fast_range_const u_dut (.*);

    always @(posedge clk) begin
        expected_valid = rst_n ? {expected_valid[1:0], in_valid} : 3'b0;
        n_second = n_first;
        i_second = i_first;
        fix_second = fix_first;
        n_first = 47'(random_word) * 47'd17669;
        i_first = 47'(random_word) * 47'(index);
        fix_first = {8'd0, index, 32'd0};
        #1;
`ifdef HQC_RANGE_DIRECT_PRODUCT
        if (expected_valid[1] && u_dut.full_product !== n_second - i_second + fix_second)
            $fatal(1, "range corrected full product mismatch");
`else
        if (expected_valid[1] &&
            (u_dut.n_product_q !== n_second || u_dut.i_product_q !== i_second))
            $fatal(1, "range full product mismatch");
`endif
        if (out_valid !== expected_valid[2])
            $fatal(1, "range valid latency mismatch");
        if (rst_n && out_valid) begin
            if (checked >= pushed || candidate !== expected[checked])
                $fatal(1, "range mismatch case=%0d got=%0d expected=%0d",
                       checked, candidate, expected[checked]);
            checked++;
        end
    end
    initial begin
        repeat (4) @(negedge clk);
        rst_n = 1;
        // Cancel a partially populated pipeline before the vector run.
        in_valid = 1;
        random_word = '1;
        index = 74;
        @(negedge clk);
        rst_n = 0;
        in_valid = 0;
        repeat (4) @(negedge clk);
        if (out_valid) $fatal(1, "reset did not cancel range pipeline");
        rst_n = 1;
        fp = $fopen("fast_range_cases.txt", "r");
        if (!fp) $fatal(1, "missing C vectors");
        for (int test = 0; test < 10000; test++) begin
            if (test % 7 == 0) begin
                @(negedge clk);
                in_valid = 0;
            end
            @(negedge clk);
            status = $fscanf(fp, "%h %h %h", vector_random, vector_index, vector_expected);
            if (status != 3) $fatal(1, "truncated C vectors at %0d", test);
            in_valid = 1;
            random_word = vector_random;
            index = vector_index;
            expected[pushed] = vector_expected;
            pushed++;
        end
        @(negedge clk);
        in_valid = 0;
        repeat (5) @(negedge clk);
        if (checked != 10000) $fatal(1, "range count mismatch %0d", checked);
        $fclose(fp);
        $display("FAST RANGE C EQUIVALENCE: PASSED (10000 cases, II=1)");
        $finish;
    end
    initial begin
        #1000000;
        $fatal(1, "range timeout");
    end
endmodule
