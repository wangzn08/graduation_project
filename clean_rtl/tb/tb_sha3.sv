`timescale 1ns/1ps
`ifndef WHICH
 `define WHICH 256
`endif
module tb_sha3;
    localparam int MLEN   = 200;
    localparam int WHICH  = `WHICH;
    localparam int RATE   = (WHICH == 512) ? 72  : 136;
    localparam int OUTLEN = (WHICH == 512) ? 64  : 32;
    localparam string DF  = (WHICH == 512) ? "sha3d512" : "sha3d256";

    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, in_valid, fin, in_ready, done;
    logic [7:0] in_byte;
    logic [OUTLEN*8-1:0] digest;
    sha3_core #(.RATE(RATE), .OUTLEN(OUTLEN)) dut (
        .clk,.rst_n,.start,.in_valid,.in_byte,.fin,.in_ready,.digest,.done);

    logic [7:0] msg [0:MLEN-1];
    logic [7:0] dexp [0:OUTLEN-1];
    integer i, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/sha3msg.mem", msg);
        $readmemh($sformatf("../tb/vectors/%s.mem", DF), dexp);
        rst_n=0; start=0; in_valid=0; fin=0;
        repeat(3) @(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;

        in_valid=1; i=0;
        while (i < MLEN) begin
            in_byte = msg[i]; #1;                 // settle combinational in_ready
            if (in_ready) begin @(posedge clk); i=i+1; end  // consumed at this edge
            else @(posedge clk);                  // permuting: hold byte
        end
        in_valid=0;
        fin=1; @(posedge clk); fin=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>600) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for (i=0;i<OUTLEN;i++)
            if (digest[8*i +: 8] !== dexp[i]) begin
                if(errors<8) $display("MISMATCH byte %0d got %02h exp %02h", i, digest[8*i+:8], dexp[i]);
                errors=errors+1;
            end
        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (SHA3-%0d cycles=%0d)", WHICH, cyc);
        else begin $display("MISMATCH: %0d/%0d (SHA3-%0d)", errors, OUTLEN, WHICH); $fatal(1); end
        $finish;
    end
endmodule
