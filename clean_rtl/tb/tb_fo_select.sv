`timescale 1ns/1ps
module tb_fo_select;
    localparam int NU=277, NV=276, W=64, SS=32;
    logic decrypt_ok; logic [NU*W-1:0] u,u_p; logic [NV*W-1:0] v,v_p;
    logic [127:0] salt,salt_p; logic [SS*8-1:0] k_prime,k_bar,K; logic match;
    hqc_fo_select #(.NU(NU),.NV(NV),.W(W),.SS(SS)) dut(.decrypt_ok,.u,.u_p,.v,.v_p,.salt,.salt_p,.k_prime,.k_bar,.K,.match);

    integer errors=0; integer t;
    task check(input string name, input exp_match);
        #1;
        if (match !== exp_match) begin $display("MISMATCH %s: match=%b exp=%b",name,match,exp_match); errors++; end
        else if (K !== (exp_match ? k_prime : k_bar)) begin $display("MISMATCH %s: K wrong",name); errors++; end
    endtask
    initial begin
        // base: everything equal
        for (t=0;t<NU;t++) begin u[t*W+:W]=t*64'h9e3779b97f4a7c15+1; u_p[t*W+:W]=u[t*W+:W]; end
        for (t=0;t<NV;t++) begin v[t*W+:W]=t*64'hc2b2ae3d27d4eb4f+3; v_p[t*W+:W]=v[t*W+:W]; end
        salt=128'hdead_beef_cafe_f00d_0123_4567_89ab_cdef; salt_p=salt;
        k_prime=256'h1111_2222_3333_4444_5555_6666_7777_8888_9999_aaaa_bbbb_cccc_dddd_eeee_ffff_0000;
        k_bar  =256'hffff_eeee_dddd_cccc_bbbb_aaaa_9999_8888_7777_6666_5555_4444_3333_2222_1111_0000;

        decrypt_ok=1;                       check("all-match", 1'b1);
        v_p[5*W+:W]=v_p[5*W+:W]^64'h1; check("v-mismatch", 1'b0); v_p[5*W+:W]=v[5*W+:W];
        u_p[9*W+:W]=u_p[9*W+:W]^64'h2; check("u-mismatch", 1'b0); u_p[9*W+:W]=u[9*W+:W];
        salt_p=salt^128'h4;                 check("salt-mismatch", 1'b0); salt_p=salt;
        decrypt_ok=0;                       check("decrypt-fail", 1'b0);
        decrypt_ok=1;                       check("recover-match", 1'b1);

        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (fo_select 6 cases)");
        else begin $display("MISMATCH: %0d (fo_select)",errors); $fatal(1); end
        $finish;
    end
endmodule
