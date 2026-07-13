// -----------------------------------------------------------------------------
// tb_macc : equivalence check for the area-optimized hqc_macc_stage.
// Compares the shared-barrel DUT against a per-lane funnel reference over random
// inputs. Pass signature: "SIM RESULT: ALL TESTS PASSED".  +define+P=1|2|4|8.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
`ifndef P
 `define P 2
`endif
module tb_macc;
    localparam int W = 64;
    localparam int P = `P;

    logic [P*W-1:0] cur_flat, acc_in_flat, acc_out;
    logic [W-1:0]   prev0;
    logic [$clog2(W)-1:0] fine;

    hqc_macc_stage #(.W(W), .P(P)) dut (
        .cur_flat, .acc_in_flat, .prev0, .fine, .acc_out_flat(acc_out));

    // reference funnel: y = {hi,lo}[(W-sh)+:W]  ( = (hi<<sh)|(lo>>(W-sh)), sh==0->hi )
    function automatic [W-1:0] funnel(input [W-1:0] lo, input [W-1:0] hi,
                                      input [$clog2(W)-1:0] sh);
        logic [2*W-1:0] cat;
        cat = {hi, lo};
        funnel = cat[(W-sh) +: W];
    endfunction

    integer t, p, errors;
    logic [W-1:0] exp, cur_p, prev_p;
    initial begin
        errors = 0;
        for (t = 0; t < 20000; t++) begin
            for (p = 0; p < P; p++) begin
                cur_flat[p*W +: W]    = {$random, $random};
                acc_in_flat[p*W +: W] = {$random, $random};
            end
            prev0 = {$random, $random};
            fine  = $random;                 // 0..63 (6-bit)
            #1;
            for (p = 0; p < P; p++) begin
                cur_p  = cur_flat[p*W +: W];
                prev_p = (p == 0) ? prev0 : cur_flat[(p-1)*W +: W];
                exp    = acc_in_flat[p*W +: W] ^ funnel(prev_p, cur_p, fine);
                if (acc_out[p*W +: W] !== exp) begin
                    if (errors < 8)
                        $display("MISMATCH t=%0d lane=%0d fine=%0d got %016h exp %016h",
                                 t, p, fine, acc_out[p*W +: W], exp);
                    errors = errors + 1;
                end
            end
        end
        if (errors == 0) $display("SIM RESULT: ALL TESTS PASSED  (macc P=%0d, 20000 vec)", P);
        else begin $display("MISMATCH: %0d errors (macc P=%0d)", errors, P); $fatal(1); end
        $finish;
    end
endmodule
