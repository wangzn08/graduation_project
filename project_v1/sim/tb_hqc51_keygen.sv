`timescale 1ns/1ps
module tb_hqc51_keygen;
    import hqc_kem_pkg::*;
    logic clk = 0, rst_n = 0, start = 0;
    always #4 clk = ~clk;
    logic [255:0] seed, seed_ek, seed_dk;
    logic [9:0] rd_addr = '1;
    wire [63:0] rd_data;
    wire rd_valid, busy, done;
    hqc_kem_top #(.P(2), .OMEGA(67), .OMEGA_R(76), .OMEGA_E(76), .MAX_W(76)) dut (
        .clk, .rst_n, .start, .mode(KEYGEN), .seed,
        .seed_ek_in('0), .m_in('0), .salt_in('0), .seed_dk_in('0), .sigma_in('0),
        .key_data('0), .key_valid(1'b0), .key_ready(), .key_last(1'b0),
        .ct_data('0), .ct_valid(1'b0), .ct_ready(), .ct_last(1'b0),
        .seed_ek, .seed_dk, .rd_vec(2'd0), .rd_addr, .rd_data, .rd_valid,
        .k_out(), .busy, .done
    );

    logic [7:0] dk[0:31], pk[0:2240], pke_dk[0:31];
    string vectors, base;
    int count, minimum = 10000, maximum = 0;
    initial begin
        if (!$value$plusargs("vectors=%s", vectors)) $fatal(1,"Missing vectors");
        if (!$value$plusargs("cases=%d", count)) count = 100;
        if (count < 1 || count > 100) $fatal(1,"Invalid test count");
        repeat (5) @(negedge clk);
        rst_n = 1;
        wait (dut.u_fast_core.u_seq.vectors_ready);
        for (int i=0; i<count; i++) begin
            int cycles;
            base = $sformatf("%s/case_%0d%0d%0d", vectors, i/100, i/10%10, i%10);
            foreach (dk[j]) begin dk[j] = 'x; pke_dk[j] = 'x; end
            foreach (pk[j]) pk[j] = 'x;
            $readmemh({base,"_dk.mem"}, dk);
            $readmemh({base,"_ek.mem"}, pk);
            $readmemh({base,"_seed_dk.mem"}, pke_dk);
            foreach (pk[j]) if ($isunknown(pk[j])) $fatal(1,"Missing ek case=%0d byte=%0d", i,j);
            foreach (dk[j]) begin
                if ($isunknown(dk[j] ^ pke_dk[j])) $fatal(1,"Missing seed case=%0d", i);
                seed[8*j +: 8] = dk[j];
            end
            @(negedge clk);
            start = 1;
            @(negedge clk);
            start = 0;
            if (!busy) $fatal(1,"KeyGen was not accepted");
            cycles = 0;
            while (!done && cycles < 8000) begin
                @(negedge clk);
                cycles++;
            end
            if (!done) $fatal(1,"KeyGen timeout case=%0d",i);
            if (cycles < minimum) minimum = cycles;
            if (cycles > maximum) maximum = cycles;
            for (int j=0; j<32; j++) begin
                if (seed_ek[8*j +: 8] !== pk[j]) $fatal(1,"seed_ek case=%0d byte=%0d", i,j);
                if (seed_dk[8*j +: 8] !== pke_dk[j]) $fatal(1,"seed_dk case=%0d byte=%0d", i,j);
            end
            for (int word=0; word<277; word++) begin
                logic [63:0] expected;
                expected = '0;
                for(int b=0; b<8; b++)
                    if (8*word+b < 2209) expected[8*b +: 8] = pk[32+8*word+b];
                rd_addr = 10'(word);
                @(negedge clk);
                if (rd_valid !== 1'b1 || rd_data !== expected)
                    $fatal(1,"s case=%0d word=%0d got=%h expected=%h", i,word,rd_data,expected);
            end
            rd_addr = '1;
        end
        $display("HQC51 KEYGEN PASS: cases=%0d cycles=%0d..%0d",count,minimum,maximum);
        $finish;
    end
    initial begin
        #8000000;
        $fatal(1,"Testbench timeout");
    end
endmodule
