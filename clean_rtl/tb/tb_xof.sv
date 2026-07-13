`timescale 1ns/1ps
module tb_xof;
    localparam int NW=277;                       // VEC_N_SIZE_64 (hqc-1)
    localparam logic [63:0] TOPMASK = 64'h1f;    // BITMASK(17669,64) = (1<<5)-1
    logic clk=0; always #5 clk=~clk;
    logic rst_n, init, word_valid, word_ack, busy;
    logic [255:0] seed; logic [63:0] word_out;
    hqc_xof dut(.clk,.rst_n,.init,.seed,.word_out,.word_valid,.word_ack,.busy);

    logic [63:0] sw[0:3], he[0:NW-1], hr[0:NW-1];
    integer w, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/xofseed.mem", sw);
        $readmemh("../tb/vectors/xofh.mem", he);
        for (w=0;w<4;w++) seed[64*w +: 64] = sw[w];
        rst_n=0; init=0; word_ack=0; repeat(3)@(posedge clk); rst_n=1; @(posedge clk);
        init=1; @(posedge clk); init=0;
        cyc=0;
        for (w=0; w<NW; w++) begin
            while(!word_valid) begin @(posedge clk); cyc=cyc+1; if(cyc>20000) begin $display("MISMATCH timeout"); $fatal(1); end end
            hr[w]=word_out; word_ack=1; @(posedge clk); word_ack=0;
        end
        hr[NW-1] = hr[NW-1] & TOPMASK;           // vect_set_random masks top word
        errors=0;
        for (w=0;w<NW;w++) if (hr[w]!==he[w]) begin
            if(errors<8) $display("MISMATCH word %0d got %016h exp %016h", w, hr[w], he[w]); errors=errors+1; end
        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (xof/h NW=%0d)", NW);
        else begin $display("MISMATCH: %0d/%0d (xof)", errors, NW); $fatal(1); end
        $finish;
    end
endmodule
