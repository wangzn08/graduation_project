module hqc_kem_fast_core import hqc_kem_pkg::*; #(
    parameter int VARIANT = 1,
    parameter int N = 17669,
    parameter int NWORDS = 277,
    parameter int MAX_W = 75,
    parameter int LOGN = 15,
    parameter int W = 64,
    parameter int OMEGA = 66,
    parameter int N1 = 46,
    parameter int K = 16,
    parameter int N2 = 384,
    parameter int MULT = 3,
    parameter int DELTA = 15,
    parameter int OMEGA_R = 75,
    parameter int OMEGA_E = 75,
    parameter int P = 2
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
    logic keygen_start;
    assign keygen_start = start && (mode == KEYGEN);
    assign key_ready = 1'b0;
    assign ct_ready = 1'b0;
    assign k_out = '0;

    // P is retained only for exact hqc_kem_top parameter compatibility.  The
    // candidate datapath is fixed to the reviewed B=128, l=4 multiplier.
    hqc_kem_seq_fast #(.N(N), .LOGN(LOGN), .OMEGA(OMEGA)) u_seq (
        .clk, .rst_n, .start(keygen_start), .seed, .seed_ek, .seed_dk,
        .rd_addr, .rd_data, .rd_valid, .busy, .done
    );

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (rst_n && start && !busy)
            assert (mode == KEYGEN)
                else $error("hqc_kem_fast_core implements KEYGEN only");
        if (rst_n && rd_valid)
            assert (rd_vec == 2'd0)
                else $error("Fast keygen candidate exposes only the s vector");
    end
`endif

    wire unused_inputs = ^{VARIANT[0], NWORDS[0], MAX_W[0], W[0], N1[0], K[0],
                           N2[0], MULT[0], DELTA[0], OMEGA_R[0], OMEGA_E[0], P[0],
                           seed_ek_in, m_in, salt_in, seed_dk_in, sigma_in,
                           key_data, key_valid, key_last, ct_data, ct_valid, ct_last,
                           rd_vec};
endmodule
