`timescale 1ns/1ps
module tb_vec128_sdp_bridge;
    logic clk = 0;
    logic rst = 1;
`ifdef HQC_SDP_MMCM_TEST
    wire clk_fast, rst_fast, ready;
    hqc_sdp_clock u_clock (.clk, .rst_n(!rst), .clk_fast, .rst_fast, .ready);
`else
    logic clk_fast = 0, rst_fast = 1;
    always #2 clk_fast = !clk_fast;
`endif
    initial begin
        #8 clk = 1;
        forever #4 clk = !clk;
    end

    logic [7:0] mul_re = '0;
    logic [6:0] mul_row [0:7];
    wire [7:0] mul_valid;
    wire [127:0] mul_data [0:7];
    logic scalar_re = 0, scalar_we = 0, aux_re = 0;
    logic [2:0] scalar_bank = '0, aux_bank = '0;
    logic [6:0] scalar_row = '0, aux_row = '0;
    logic [127:0] scalar_wdata = '0;
    wire scalar_valid, aux_valid;
    wire [127:0] scalar_data, aux_data;
    logic [127:0] mem [0:7][0:127];
    logic [7:0] mul_mask [0:2];
    logic [127:0] mul_expected [0:2][0:7];
    bit scalar_mask [0:3], aux_mask [0:3];
    logic [127:0] scalar_expected [0:3], aux_expected [0:3];
    int slots = 0;

`ifdef HQC_SDP_MMCM_TEST
    hqc_vec128_sdp_bridge dut (.rst(!ready), .*);
`else
    hqc_vec128_sdp_bridge dut (.*);
`endif

    task automatic clear_expectations;
        foreach (mul_mask[i]) mul_mask[i] = '0;
        foreach (scalar_mask[i]) scalar_mask[i] = 0;
        foreach (aux_mask[i]) aux_mask[i] = 0;
    endtask

    task automatic check_slot;
        for (int i = 2; i > 0; i--) begin
            mul_mask[i] = mul_mask[i-1];
            for (int b = 0; b < 8; b++) mul_expected[i][b] = mul_expected[i-1][b];
        end
        for (int i = 3; i > 0; i--) begin
            scalar_mask[i] = scalar_mask[i-1];
            aux_mask[i] = aux_mask[i-1];
            scalar_expected[i] = scalar_expected[i-1];
            aux_expected[i] = aux_expected[i-1];
        end
        mul_mask[0] = mul_re;
        for (int b = 0; b < 8; b++) mul_expected[0][b] = mem[b][mul_row[b]];
        scalar_mask[0] = scalar_re;
        aux_mask[0] = aux_re;
        scalar_expected[0] = mem[scalar_bank][scalar_row];
        aux_expected[0] = mem[aux_bank][aux_row];
        if (scalar_we) mem[scalar_bank][scalar_row] = scalar_wdata;

        @(posedge clk);
        #1;
        if (mul_valid !== mul_mask[2]) $fatal(1, "multiply mask, slot %0d", slots);
        for (int b = 0; b < 8; b++)
            if (mul_mask[2][b] && mul_data[b] !== mul_expected[2][b])
                $fatal(1, "multiply data, slot %0d bank %0d", slots, b);
        if (scalar_valid !== scalar_mask[3] ||
            (scalar_mask[3] && scalar_data !== scalar_expected[3]))
            $fatal(1, "scalar slot %0d valid %b/%b data %h/%h", slots,
                   scalar_valid, scalar_mask[3], scalar_data, scalar_expected[3]);
        if (aux_valid !== aux_mask[3] || (aux_mask[3] && aux_data !== aux_expected[3]))
            $fatal(1, "auxiliary response, slot %0d", slots);
        slots++;
        @(negedge clk);
    endtask

    task automatic drive_slot(input int n);
        scalar_we = (n % 5 != 0);
        scalar_re = (n % 7 != 0);
        scalar_bank = 3'($urandom);
        scalar_row = 7'($urandom);
        scalar_wdata = {$urandom, $urandom, $urandom, $urandom};
        aux_re = (n % 4 == 0 || n % 4 == 1);
        aux_bank = (n % 2 == 0) ? scalar_bank : 3'($urandom);
        aux_row = (n % 3 == 0) ? scalar_row : 7'($urandom);
        mul_re = aux_re ? '0 : ((n % 3 == 0) ? 8'hff : 8'($urandom));
        for (int b = 0; b < 8; b++)
            mul_row[b] = (b == int'(scalar_bank)) ? scalar_row : 7'($urandom);
    endtask

    task automatic resume_clock;
        repeat (4) @(posedge clk);
        #1;
        rst = 0;
`ifdef HQC_SDP_MMCM_TEST
        wait (ready === 1'b1);
`else
        rst_fast = 0;
`endif
        @(negedge clk);
    endtask

    initial begin
        foreach (mul_row[b]) mul_row[b] = '0;
        clear_expectations();
        resume_clock();
        for (int b = 0; b < 8; b++) begin
            for (int r = 0; r < 128; r++) begin
                scalar_we = 1;
                scalar_bank = 3'(b);
                scalar_row = 7'(r);
                scalar_wdata = {$urandom, $urandom, $urandom, $urandom};
                check_slot();
            end
        end
        for (int n = 0; n < 2000; n++) begin
            drive_slot(n);
            check_slot();
        end

        // Abort with live read tags. No in-flight write is needed to test
        // tag invalidation; keep the memory scoreboard across reset.
        scalar_we = 0;
        scalar_re = 1;
        aux_re = 1;
        mul_re = '0;
        repeat (2) check_slot();
        rst = 1;
`ifndef HQC_SDP_MMCM_TEST
        rst_fast = 1;
`endif
        scalar_re = 0;
        aux_re = 0;
        clear_expectations();
        resume_clock();
        for (int n = 0; n < 2000; n++) begin
            drive_slot(n);
            check_slot();
        end
        scalar_we = 0;
        scalar_re = 0;
        aux_re = 0;
        mul_re = '0;
        repeat (4) check_slot();
        $display("SDP BRIDGE PASS: 4000 mixed core slots and reset with live tags");
        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "SDP bridge timeout");
    end
endmodule
