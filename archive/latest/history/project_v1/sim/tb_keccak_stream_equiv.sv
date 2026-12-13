`timescale 1ns/1ps
module tb_keccak_stream_equiv;
    logic clk = 1'b0, rst_n = 1'b0, start = 1'b0, load_we = 1'b0;
    logic [4:0] load_addr, read_addr;
    logic [63:0] load_data, read_data;
    logic busy, done;
    logic ref_start;
    logic [1599:0] ref_in, ref_out;
    logic ref_done;

    always #5 clk = ~clk;

    keccak_f1600 u_ref (
        .clk, .rst_n, .start(ref_start), .state_in(ref_in),
        .state_out(ref_out), .done(ref_done));
    hqc_keccak_stream_core u_dut (
        .clk, .rst_n, .load_we, .load_addr, .load_data, .start,
        .read_addr, .read_data, .busy, .done);

    task automatic run_case(input int case_id, input logic [1599:0] value);
        logic [1599:0] actual;
        int timeout;
        begin
            for (int lane = 0; lane < 25; lane++) begin
                @(negedge clk);
                load_we = 1'b1;
                load_addr = lane[4:0];
                load_data = value[lane*64 +: 64];
            end
            @(negedge clk);
            load_we = 1'b0;
            ref_in = value;
            ref_start = 1'b1;
            start = 1'b1;
            @(negedge clk);
            ref_start = 1'b0;
            start = 1'b0;

            timeout = 0;
            while (!ref_done && timeout < 100000) begin
                @(posedge clk);
                timeout++;
            end
            if (!ref_done) $fatal(1, "reference timeout case=%0d", case_id);
            while (!done && timeout < 100000) begin
                @(posedge clk);
                timeout++;
            end
            if (!done) $fatal(1, "stream timeout case=%0d", case_id);

            for (int lane = 0; lane < 25; lane++) begin
                @(negedge clk);
                read_addr = lane[4:0];
                @(posedge clk);
                #1 actual[lane*64 +: 64] = read_data;
            end
            if (actual !== ref_out) $fatal(1, "Keccak stream mismatch case=%0d", case_id);
        end
    endtask

    initial begin
        logic [1599:0] value;
        load_addr = '0; load_data = '0; read_addr = '0; ref_start = 1'b0; ref_in = '0;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        run_case(0, '0);
        value = '0; value[0] = 1'b1; run_case(1, value);
        value = '0; value[1599] = 1'b1; run_case(2, value);
        for (int tc = 0; tc < 100; tc++) begin
            for (int w = 0; w < 50; w++) value[w*32 +: 32] = $urandom;
            run_case(tc+3, value);
        end
        $display("KECCAK STREAM EQUIV: 103/103 PASSED");
        $finish;
    end
endmodule
