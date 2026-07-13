`timescale 1ns/1ps
`ifndef HCASE
 `define HCASE 1
`endif
module tb_hash;
    // HCASE 1 = hash_i (SHA3-512, 33B);  2 = hash_h (SHA3-256, PK+1 = 2242B)
    localparam int HCASE  = `HCASE;
    localparam int RATE   = (HCASE==2) ? 136 : 72;
    localparam int OUTLEN = (HCASE==2) ? 32  : 64;
    localparam int MSGLEN = (HCASE==2) ? 2242 : 33;
    localparam string MF  = (HCASE==2) ? "hh_msg" : "hi_msg";
    localparam string DF  = (HCASE==2) ? "hh_dig" : "hi_dig";

    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, busy, done;
    logic [MSGLEN*8-1:0] msg_flat;
    logic [$clog2(MSGLEN+1)-1:0] msg_len;
    logic [OUTLEN*8-1:0] digest;
    hqc_sha3_hash #(.RATE(RATE), .OUTLEN(OUTLEN), .MSGBYTES(MSGLEN)) dut (
        .clk,.rst_n,.start,.msg_flat,.msg_len,.digest,.busy,.done);

    logic [7:0] mb [0:MSGLEN-1];
    logic [7:0] de [0:OUTLEN-1];
    integer i, errors, cyc;
    initial begin
        $readmemh($sformatf("../tb/vectors/%s.mem", MF), mb);
        $readmemh($sformatf("../tb/vectors/%s.mem", DF), de);
        for (i=0;i<MSGLEN;i++) msg_flat[8*i +: 8] = mb[i];
        msg_len = MSGLEN[$clog2(MSGLEN+1)-1:0];
        rst_n=0; start=0; repeat(3) @(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>20000) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for (i=0;i<OUTLEN;i++)
            if (digest[8*i +: 8] !== de[i]) begin
                if(errors<8) $display("MISMATCH byte %0d got %02h exp %02h", i, digest[8*i+:8], de[i]);
                errors=errors+1;
            end
        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (hash case %0d, SHA3-%0d, %0dB, cycles=%0d)", HCASE, OUTLEN*8>256?512:256, MSGLEN, cyc);
        else begin $display("MISMATCH: %0d/%0d (hash case %0d)", errors, OUTLEN, HCASE); $fatal(1); end
        $finish;
    end
endmodule
