// -----------------------------------------------------------------------------
// reed_solomon_encode : systematic RS(N1,K) encoder over GF(256) (Stage 4).
//
// Matches the C reference reed_solomon_encode: a Galois LFSR with NPAR = N1-K
// parity registers driven by the generator polynomial. One message byte/cycle:
//   gate    = msg[K-1-i] ^ cdw[NPAR-1]
//   cdw[k] <= cdw[k-1] ^ gf_mul(gate, RS_POLY[k])   (k = NPAR-1..1)
//   cdw[0] <= gf_mul(gate, RS_POLY[0])
// After K bytes: codeword = parity(cdw[0..NPAR-1]) ∥ msg(K bytes).
// Defaults = hqc-1 (N1=46,K=16); RS_POLY[0..NPAR-1] = first NPAR generator coefs.
// -----------------------------------------------------------------------------
module reed_solomon_encode #(
    parameter int N1 = 46,
    parameter int K  = 16
) (
    input  logic              clk,
    input  logic              rst_n,
    input  logic              start,
    input  logic [K*8-1:0]    msg_flat,     // msg byte i = msg_flat[8i +: 8]
    output logic [N1*8-1:0]   cdw_flat,     // cdw byte i = cdw_flat[8i +: 8]
    output logic              busy,
    output logic              done
);
    localparam int NPAR = N1 - K;           // parity bytes (= 2*DELTA)

    // hqc-1 generator polynomial, coefs 0..NPAR-1 (trailing monic 1 unused)
    localparam logic [7:0] RS_POLY [0:NPAR-1] = '{
        8'd89,  8'd69,  8'd153, 8'd116, 8'd176, 8'd117, 8'd111, 8'd75,
        8'd73,  8'd233, 8'd242, 8'd233, 8'd65,  8'd210, 8'd21,  8'd139,
        8'd103, 8'd173, 8'd67,  8'd118, 8'd105, 8'd210, 8'd174, 8'd110,
        8'd74,  8'd69,  8'd228, 8'd82,  8'd255, 8'd181};

    logic [7:0] cdw [0:NPAR-1];
    logic [$clog2(K+1)-1:0] i;
    logic running, done_r;

    // gate = current message byte (reverse order) XOR top parity register
    logic [7:0] msgbyte, gate;
    assign msgbyte = msg_flat[8*(K-1-i) +: 8];
    assign gate    = msgbyte ^ cdw[NPAR-1];

    // NPAR constant-coefficient GF multiplies
    logic [7:0] prod [0:NPAR-1];
    genvar g;
    generate for (g = 0; g < NPAR; g++)
        gf256_mul u_mul (.a(gate), .b(RS_POLY[g]), .p(prod[g]));
    endgenerate

    assign busy = running;
    assign done = done_r;

    // codeword output: parity then message
    genvar c;
    generate
        for (c = 0; c < NPAR; c++) assign cdw_flat[8*c +: 8] = cdw[c];
        for (c = 0; c < K;    c++) assign cdw_flat[8*(NPAR + c) +: 8] = msg_flat[8*c +: 8];
    endgenerate

    integer k;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            i <= '0; running <= 1'b0; done_r <= 1'b0;
            for (k = 0; k < NPAR; k++) cdw[k] <= 8'd0;
        end else begin
            done_r <= 1'b0;
            if (start) begin
                i <= '0; running <= 1'b1;
                for (k = 0; k < NPAR; k++) cdw[k] <= 8'd0;
            end else if (running) begin
                cdw[0] <= prod[0];
                for (k = 1; k < NPAR; k++) cdw[k] <= cdw[k-1] ^ prod[k];
                if (i == K[$clog2(K+1)-1:0] - 1) begin running <= 1'b0; done_r <= 1'b1; end
                i <= i + 1'b1;
            end
        end
    end
endmodule
