// -----------------------------------------------------------------------------
// hqc_fo_select : Fujisaki-Okamoto decision for HQC decaps (Stage 6b).
// Re-encryption check + constant-time shared-secret select, mirroring C
// crypto_kem_dec:
//   match = decrypt_ok & (u==u') & (v==v') & (salt==salt')
//   K = match ? K_theta'[0:31] : K_bar      (byte-wise CT mask)
// Combinational; sits between the (verified) PKE decrypt/encrypt + G/J hashes.
// -----------------------------------------------------------------------------
module hqc_fo_select #(
    parameter int NU   = 277,   // u words (VEC_N_SIZE_64)
    parameter int NV   = 276,   // v words (VEC_N1N2_SIZE_64)
    parameter int W    = 64,
    parameter int SS   = 32     // shared-secret bytes
) (
    input  logic               decrypt_ok,
    input  logic [NU*W-1:0]    u,  u_p,
    input  logic [NV*W-1:0]    v,  v_p,
    input  logic [127:0]       salt, salt_p,
    input  logic [SS*8-1:0]    k_prime,
    input  logic [SS*8-1:0]    k_bar,
    output logic [SS*8-1:0]    K,
    output logic               match
);
    logic u_eq, v_eq, salt_eq;
    assign u_eq    = (u == u_p);
    assign v_eq    = (v == v_p);
    assign salt_eq = (salt == salt_p);
    assign match   = decrypt_ok & u_eq & v_eq & salt_eq;

    // constant-time byte-wise select (matches C: (K' & mask) ^ (K_bar & ~mask))
    assign K = ({(SS*8){match}} & k_prime) | ({(SS*8){~match}} & k_bar);
endmodule
