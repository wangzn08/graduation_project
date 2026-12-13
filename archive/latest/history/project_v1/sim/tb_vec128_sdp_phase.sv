`timescale 1ns/1ps
module tb_vec128_sdp_phase;
    logic clk_fast = 0;
    always #2 clk_fast = !clk_fast;
    logic rst = 1;
    wire phase;
    logic [7:0] mul_re = '0;
    logic [6:0] mul_row [0:7];
    wire [7:0] mul_valid;
    wire [127:0] mul_data [0:7];
    logic scalar_re = 0, we = 0;
    logic [2:0] scalar_bank = '0, write_bank = '0;
    logic [6:0] scalar_row = '0, write_row = '0;
    logic [127:0] write_data = '0;
    wire scalar_valid;
    wire [127:0] scalar_data;
    logic aux_re = 0;
    logic [2:0] aux_bank = '0;
    logic [6:0] aux_row = '0;
    wire aux_valid;
    wire [127:0] aux_data;
    logic [127:0] ref_mem [0:7][0:127];
    logic [127:0] expected_mul [0:7], expected_scalar, previous_scalar;
    bit previous_valid;
    logic [127:0] current_aux, previous_aux;
    bit previous_aux_valid;
    logic [7:0] expected_mask;

    hqc_vec128_sdp_phase dut (.*);

    task automatic at_phase(input bit wanted);
        do @(negedge clk_fast); while (phase != wanted);
    endtask

    initial begin
        for (int b = 0; b < 8; b++) mul_row[b] = 0;
        repeat (3) @(negedge clk_fast);
        rst = 0;
        for (int b = 0; b < 8; b++) begin
            for (int r = 0; r < 128; r++) begin
                at_phase(1);
                we = 1;
                write_bank = 3'(b);
                write_row = 7'(r);
                write_data = {$urandom, $urandom, $urandom, $urandom};
                ref_mem[b][r] = write_data;
            end
        end
        @(negedge clk_fast);
        we = 0;
        at_phase(0);
        for (int n = 0; n < 2000; n++) begin
            aux_re = n % 4 == 0 || n % 4 == 1;
            aux_bank = 3'($urandom);
            aux_row = 7'($urandom);
            current_aux = ref_mem[aux_bank][aux_row];
            mul_re = aux_re ? '0 : ((n % 3 == 0) ? 8'hff : 8'($urandom));
            expected_mask = mul_re;
            for (int b = 0; b < 8; b++) begin
                mul_row[b] = 7'($urandom);
                expected_mul[b] = ref_mem[b][mul_row[b]];
            end
            at_phase(1);
            if (aux_valid !== previous_aux_valid ||
                (previous_aux_valid && aux_data !== previous_aux))
                $fatal(1, "aux data/valid %0d", n);
            previous_aux_valid = aux_re;
            previous_aux = current_aux;
            scalar_re = n % 7 != 0;
            scalar_bank = 3'($urandom);
            scalar_row = 7'($urandom);
            expected_scalar = ref_mem[scalar_bank][scalar_row];
            // Frequent same-address read-first collisions, plus ordinary writes.
            we = 1;
            write_bank = (n % 2 == 0) ? scalar_bank : 3'($urandom);
            write_row = (n % 2 == 0) ? scalar_row : 7'($urandom);
            write_data = {$urandom, $urandom, $urandom, $urandom};
            ref_mem[write_bank][write_row] = write_data;
            @(negedge clk_fast);
            if (mul_valid !== expected_mask) $fatal(1, "multiplier valid %0d", n);
            for (int b = 0; b < 8; b++)
                if (expected_mask[b] && mul_data[b] !== expected_mul[b])
                    $fatal(1, "multiplier data %0d bank %0d", n, b);
            if (scalar_valid !== previous_valid ||
                (previous_valid && scalar_data !== previous_scalar))
                $fatal(1, "scalar read-first data/valid %0d", n);
            previous_valid = scalar_re;
            previous_scalar = expected_scalar;
        end
        mul_re = 0;
        we = 0;
        scalar_re = 0;
        aux_re = 0;
        @(negedge clk_fast);
        if (aux_valid !== previous_aux_valid ||
            (previous_aux_valid && aux_data !== previous_aux))
            $fatal(1, "aux final drain");
        @(negedge clk_fast);
        if (scalar_valid !== previous_valid ||
            (previous_valid && scalar_data !== previous_scalar))
            $fatal(1, "scalar final drain");
        $display("SDP PHASE PASS: 2000 consecutive request slots");
        $finish;
    end
endmodule
