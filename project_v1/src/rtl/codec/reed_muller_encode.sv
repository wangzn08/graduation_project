// -----------------------------------------------------------------------------
// reed_muller_encode : duplicated Reed-Muller RM(1,7) encoder (Stage 5).
// Per message byte -> a 128-bit RM(1,7) codeword (combinational, matches C
// encode()), replicated MULT times to fill N2 bits. One byte/cycle.
// Codeword bit p (0..127): u32[p/32] bit (p%32); packed cw = {u32[3..0]}.
// Defaults hqc-1: N1=46, N2=384, MULT=3.
// -----------------------------------------------------------------------------
module reed_muller_encode #(
    parameter int N1   = 46,
    parameter int N2   = 384,
    parameter int MULT = 3,
    parameter int COMB = 0             // 0: registered codeword (N1 cycles) ;
                                       // 1: combinational word-read (no cdw register,
                                       //    no flat expansion -- one rm_word per read)
) (
    input  logic              clk,
    input  logic              rst_n,
    input  logic              start,
    input  logic [N1*8-1:0]   msg_flat,
    output logic [N1*N2-1:0]  cdw_flat,   // used when COMB==0
    // COMB==1 word-read: rd_word is the 64-bit codeword word at rd_addr, computed
    // combinationally from the (held) message -- only the addressed block's rm_word.
    input  logic [9:0]        rd_addr,
    output logic [63:0]       rd_word,
    output logic              busy,
    output logic              done
);
    localparam int NBW = N2/64;        // 64-bit words per block (384/64 = 6)
    function automatic logic [127:0] rm_word(input logic [7:0] m);
        logic [31:0] fw, u0, u1, u2, u3;
        fw  = {32{m[7]}};
        fw ^= {32{m[0]}} & 32'haaaaaaaa;
        fw ^= {32{m[1]}} & 32'hcccccccc;
        fw ^= {32{m[2]}} & 32'hf0f0f0f0;
        fw ^= {32{m[3]}} & 32'hff00ff00;
        fw ^= {32{m[4]}} & 32'hffff0000;
        u0 = fw;
        fw ^= {32{m[5]}}; u1 = fw;
        fw ^= {32{m[6]}}; u3 = fw;
        fw ^= {32{m[5]}}; u2 = fw;
        return {u3, u2, u1, u0};
    endfunction

    generate
    if (COMB != 0) begin : g_comb
        // Word-read: the codeword word at rd_addr is a pure function of ONE message
        // byte (msg_flat held stable by the caller -- the RS encoder holds its
        // output). Compute just that block's 128-bit rm_word and pick the half:
        //   block = rd_addr/NBW ;  word wj = rd_addr%NBW ;  since NBW even,
        //   wj is even -> low 64b, odd -> high 64b, and wj[0] == rd_addr[0].
        // No 17.7k-bit cdw register and no 46x rm_word flat expansion.
        wire [7:0]   byte_sel = msg_flat[8*(rd_addr/NBW) +: 8];
        wire [127:0] cw       = rm_word(byte_sel);
        assign rd_word  = rd_addr[0] ? cw[127:64] : cw[63:0];
        assign cdw_flat = '0;                     // unused in COMB word-read mode
        logic done_c;
        always_ff @(posedge clk or negedge rst_n)
            if (!rst_n) done_c <= 1'b0; else done_c <= start;
        assign done = done_c;
        assign busy = 1'b0;
    end else begin : g_seq
        assign rd_word = '0;                      // unused in registered mode
        logic [$clog2(N1+1)-1:0] i;
        logic running, done_r;
        logic [127:0] cw;
        assign cw = rm_word(msg_flat[8*i +: 8]);
        assign busy = running;
        assign done = done_r;
        integer c;
        always_ff @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin i <= '0; running <= 1'b0; done_r <= 1'b0; end
            else begin
                done_r <= 1'b0;
                if (start) begin i <= '0; running <= 1'b1; end
                else if (running) begin
                    for (c = 0; c < MULT; c++)
                        cdw_flat[i*N2 + c*128 +: 128] <= cw;
                    if (i == N1[$clog2(N1+1)-1:0] - 1) begin running <= 1'b0; done_r <= 1'b1; end
                    i <= i + 1'b1;
                end
            end
        end
    end
    endgenerate
endmodule
