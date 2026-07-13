// -----------------------------------------------------------------------------
// keccak_f1600 : Keccak-f[1600] permutation core (Stage 2, real).
//
// 24 rounds, ONE round/cycle. State = 25 lanes x 64 bit, lane(x,y)=x+5y, with
// lane i packed at state_in/out[64*i +: 64] (matches the HQC C reference
// fips202.c, uint64_t state[25]). Each round: theta, rho, pi, chi, iota.
// Verified bit-exact vs that reference (tb_keccak / gen_keccak_vectors).
//
// Interface unchanged from the stub so hqc_top keeps elaborating:
//   start -> (load) -> 24 rounds -> done pulse; state_out holds the result.
// -----------------------------------------------------------------------------
module keccak_f1600 (
    input  logic          clk,
    input  logic          rst_n,
    input  logic          start,
    input  logic [1599:0] state_in,
    output logic [1599:0] state_out,
    output logic          done
);
    // rho rotation offsets, indexed by lane = x+5y
    localparam int RHO [0:24] = '{
         0,  1, 62, 28, 27,
        36, 44,  6, 55, 20,
         3, 10, 43, 25, 39,
        41, 45, 15, 21,  8,
        18,  2, 61, 56, 14};

    function automatic logic [63:0] rotl64(input logic [63:0] v, input int n);
        rotl64 = (n == 0) ? v : ((v << n) | (v >> (64 - n)));
    endfunction

    function automatic logic [63:0] rc(input logic [4:0] r);
        case (r)
            5'd0 : rc = 64'h0000000000000001; 5'd1 : rc = 64'h0000000000008082;
            5'd2 : rc = 64'h800000000000808a; 5'd3 : rc = 64'h8000000080008000;
            5'd4 : rc = 64'h000000000000808b; 5'd5 : rc = 64'h0000000080000001;
            5'd6 : rc = 64'h8000000080008081; 5'd7 : rc = 64'h8000000000008009;
            5'd8 : rc = 64'h000000000000008a; 5'd9 : rc = 64'h0000000000000088;
            5'd10: rc = 64'h0000000080008009; 5'd11: rc = 64'h000000008000000a;
            5'd12: rc = 64'h000000008000808b; 5'd13: rc = 64'h800000000000008b;
            5'd14: rc = 64'h8000000000008089; 5'd15: rc = 64'h8000000000008003;
            5'd16: rc = 64'h8000000000008002; 5'd17: rc = 64'h8000000000000080;
            5'd18: rc = 64'h000000000000800a; 5'd19: rc = 64'h800000008000000a;
            5'd20: rc = 64'h8000000080008081; 5'd21: rc = 64'h8000000000008080;
            5'd22: rc = 64'h0000000080000001; 5'd23: rc = 64'h8000000080008008;
            default: rc = 64'h0;
        endcase
    endfunction

    typedef enum logic [1:0] {S_IDLE, S_RUN, S_FIN} st_t;
    st_t st;
    logic [4:0]  rnd;
    logic [63:0] A [0:24];

    // ---- one Keccak round (combinational) ----
    logic [63:0] C [0:4], D [0:4], Ath [0:24], B [0:24], nextA [0:24];
    always_comb begin
        for (int x = 0; x < 5; x++)
            C[x] = A[x] ^ A[x+5] ^ A[x+10] ^ A[x+15] ^ A[x+20];     // theta C
        for (int x = 0; x < 5; x++)
            D[x] = C[(x+4)%5] ^ rotl64(C[(x+1)%5], 1);              // theta D
        for (int x = 0; x < 5; x++)
            for (int y = 0; y < 5; y++)
                Ath[x+5*y] = A[x+5*y] ^ D[x];                       // theta apply
        for (int x = 0; x < 5; x++)
            for (int y = 0; y < 5; y++)
                B[y + 5*((2*x+3*y)%5)] = rotl64(Ath[x+5*y], RHO[x+5*y]); // rho+pi
        for (int x = 0; x < 5; x++)
            for (int y = 0; y < 5; y++)
                nextA[x+5*y] = B[x+5*y] ^ ((~B[((x+1)%5)+5*y]) & B[((x+2)%5)+5*y]); // chi
        nextA[0] = nextA[0] ^ rc(rnd);                              // iota
    end

    always_comb for (int i = 0; i < 25; i++) state_out[64*i +: 64] = A[i];
    assign done = (st == S_FIN);
    // busy implied by st != S_IDLE (not exported; matches stub)

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= S_IDLE; rnd <= '0;            // [R16] A is datapath (loaded before use)
        end else begin
            unique case (st)
                S_IDLE: if (start) begin
                    for (int i = 0; i < 25; i++) A[i] <= state_in[64*i +: 64];
                    rnd <= '0; st <= S_RUN;
                end
                S_RUN: begin
                    for (int i = 0; i < 25; i++) A[i] <= nextA[i];
                    if (rnd == 5'd23) st <= S_FIN; else rnd <= rnd + 1'b1;
                end
                S_FIN: st <= S_IDLE;
                default: st <= S_IDLE;
            endcase
        end
    end
endmodule
