`timescale 1ns/1ps
module tb_hqc51_secret_sampler #(parameter int LIMB_W=0);
    localparam int CASES=132, WEIGHT=67, WORDS=LIMB_W==0 ? 67 : 72;
    localparam int BASE_CYCLES=LIMB_W==0 ? 139 : WORDS+WEIGHT*(256/(LIMB_W==0 ? 1 : LIMB_W))+70;
    logic clk=0,rst_n=0,start=0;
    wire rand_ready,busy,done,idx_valid;
    wire [6:0] idx_addr;
    wire [14:0] idx_data;
    logic [31:0] entropy[0:CASES*WORDS-1];
    logic [14:0] expected[0:CASES*WEIGHT-1];
    logic [17668:0] seen;
    logic [3:0] trace[0:2047];
    int c, sent, cycle, written, reference_cycles, stalls;
    bit gapped;
    wire rand_valid=sent<WORDS && !(gapped && cycle%11<2);
    wire [31:0] rand_word=rand_valid ? entropy[c*WORDS+sent] : 32'd0;
    string tag;
    always #5 clk=~clk;
    hqc51_secret_sampler_ooc #(.LIMB_W(LIMB_W)) dut
        (.clk,.rst_n,.start,.rand_word,.rand_valid,.rand_ready,.busy,.done,.idx_valid,.idx_addr,.idx_data);

    initial begin
        gapped=$test$plusargs("gapped");
        tag=LIMB_W==0 ? "a" : "b";
        $readmemh({tag,"_rng.mem"},entropy);
        $readmemh({tag,"_indices.mem"},expected);
        repeat (3) @(negedge clk);
        rst_n=1;
        for (c=0;c<CASES;c++) begin
            sent=0; written=0; cycle=0; seen='0; stalls=0;
            start=1;
            @(negedge clk);
            start=0;
            while (1) begin
                logic [3:0] control;
                bit advance;
                if (!busy || cycle>=2048) $fatal(1,"Invalid schedule case=%0d cycle=%0d",c,cycle);
                control={busy,done,rand_ready,idx_valid};
                if (c==0) trace[cycle]=control;
                else if (control!==trace[cycle]) $fatal(1,"Data-dependent control case=%0d",c);
                if (idx_valid) begin
                    if (written>=WEIGHT || idx_addr!==7'(WEIGHT-1-written) || $isunknown(idx_data))
                        $fatal(1,"Invalid retirement order case=%0d",c);
                    if (idx_data>=17669 || seen[idx_data] ||
                        idx_data!==expected[c*WEIGHT+int'(idx_addr)])
                        $fatal(1,"Invalid position case=%0d addr=%0d got=%0d expected=%0d",
                               c,idx_addr,idx_data,expected[c*WEIGHT+int'(idx_addr)]);
                    seen[idx_data]=1;
                    written++;
                end
                if (done) break;
                @(posedge clk);
                advance=rand_valid && rand_ready;
                if (rand_ready && !rand_valid) stalls++;
                @(negedge clk);
                if (advance) sent++;
                cycle++;
            end
            if (sent!=WORDS || written!=WEIGHT) $fatal(1,"Incomplete transaction case=%0d",c);
            if (cycle!=BASE_CYCLES+stalls || (gapped && stalls==0))
                $fatal(1,"Latency does not match the public-stall schedule");
            if (c==0) reference_cycles=cycle;
            else if (cycle!=reference_cycles) $fatal(1,"Data-dependent latency case=%0d",c);
            @(negedge clk);
            if (busy || done || idx_valid) $fatal(1,"Sampler did not return to idle");
        end
        $display("SECRET SAMPLER PASS limb=%0d cases=%0d clocks=%0d bytes=%0d gapped=%0d",
                 LIMB_W,CASES,reference_cycles,4*WORDS,gapped);
        $finish;
    end
    initial #2000000 $fatal(1,"Testbench timeout");
endmodule
