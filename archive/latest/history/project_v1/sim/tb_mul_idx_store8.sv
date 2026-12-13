`timescale 1ns/1ps

module tb_mul_idx_store8;
    localparam int BANKS = 8;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic [3:0] wr_valid = '0;
    logic [6:0] wr_addr [0:3];
    logic [14:0] wr_data [0:3];
    logic rd_en = 1'b0;
    logic [3:0] rd_group = '0;
    wire [14:0] rd_data [0:BANKS-1];
    logic [BANKS-1:0] rd_valid;

    hqc_mul_idx_store8 dut (
        .clk,
        .rst,
        .wr_valid,
        .wr_addr,
        .wr_data,
        .rd_en,
        .rd_group,
        .rd_data,
        .rd_valid
    );

    function automatic logic [14:0] value_for(input int position);
        value_for = (15'd17668 - position*15'd173) ^ (position << 4);
    endfunction

    task automatic write_four(input int base);
        begin
            @(negedge clk);
            wr_valid = '0;
            for (int lane = 0; lane < 4; lane++) begin
                wr_addr[lane] = base + lane;
                wr_data[lane] = value_for(base + lane);
                if (base + lane < 75) wr_valid[lane] = 1'b1;
            end
            @(negedge clk);
            wr_valid = '0;
        end
    endtask

    task automatic read_empty(input int group);
        @(negedge clk);
        rd_group = group;
        rd_en = 1'b1;
        @(negedge clk);
        rd_en = 1'b0;
        if (rd_valid !== '1) $fatal(1, "empty read valid missing");
        for (int bank = 0; bank < BANKS; bank++)
            if (rd_data[bank] !== '0) $fatal(1, "stale index after reset");
    endtask

    task automatic read_group_check(input int group);
        begin
            @(negedge clk);
            rd_group = group;
            rd_en = 1'b1;
            @(negedge clk);
            rd_en = 1'b0;
            if (rd_valid !== {BANKS{1'b1}})
                $fatal(1, "group %0d did not return all banks synchronously", group);
            for (int bank = 0; bank < BANKS; bank++) begin
                if (group*8 + bank < 75) begin
                    if (rd_data[bank] !== value_for(group*8 + bank))
                        $fatal(1, "group %0d bank %0d mismatch", group, bank);
                end else if (rd_data[bank] !== '0) begin
                    $fatal(1, "group %0d inactive bank %0d was not zero", group, bank);
                end
            end
            @(negedge clk);
            if (rd_valid !== '0)
                $fatal(1, "group %0d read valid persisted", group);
        end
    endtask

    initial begin
        for (int lane = 0; lane < 4; lane++) begin
            wr_addr[lane] = '0;
            wr_data[lane] = '0;
        end
        repeat (4) @(posedge clk);
        rst = 1'b0;

        for (int base = 0; base < 75; base += 4)
            write_four(base);
        for (int group = 0; group < 10; group++)
            read_group_check(group);

        for (int group = 10; group < 16; group++) read_empty(group);

        // A simultaneous same-row read/write retains the old read-first data.
        @(negedge clk);
        rd_group = 0;
        rd_en = 1'b1;
        wr_valid = '1;
        for (int lane = 0; lane < 4; lane++) begin
            wr_addr[lane] = lane;
            wr_data[lane] = ~value_for(lane);
        end
        @(negedge clk);
        wr_valid = '0;
        for (int bank = 0; bank < BANKS; bank++)
            if (rd_data[bank] !== value_for(bank))
                $fatal(1, "index read-first behavior changed");
        @(negedge clk);
        rd_en = 1'b0;
        for (int bank = 0; bank < BANKS; bank++)
            if (rd_data[bank] !== ((bank < 4) ? ~value_for(bank) : value_for(bank)))
                $fatal(1, "index overwrite missing");

        rst = 1'b1;
        @(negedge clk);
        rst = 1'b0;
        for (int group = 0; group < 16; group++) read_empty(group);
        for (int base = 0; base < 75; base += 4) write_four(base);
        for (int group = 0; group < 10; group++) read_group_check(group);

        $display("MUL INDEX STORE8 TEST: PASSED");
        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "MUL INDEX STORE8 TEST: TIMEOUT");
    end
endmodule
