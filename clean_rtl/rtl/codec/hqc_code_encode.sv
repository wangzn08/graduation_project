// -----------------------------------------------------------------------------
// hqc_code_encode : HQC concatenated-code encoder = RS encode then RM encode
// (C code_encode). msg(K bytes) -> RS -> N1 bytes -> RM -> em(N1*N2 bits).
// Composes the verified reed_solomon_encode + reed_muller_encode. (Stage 6)
// -----------------------------------------------------------------------------
module hqc_code_encode #(
    parameter int N1=46, parameter int K=16, parameter int N2=384, parameter int MULT=3,
    parameter int COMB=0              // 1: combinational RM codeword (no em register)
) (
    input  logic              clk, rst_n, start,
    input  logic [K*8-1:0]    msg_flat,
    output logic [N1*N2-1:0]  em_flat,        // used when COMB==0
    input  logic [9:0]        em_rd_addr,      // COMB==1 word-read address
    output logic [63:0]       em_rd_word,      // COMB==1 codeword word (combinational)
    output logic              busy, done
);
    logic rs_start, rs_done, rm_start, rm_done;
    logic [N1*8-1:0] rs_cdw;

    reed_solomon_encode #(.N1(N1), .K(K)) u_rs (
        .clk, .rst_n, .start(rs_start), .msg_flat, .cdw_flat(rs_cdw), .busy(), .done(rs_done));
    reed_muller_encode #(.N1(N1), .N2(N2), .MULT(MULT), .COMB(COMB)) u_rm (
        .clk, .rst_n, .start(rm_start), .msg_flat(rs_cdw), .cdw_flat(em_flat),
        .rd_addr(em_rd_addr), .rd_word(em_rd_word), .busy(), .done(rm_done));

    typedef enum logic [1:0] {C_IDLE, C_RS, C_RM, C_DONE} st_t;
    st_t st;
    assign busy = (st != C_IDLE) && (st != C_DONE);
    assign done = (st == C_DONE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st <= C_IDLE; rs_start <= 0; rm_start <= 0; end
        else begin
            rs_start <= 0; rm_start <= 0;
            unique case (st)
                C_IDLE: if (start) begin rs_start <= 1; st <= C_RS; end
                C_RS  : if (rs_done) begin rm_start <= 1; st <= C_RM; end
                C_RM  : if (rm_done) st <= C_DONE;
                C_DONE: st <= C_IDLE;
                default: st <= C_IDLE;
            endcase
        end
    end
endmodule
