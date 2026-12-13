`timescale 1ns/1ps
module tb_hqc51_seed_expand;
    import hqc_kem_pkg::*;
    logic clk = 0, rst_n = 0, start = 0, stall_enable = 0;
    always #4 clk = ~clk;
    logic [255:0] seed_kem, seed_pke, seed_dk, seed_ek;
    logic [127:0] sigma;
    logic [15:0] sp_msg_len, sp_sq_len;
    logic [63:0] sp_msg_data, sp_sq_data;
    logic [7:0] sp_msg_keep;
    logic busy, done, sp_start, sp_msg_valid, sp_msg_last, sp_msg_ready;
    logic sp_sq_valid, sp_sq_ready, sponge_busy, sponge_done;
    hdom_e sp_domain;
    int tick = 0;
    always @(posedge clk) tick <= tick + 1;
    wire allow_transfer = !stall_enable || (tick % 5 != 2 && tick % 5 != 3);
    wire msg_ready, sq_valid;
    assign sp_msg_ready = msg_ready && allow_transfer;
    assign sp_sq_valid = sq_valid && allow_transfer;

    hqc51_seed_expand u_seed (.*);
    hqc_sponge_fast u_sponge (
        .clk, .rst_n, .start(sp_start), .domain(sp_domain),
        .msg_len_bytes(sp_msg_len), .sq_len_bytes(sp_sq_len),
        .sq_continuous(1'b0), .sq_stop(1'b0),
        .msg_data(sp_msg_data), .msg_keep(sp_msg_keep),
        .msg_valid(sp_msg_valid && allow_transfer), .msg_last(sp_msg_last),
        .msg_ready(msg_ready), .sq_data(sp_sq_data), .sq_valid(sq_valid),
        .sq_ready(sp_sq_ready && allow_transfer), .busy(sponge_busy), .done(sponge_done)
    );

    always @(posedge clk) if (rst_n && sp_start && sponge_busy)
        $fatal(1, "Sponge launched before release of previous request");

    string vectors;
    logic [7:0] dk_bytes[0:31], pke_bytes[0:31], dec_bytes[0:31], enc_bytes[0:31];
    logic [7:0] sigma_bytes[0:15];
    int minimum = 999, maximum = 0;
    task automatic launch;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        if (!busy) $fatal(1, "Seed job not accepted");
    endtask

    initial begin
        if (!$value$plusargs("vectors=%s", vectors)) $fatal(1, "Missing vector directory");
        repeat (3) @(negedge clk);
        rst_n = 1;
        seed_kem = '0;
        launch();
        repeat (12) @(negedge clk);
        rst_n = 0;
        repeat (2) @(negedge clk);
        if (busy || done || sponge_busy) $fatal(1, "Reset left an active job");
        rst_n = 1;
        for (int i=0; i<100; i++) begin
            int cycles;
            string base;
            base = $sformatf("%s/case_%0d%0d%0d", vectors, i/100, i/10%10, i%10);
            foreach (dk_bytes[j]) begin
                dk_bytes[j] = 'x;
                pke_bytes[j] = 'x;
                dec_bytes[j] = 'x;
                enc_bytes[j] = 'x;
            end
            foreach (sigma_bytes[j]) sigma_bytes[j] = 'x;
            $readmemh({base,"_dk.mem"}, dk_bytes);
            $readmemh({base,"_seed_pke.mem"}, pke_bytes);
            $readmemh({base,"_seed_dk.mem"}, dec_bytes);
            $readmemh({base,"_seed_ek.mem"}, enc_bytes);
            $readmemh({base,"_sigma.mem"}, sigma_bytes);
            foreach (dk_bytes[j])
                if ($isunknown(dk_bytes[j] ^ pke_bytes[j] ^ dec_bytes[j] ^ enc_bytes[j]))
                    $fatal(1, "Missing seed fixture %0d byte=%0d", i,j);
            foreach (sigma_bytes[j])
                if ($isunknown(sigma_bytes[j])) $fatal(1, "Missing sigma fixture %0d byte=%0d", i,j);
            for (int j=0; j<32; j++) seed_kem[8*j +: 8] = dk_bytes[j];
            stall_enable = i % 2 != 0;
            launch();
            seed_kem = '1; // Verify that the engine latched its input.
            cycles = 0;
            while (!done && cycles < 256) begin
                @(negedge clk);
                cycles++;
            end
            if (!done || busy) $fatal(1, "Seed job %0d failed to complete", i);
            for (int j=0; j<32; j++) begin
                if (seed_pke[8*j +: 8] !== pke_bytes[j]) $fatal(1, "seed_pke case=%0d byte=%0d", i,j);
                if (seed_dk[8*j +: 8] !== dec_bytes[j]) $fatal(1, "seed_dk case=%0d byte=%0d", i,j);
                if (seed_ek[8*j +: 8] !== enc_bytes[j]) $fatal(1, "seed_ek case=%0d byte=%0d", i,j);
                if (j < 16 && sigma[8*j +: 8] !== sigma_bytes[j]) $fatal(1, "sigma case=%0d byte=%0d", i,j);
            end
            if (!stall_enable && cycles < minimum) minimum = cycles;
            if (cycles > maximum) maximum = cycles;
            @(negedge clk);
            if (done) $fatal(1, "Done was not a pulse");
        end
        $display("HQC51 SEED EXPANSION PASS: 100 cases; post-start to done=%0d..%0d cycles", minimum, maximum);
        $finish;
    end
endmodule
