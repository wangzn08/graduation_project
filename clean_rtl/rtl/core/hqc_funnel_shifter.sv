// -----------------------------------------------------------------------------
// hqc_funnel_shifter
//   W-bit windowed shift used by the sparse x dense GF(2) multiplier.
//
//   y = ({w_hi, w_lo} >> (W - sh)) [W-1:0]
//
//   For the linear shift-accumulate this yields:
//       sh  > 0 : y = (w_hi << sh) | (w_lo >> (W - sh))
//       sh == 0 : y = w_hi
//
//   In the multiplier:  w_hi = current dense word b[m]  ("cur")
//                       w_lo = previous dense word b[m-1] ("prev")
//                       sh   = fine bit-offset (idx & (W-1))
//   so y is the contribution X^idx * b landing in result word (coarse + m),
//   exactly matching the C reference schoolbook_mul inner loop.
//
//   Pure combinational. Bit-exact, constant-time (no data-dependent branch).
// -----------------------------------------------------------------------------
module hqc_funnel_shifter #(
    parameter int W = 64
) (
    input  logic [W-1:0]             w_lo,  // previous word (b[m-1])
    input  logic [W-1:0]             w_hi,  // current  word (b[m])
    input  logic [$clog2(W)-1:0]     sh,    // fine shift, 0 .. W-1
    output logic [W-1:0]             y
);
    logic [2*W-1:0] cat;
    // (W - sh) ranges 1..W for sh in 0..W-1; shifting a 2W-bit value by up to W
    // is well defined, and the W=sh=0 -> shift by W case selects w_hi.
    always_comb begin
        cat = {w_hi, w_lo};
        y   = cat[ (W - sh) +: W ];
    end
endmodule
