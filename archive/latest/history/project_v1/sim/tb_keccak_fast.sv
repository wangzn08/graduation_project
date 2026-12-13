`timescale 1ns/1ps

module tb_keccak_fast;
    localparam int CASES = 103;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic load_we = 1'b0;
    logic [4:0] load_addr = '0;
    logic [63:0] load_data = '0;
    logic start = 1'b0;
    logic [4:0] read_addr = '0;
    logic [63:0] read_data;
    logic busy;
    logic done;

    logic [63:0] input_lanes [0:24];
    logic [63:0] expected_lanes [0:24];

    always #5 clk = ~clk;

    hqc_keccak_f1600_fast dut (
        .clk,
        .rst_n,
        .load_we,
        .load_addr,
        .load_data,
        .start,
        .read_addr,
        .read_data,
        .busy,
        .done
    );

    task automatic run_case(input int case_id);
        string input_path;
        string expected_path;
        int perm_cycles;
        int timeout;
        int vector_file;
        begin
            if (case_id < 10) begin
                input_path = $sformatf("../module_vectors/keccak/case_00%0d_input.mem", case_id);
                expected_path = $sformatf("../module_vectors/keccak/case_00%0d_expected.mem", case_id);
            end else if (case_id < 100) begin
                input_path = $sformatf("../module_vectors/keccak/case_0%0d_input.mem", case_id);
                expected_path = $sformatf("../module_vectors/keccak/case_0%0d_expected.mem", case_id);
            end else begin
                input_path = $sformatf("../module_vectors/keccak/case_%0d_input.mem", case_id);
                expected_path = $sformatf("../module_vectors/keccak/case_%0d_expected.mem", case_id);
            end
            vector_file = $fopen(input_path, "r");
            if (vector_file == 0)
                $fatal(1, "Cannot open Keccak input vector: %s", input_path);
            $fclose(vector_file);
            vector_file = $fopen(expected_path, "r");
            if (vector_file == 0)
                $fatal(1, "Cannot open Keccak expected vector: %s", expected_path);
            $fclose(vector_file);
            $readmemh(input_path, input_lanes);
            $readmemh(expected_path, expected_lanes);

            for (int lane = 0; lane < 25; lane++) begin
                @(negedge clk);
                load_we = 1'b1;
                load_addr = lane[4:0];
                load_data = input_lanes[lane];
            end
            @(negedge clk);
            load_we = 1'b0;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;

            perm_cycles = 0;
            timeout = 0;
            while (!done && timeout < 32) begin
                @(posedge clk);
                #1;
                perm_cycles++;
                timeout++;
            end
            if (!done)
                $fatal(1, "Keccak timeout case=%0d", case_id);
            if (perm_cycles != 24)
                $fatal(1, "Keccak cycles=%0d expected=24 case=%0d", perm_cycles, case_id);
            if (busy)
                $fatal(1, "busy overlaps done case=%0d", case_id);

            @(posedge clk);
            #1;
            if (done)
                $fatal(1, "done is not a one-cycle pulse case=%0d", case_id);

            for (int lane = 0; lane < 25; lane++) begin
                @(negedge clk);
                read_addr = lane[4:0];
                @(posedge clk);
                #1;
                if (read_data !== expected_lanes[lane])
                    $fatal(1,
                        "Keccak lane mismatch case=%0d lane=%0d got=%016h expected=%016h",
                        case_id, lane, read_data, expected_lanes[lane]);
            end
        end
    endtask

    initial begin
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        for (int case_id = 0; case_id < CASES; case_id++)
            run_case(case_id);

        $display("KECCAK FAST: 103/103 PASSED");
        $finish;
    end
endmodule
