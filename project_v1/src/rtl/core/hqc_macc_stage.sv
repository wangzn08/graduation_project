// -----------------------------------------------------------------------------
// hqc_macc_stage : the P-lane shift-accumulate datapath of the sparse x dense
// multiplier -- the part whose area scales with the parallelism knob P.
//
//   acc_out[p] = acc_in[p] ^ funnel(prev_p, cur_p, fine)
//   cur_p = b[base+p],  prev_p = b[base+p-1]  (prev_0 = group boundary)
//
// AREA-OPT NOTE: a "shared single barrel shift" variant (big = {cur,prev0};
// shl = big << fine; lanes = fixed slices) was tried and is bit-exact, but DC
// maps `<<` to a fast/large DesignWare barrel shifter (+25% area at P=2, delay
// 2.96->1.31 ns). Since the multiplier is clock-limited by control (3.63 ns),
// not by the funnel, the faster shifter buys nothing and costs area -> the
// per-lane variable part-select below is the area-optimal form. (measure-driven)
// -----------------------------------------------------------------------------
module hqc_macc_stage #(
    parameter int W = 64,
    parameter int P = 1
) (
    input  logic [P*W-1:0]        cur_flat,     // b[base + p],  p = 0..P-1
    input  logic [P*W-1:0]        acc_in_flat,  // acc[coarse+base + p]
    input  logic [W-1:0]          prev0,        // b[base-1] (group boundary)
    input  logic [$clog2(W)-1:0]  fine,         // idx & (W-1)
    output logic [P*W-1:0]        acc_out_flat
);
    genvar p;
    generate
        for (p = 0; p < P; p++) begin : g_lane
            logic [W-1:0] cur_p, prev_p, fnl;
            assign cur_p  = cur_flat[p*W +: W];
            assign prev_p = (p == 0) ? prev0 : cur_flat[(p-1)*W +: W];
            hqc_funnel_shifter #(.W(W)) u_fs (.w_lo(prev_p), .w_hi(cur_p), .sh(fine), .y(fnl));
            assign acc_out_flat[p*W +: W] = acc_in_flat[p*W +: W] ^ fnl;
        end
    endgenerate
endmodule
