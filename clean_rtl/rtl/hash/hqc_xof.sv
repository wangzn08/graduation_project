// -----------------------------------------------------------------------------
// hqc_xof : persistent SHAKE256 XOF over the verified Keccak (Stage 6b).
// Mirrors C xof_init(seed,32)+xof_get_bytes: absorb seed(32)‖domain 0x01, pad
// 0x1F+0x80 (one-block absorb), then squeeze. Streams 64-bit words (lane order
// 0..16 per block = the SHAKE byte stream), permuting between blocks. Persistent:
// a consumer can keep pulling words across multiple logical reads (h-gen, the
// chained fixed-weight sampler).
//   init pulse latches seed & starts; word_valid/word_ack handshake yields words.
// -----------------------------------------------------------------------------
module hqc_xof (
    input  logic         clk, rst_n,
    input  logic         init,
    input  logic [255:0] seed,
    output logic [63:0]  word_out,
    output logic         word_valid,
    input  logic         word_ack,
    output logic         busy
);
    logic [1599:0] s, kout;
    logic          kstart, kdone;
    keccak_f1600 u_kec (.clk, .rst_n, .start(kstart), .state_in(s), .state_out(kout), .done(kdone));

    function automatic logic [1599:0] init_state(input logic [255:0] sd);
        logic [1599:0] v; v = '0;
        v[64*0 +:64]=sd[63:0]; v[64*1 +:64]=sd[127:64]; v[64*2 +:64]=sd[191:128]; v[64*3 +:64]=sd[255:192];
        v[64*4 +:64]=64'h0000_0000_0000_1f01;   // byte32=0x01 domain, byte33=0x1F pad
        v[64*16 +:64]=64'h8000_0000_0000_0000;   // byte135=0x80
        return v;
    endfunction

    logic [4:0] widx;                            // 0..16 (17 rate lanes)
    typedef enum logic [1:0] {X_IDLE, X_PERM, X_RUN} st_t;
    st_t st;

    assign word_out   = s[64*widx +: 64];
    assign word_valid = (st == X_RUN);
    assign busy       = (st != X_IDLE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st <= X_IDLE; kstart <= 1'b0; end
        else begin
            kstart <= 1'b0;
            unique case (st)
                X_IDLE: if (init) begin s <= init_state(seed); kstart <= 1'b1; st <= X_PERM; end
                X_PERM: if (kdone) begin s <= kout; widx <= '0; st <= X_RUN; end
                X_RUN:  if (word_ack) begin
                            if (widx == 5'd16) begin kstart <= 1'b1; st <= X_PERM; end
                            else widx <= widx + 1'b1;
                        end
                default: st <= X_IDLE;
            endcase
        end
    end
endmodule
