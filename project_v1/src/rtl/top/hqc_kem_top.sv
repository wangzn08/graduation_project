// Production HQC-128 KEM top. The external contract stays parameter-compatible;
// the implementation is one shared 128-bit fast core for all three modes.
module hqc_kem_top import hqc_kem_pkg::*; #(
    parameter int VARIANT = 1,
    parameter int N       = 17669,
    parameter int NWORDS  = 277,
    parameter int MAX_W   = 75,
    parameter int LOGN    = 15,
    parameter int W       = 64,
    parameter int OMEGA   = 66,
    parameter int N1      = 46,
    parameter int K       = 16,
    parameter int N2      = 384,
    parameter int MULT    = 3,
    parameter int DELTA   = 15,
    parameter int OMEGA_R = 75,
    parameter int OMEGA_E = 75,
    parameter int P       = 8
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  mode_e        mode,
    input  logic [255:0] seed,
    input  logic [255:0] seed_ek_in,
    input  logic [127:0] m_in,
    input  logic [127:0] salt_in,
    input  logic [255:0] seed_dk_in,
    input  logic [127:0] sigma_in,
    input  logic [63:0]  key_data,
    input  logic         key_valid,
    output logic         key_ready,
    input  logic         key_last,
    input  logic [63:0]  ct_data,
    input  logic         ct_valid,
    output logic         ct_ready,
    input  logic         ct_last,
    output logic [255:0] seed_ek,
    output logic [255:0] seed_dk,
    input  logic [1:0]   rd_vec,
    input  logic [9:0]   rd_addr,
    output logic [63:0]  rd_data,
    output logic         rd_valid,
    output logic [255:0] k_out,
    output logic         busy,
    output logic         done
);
    hqc_kem_fast_core #(
        .VARIANT(VARIANT), .N(N), .NWORDS(NWORDS), .MAX_W(MAX_W),
        .LOGN(LOGN), .W(W), .OMEGA(OMEGA), .N1(N1), .K(K), .N2(N2),
        .MULT(MULT), .DELTA(DELTA), .OMEGA_R(OMEGA_R), .OMEGA_E(OMEGA_E),
        .P(P)
    ) u_fast_core (
        .clk, .rst_n, .start, .mode, .seed, .seed_ek_in, .m_in, .salt_in,
        .seed_dk_in, .sigma_in, .key_data, .key_valid, .key_ready, .key_last,
        .ct_data, .ct_valid, .ct_ready, .ct_last, .seed_ek, .seed_dk,
        .rd_vec, .rd_addr, .rd_data, .rd_valid, .k_out, .busy, .done
    );
endmodule
