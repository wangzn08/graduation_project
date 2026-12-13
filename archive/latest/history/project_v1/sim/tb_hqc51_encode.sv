module tb_hqc51_encode;
    timeunit 1ns;
    timeprecision 1ps;
    logic clk=0, rst_n=0, start=0, in_valid=0, out_ready=0;
    always #4 clk=~clk;
    logic [127:0] in_word;
    wire [127:0] out_word;
    wire [15:0] out_keep;
    wire in_ready, out_valid, out_last, busy, done;
    byte unsigned m[16], em[2208];
    string vectors, base;

    hqc_codec_encode_only #(.HQC51(1)) dut(
        .clk,.rst_n,.start,.in_word,.in_keep(16'hffff),.in_valid,.in_last(1'b1),
        .in_ready,.out_word,.out_keep,.out_valid,.out_last,.out_ready,.busy,.done);

    initial begin
        if (!$value$plusargs("vectors=%s", vectors)) $fatal(1,"Missing vector directory");
        repeat (3) @(negedge clk);
        rst_n=1;
        for (int i=0; i<100; i++) begin
            int words, ticks;
            base=$sformatf("%s/case_%0d%0d%0d",vectors,i/100,i/10%10,i%10);
            foreach (m[j]) m[j]='x;
            foreach (em[j]) em[j]='x;
            $readmemh({base,"_m.mem"},m);
            $readmemh({base,"_em.mem"},em);
            foreach (m[j]) begin
                if ($isunknown(m[j])) $fatal(1,"Missing input case=%0d byte=%0d",i,j);
                in_word[8*j +:8]=m[j];
            end
            foreach (em[j]) if ($isunknown(em[j])) $fatal(1,"Missing oracle case=%0d byte=%0d",i,j);
            start=1;
            @(negedge clk);
            start=0;
            if (!busy || !in_ready) $fatal(1,"Start not accepted case=%0d",i);
            repeat (i%3) @(negedge clk);
            in_valid=1;
            @(negedge clk);
            in_valid=0;
            words=0;
            ticks=0;
            while (!done && ticks<220) begin
                out_ready=(ticks%7 != 0);
                if (out_valid) begin
                    if (words<138) begin
                        if ({out_last,out_keep} !== {1'b0,16'hffff}) $fatal(1,"Data beat metadata");
                        for (int j=0;j<16;j++)
                            if (out_word[8*j +:8] !== em[16*words+j])
                                $fatal(1,"Codeword mismatch case=%0d word=%0d byte=%0d",i,words,j);
                    end else if (words!=138 || {out_last,out_keep,out_word} !== {1'b1,16'h0001,128'b0})
                        $fatal(1,"Expected one zero padding beat after the codeword");
                    if (out_ready) words++;
                end
                ticks++;
                @(negedge clk);
            end
            if (!done || words!=139) $fatal(1,"Encoder timeout/length case=%0d words=%0d",i,words);
            @(negedge clk);
        end
        $display("HQC51 CODE ENCODE PASS: 100 cases, 220800 codeword bytes");
        $finish;
    end
endmodule
