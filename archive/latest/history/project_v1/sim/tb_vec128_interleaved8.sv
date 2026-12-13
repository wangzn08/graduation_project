`timescale 1ns/1ps

module tb_vec128_interleaved8;
    import hqc_kem_pkg::*;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    vec_slot_e scalar_slot = SLOT0;
    logic [7:0] scalar_addr = '0;
    logic scalar_we = 1'b0;
    logic scalar_re = 1'b0;
    logic [127:0] scalar_wdata = '0;
    logic [127:0] scalar_rdata;
    logic scalar_rvalid;

    vec_slot_e aux_slot = SLOT0;
    logic [7:0] aux_addr = '0;
    logic aux_re = 1'b0;
    logic [127:0] aux_rdata;
    logic aux_rvalid;

    vec_slot_e mul_slot = SLOT0;
    logic [7:0] mul_re = '0;
    logic [5:0] mul_row [0:7];
    wire [127:0] mul_rdata [0:7];
    logic [7:0] mul_rvalid;

    logic [127:0] expected [0:6][0:138];

    hqc_vec128_interleaved8 dut (
        .clk,
        .rst,
        .scalar_slot,
        .scalar_addr,
        .scalar_we,
        .scalar_re,
        .scalar_wdata,
        .scalar_rdata,
        .scalar_rvalid,
        .aux_slot,
        .aux_addr,
        .aux_re,
        .aux_rdata,
        .aux_rvalid,
        .mul_slot,
        .mul_re,
        .mul_row,
        .mul_rdata,
        .mul_rvalid
    );

    function automatic logic [127:0] pattern(
        input int slot,
        input int word
    );
        logic [31:0] slot32;
        logic [31:0] word32;
        begin
            slot32 = slot;
            word32 = word;
            pattern = {slot32, word32, slot32 ^ word32,
                       slot32 + word32};
        end
    endfunction

    task automatic write_word(input int slot, input int word);
        logic [127:0] value;
        begin
            value = pattern(slot, word);
            expected[slot][word] = value;
            if ((word == 138) && (slot != 2))
                expected[slot][word][127:5] = '0;

            @(negedge clk);
            scalar_slot = vec_slot_e'(slot);
            scalar_addr = word;
            scalar_wdata = value;
            scalar_we = 1'b1;
            @(posedge clk);
            #1;
            scalar_we = 1'b0;
        end
    endtask

    task automatic check_scalar_pair(
        input int slot_a,
        input int word_a,
        input int slot_b,
        input int word_b
    );
        begin
            @(negedge clk);
            scalar_slot = vec_slot_e'(slot_a);
            scalar_addr = word_a;
            scalar_re = 1'b1;
            aux_slot = vec_slot_e'(slot_b);
            aux_addr = word_b;
            aux_re = 1'b1;
            @(posedge clk);
            #1;
            scalar_re = 1'b0;
            aux_re = 1'b0;
            if (!scalar_rvalid || scalar_rdata !== expected[slot_a][word_a])
                $fatal(1, "scalar mismatch slot=%0d word=%0d", slot_a,
                       word_a);
            if (!aux_rvalid || aux_rdata !== expected[slot_b][word_b])
                $fatal(1, "aux mismatch slot=%0d word=%0d", slot_b,
                       word_b);
        end
    endtask

    initial begin
        for (int bank = 0; bank < 8; bank++)
            mul_row[bank] = '0;

        repeat (3) @(posedge clk);
        rst = 1'b0;

        for (int slot = 0; slot < 7; slot++)
            for (int word = 0; word < 139; word++)
                write_word(slot, word);

        // Same-bank dual reads prove that slots share one physical bank
        // without duplicating its contents.
        check_scalar_pair(1, 17, 4, 89);
        check_scalar_pair(2, 138, 6, 2);

        for (int slot = 0; slot < 7; slot++) begin
            for (int row = 0; row < 18; row++) begin
                @(negedge clk);
                mul_slot = vec_slot_e'(slot);
                mul_re = '1;
                for (int bank = 0; bank < 8; bank++)
                    mul_row[bank] = row;
                @(posedge clk);
                #1;
                mul_re = '0;
                if (mul_rvalid !== 8'hff)
                    $fatal(1, "multiplier valid mismatch slot=%0d row=%0d",
                           slot, row);
                for (int bank = 0; bank < 8; bank++) begin
                    int word;
                    word = 8*row + bank;
                    if ((word < 139) &&
                        (mul_rdata[bank] !== expected[slot][word]))
                        $fatal(1,
                               "bank mismatch slot=%0d bank=%0d row=%0d word=%0d",
                               slot, bank, row, word);
                end
            end
        end

        $display("VEC128 INTERLEAVED8 TEST: PASSED");
        $finish;
    end
endmodule
