`timescale 1ns/1ps

module tb_mul_operand_banked8;
    localparam int N = 17669;
    localparam int WORDS = 139;
    localparam int EXT_WORDS = 278;
    localparam int BANKS = 8;

    logic clk = 1'b0;
    logic rst = 1'b1;
    always #5 clk = ~clk;

    logic prepare_start = 1'b0;
    logic prepare_busy;
    logic prepare_done;
    logic src_re;
    logic [7:0] src_addr;
    logic [127:0] src_rdata = '0;
    logic src_rvalid = 1'b0;
    logic [BANKS-1:0] bank_re = '0;
    logic [5:0] bank_row [0:BANKS-1];
    wire [127:0] bank_rdata [0:BANKS-1];
    logic [BANKS-1:0] bank_rvalid;

    logic [127:0] src_mem [0:WORDS-1];
    int case_id;

    hqc_mul_operand_banked8 #(
        .N(N),
        .WORDS(WORDS)
    ) dut (
        .clk,
        .rst,
        .prepare_start,
        .prepare_busy,
        .prepare_done,
        .src_re,
        .src_addr,
        .src_rdata,
        .src_rvalid,
        .bank_re,
        .bank_row,
        .bank_rdata,
        .bank_rvalid
    );

    always_ff @(posedge clk) begin
        src_rvalid <= src_re;
        if (src_re) src_rdata <= src_mem[src_addr];
    end

    function automatic logic expected_bit(input int extended_bit);
        int ring_bit;
        begin
            if (extended_bit >= 2*N) begin
                expected_bit = 1'b0;
            end else begin
                ring_bit = extended_bit;
                if (ring_bit >= N) ring_bit = ring_bit - N;
                expected_bit = src_mem[ring_bit >> 7][ring_bit & 127];
            end
        end
    endfunction

    function automatic logic [127:0] expected_word(input int ext_addr);
        logic [127:0] value;
        int bit_addr;
        begin
            value = '0;
            for (int bit_idx = 0; bit_idx < 128; bit_idx++) begin
                bit_addr = ext_addr*128 + bit_idx;
                value[bit_idx] = expected_bit(bit_addr);
            end
            expected_word = value;
        end
    endfunction

    task automatic load_case(input int test_id);
        begin
            for (int word_idx = 0; word_idx < WORDS; word_idx++)
                src_mem[word_idx] = '0;

            case (test_id)
                0: begin end
                1: src_mem[138][4] = 1'b1;
                2: begin
                    for (int word_idx = 0; word_idx < WORDS-1; word_idx++)
                        src_mem[word_idx] = '1;
                    src_mem[138] = 128'h1f;
                end
                3: begin
                    for (int word_idx = 0; word_idx < WORDS-1; word_idx++)
                        src_mem[word_idx] = word_idx[0] ?
                                            128'haaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa :
                                            128'h55555555555555555555555555555555;
                    src_mem[138] = 128'h0a;
                end
                default: begin
                    for (int word_idx = 0; word_idx < WORDS; word_idx++)
                        src_mem[word_idx] = {$urandom, $urandom, $urandom, $urandom};
                    src_mem[138][127:5] = '0;
                end
            endcase
        end
    endtask

    task automatic prepare_cache;
        int cycles;
        begin
            @(negedge clk);
            prepare_start = 1'b1;
            @(negedge clk);
            prepare_start = 1'b0;
            cycles = 0;
            while (!prepare_done && cycles <= 285) begin
                @(negedge clk);
                cycles = cycles + 1;
            end
            if (!prepare_done)
                $fatal(1, "case %0d prepare exceeded 285 cycles", case_id);
            if (cycles > 285)
                $fatal(1, "case %0d prepare took %0d cycles", case_id, cycles);
            if (prepare_busy)
                $fatal(1, "case %0d busy remained set with done", case_id);
        end
    endtask

    task automatic read_and_check(input int ext_addr);
        int bank;
        int timeout;
        logic [127:0] expected;
        begin
            bank = ext_addr & 7;
            expected = expected_word(ext_addr);
            @(negedge clk);
            bank_re = '0;
            bank_row[bank] = ext_addr >> 3;
            bank_re[bank] = 1'b1;
            @(negedge clk);
            bank_re = '0;
            timeout = 0;
            while (!bank_rvalid[bank] && timeout < 4) begin
                @(negedge clk);
                timeout = timeout + 1;
            end
            if (!bank_rvalid[bank])
                $fatal(1, "case %0d ext word %0d read timed out", case_id, ext_addr);
            if (bank_rdata[bank] !== expected)
                $fatal(1, "case %0d ext word %0d mismatch: got %032h expected %032h",
                       case_id, ext_addr, bank_rdata[bank], expected);
        end
    endtask

    initial begin
        for (int bank = 0; bank < BANKS; bank++) bank_row[bank] = '0;
        repeat (4) @(posedge clk);
        rst = 1'b0;

        for (case_id = 0; case_id < 104; case_id++) begin
            load_case(case_id);
            prepare_cache();
            for (int ext_addr = 0; ext_addr < EXT_WORDS; ext_addr++)
                read_and_check(ext_addr);
        end

        $display("MUL OPERAND BANKED8 TEST: PASSED (104 cases)");
        $finish;
    end

    initial begin
        #20000000;
        $fatal(1, "MUL OPERAND BANKED8 TEST: TIMEOUT");
    end
endmodule
