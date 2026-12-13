`timescale 1ns/1ps
`define KG_SEQ dut.u_fast_core.u_seq
module tb_hqc51_keygen;
    // Encodings of the corresponding sequencer enum in docs/source.json.
    localparam logic [6:0] SEQ_ST_Y_SAMPLE = 7'd2;
    localparam logic [6:0] SEQ_ST_X_SAMPLE = 7'd4;
    localparam logic [6:0] SEQ_ST_DONE = 7'd17;

    import hqc_kem_pkg::*;
    logic clk = 0, rst_n = 0, start = 0;
    always #(6.667/2) clk = ~clk;
    logic [255:0] seed, seed_ek, seed_dk;
    logic [9:0] rd_addr = '1;
    wire [63:0] rd_data;
    wire rd_valid, busy, done;
    hqc_kem_top dut (
        .clk, .rst_n, .start, .mode(KEYGEN), .seed,
        .seed_ek_in('0), .m_in('0), .salt_in('0), .seed_dk_in('0), .sigma_in('0),
        .key_data('0), .key_valid(1'b0), .key_ready(), .key_last(1'b0),
        .ct_data('0), .ct_valid(1'b0), .ct_ready(), .ct_last(1'b0),
        .seed_ek, .seed_dk, .rd_vec(2'd0), .rd_addr, .rd_data, .rd_valid,
        .k_out(), .busy, .done
    );

    logic [7:0] dk[0:31], pk[0:2240], pke_dk[0:31];
    string vectors, base;
    int count, minimum = 2147483647, maximum = 0;
`ifdef HQC51_KEM_RELEASE
    bit late_commit=$test$plusargs("late_commit");
    int stall_y, stall_remaining;
`endif
    initial begin
        if (!$value$plusargs("vectors=%s", vectors)) $fatal(1,"Missing vectors");
        if (!$value$plusargs("cases=%d", count)) count = 100;
`ifdef HQC51_KEM_RELEASE
        void'($value$plusargs("keygen_stall_y=%d", stall_y));
`endif
        if (count < 1 || count > 100) $fatal(1,"Invalid test count");
        wait (glbl.GSR === 1'b0);
        repeat (5) @(negedge clk);
        rst_n = 1;
        wait (dut.u_fast_core.u_seq.vectors_ready);
        for (int i=0; i<count; i++) begin
            int cycles;
`ifdef HQC51_KEM_RELEASE
            int commit_edge, y_edge, x_edge;
`endif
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
`ifdef HQC51_KEM_RELEASE
            commit_edge = -1;
            y_edge = -1;
            x_edge = -1;
            stall_remaining = stall_y;
            rd_addr = '0;
`endif
            while (!done && cycles < 22000) begin
`ifdef HQC51_KEM_RELEASE
                if (`KG_SEQ.state_q == SEQ_ST_Y_SAMPLE && stall_remaining > 0) begin
                    force `KG_SEQ.tb_stall_y = 1'b1;
                    stall_remaining--;
                    if (stall_remaining == 0) $display("KG_STALL_Y applied=%0d",stall_y);
                end else if (stall_y > 0) begin
                    release `KG_SEQ.tb_stall_y;
                end
                if ({busy,rd_valid,rd_data,seed_ek,seed_dk} !== {1'b1,577'b0})
                    $fatal(1,"KeyGen port trace changed before release at cycle %0d",cycles);
                if (dut.u_fast_core.u_seq.state_q==SEQ_ST_DONE &&
                    !dut.u_fast_core.u_seq.host_write_pending && commit_edge<0) commit_edge=cycles;
                if (`KG_SEQ.samp_done && `KG_SEQ.state_q == SEQ_ST_Y_SAMPLE)
                    y_edge=cycles;
                if (`KG_SEQ.samp_done && `KG_SEQ.state_q == SEQ_ST_X_SAMPLE)
                    x_edge=cycles;
                if (late_commit && cycles==10998) begin
                    $display("KG_DEADLINE_TEST injected pending write before release");
                    force dut.u_fast_core.u_seq.host_write_pending=1'b1;
                end
`endif
                @(negedge clk);
                cycles++;
            end
            if (!done) $fatal(1,"KeyGen timeout case=%0d",i);
`ifdef HQC51_KEM_RELEASE
            if (commit_edge < 0 && `KG_SEQ.state_q == SEQ_ST_DONE && !`KG_SEQ.host_write_pending)
                commit_edge=cycles;
            if (cycles!=11000 || busy!==1'b0 || commit_edge<0)
                $fatal(1,"KeyGen deadline mismatch case=%0d cycles=%0d",i,cycles);
            $display("KG_DEADLINE_TEST case=%0d commit=%0d release=%0d",i,commit_edge,cycles);
            if (y_edge < 0 || x_edge <= y_edge) $fatal(1,"Missing KeyGen Support1 phase markers");
            $display("KG_SUPPORT1 case=%0d Y_edge=%0d Y_bytes=%0d X_edge=%0d X_bytes=%0d",
                     i,y_edge,`KG_SEQ.y_rand_bytes_used_q,x_edge,`KG_SEQ.x_rand_bytes_used_q);
`endif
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
`ifdef HQC51_KEM_RELEASE
                if (done !== 1'b0) $fatal(1,"KeyGen done did not deassert after one clock");
`endif
                if (rd_valid !== 1'b1 || rd_data !== expected)
                    $fatal(1,"s case=%0d word=%0d got=%h expected=%h", i,word,rd_data,expected);
            end
            rd_addr = '1;
        end
        $display("HQC51 KEYGEN PASS: cases=%0d cycles=%0d..%0d",count,minimum,maximum);
        $finish;
    end
    initial begin
        #160000000;
        $fatal(1,"Testbench timeout");
    end
endmodule
`undef KG_SEQ
