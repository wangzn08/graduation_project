`timescale 1ns/1ps
module tb_keccak_serial_equiv;
    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic start = 1'b0;
    logic [1599:0] state_in;
    logic [1599:0] ref_out, serial_out;
    logic ref_done, serial_done;

    always #5 clk = ~clk;

    keccak_f1600 u_ref (
        .clk, .rst_n, .start, .state_in, .state_out(ref_out), .done(ref_done));
    keccak_f1600_serial u_serial (
        .clk, .rst_n, .start, .state_in, .state_out(serial_out), .done(serial_done));

    task automatic run_case(input int case_id, input logic [1599:0] value);
        logic [1599:0] expected;
        int timeout;
        begin
            @(negedge clk);
            state_in = value;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;

            timeout = 0;
            while (!ref_done && timeout < 10000) begin
                @(posedge clk);
                timeout++;
            end
            if (!ref_done) $fatal(1, "reference timeout case=%0d", case_id);
            expected = ref_out;

            while (!serial_done && timeout < 10000) begin
                @(posedge clk);
                timeout++;
            end
            if (!serial_done) $fatal(1, "serial timeout case=%0d", case_id);
            if (serial_out !== expected)
                $fatal(1, "Keccak mismatch case=%0d", case_id);

            @(posedge clk);
        end
    endtask

    initial begin
        logic [1599:0] random_state;
        state_in = '0;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;

        run_case(0, '0);
        random_state = '0;
        random_state[0] = 1'b1;
        run_case(1, random_state);
        random_state = '0;
        random_state[1599] = 1'b1;
        run_case(2, random_state);

        for (int tc = 0; tc < 100; tc++) begin
            for (int w = 0; w < 50; w++)
                random_state[w*32 +: 32] = $urandom;
            run_case(tc + 3, random_state);
        end

        $display("KECCAK SERIAL EQUIV: 103/103 PASSED");
        $finish;
    end
endmodule
