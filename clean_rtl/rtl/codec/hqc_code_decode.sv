// -----------------------------------------------------------------------------
// hqc_code_decode : HQC concatenated-code decoder = RM decode then RS decode
// (C code_decode). em(N1*N2 bits) -> RM -> N1 bytes -> RS -> m(K bytes).
// Composes the verified reed_muller_decode + reed_solomon_decode. (Stage 6)
// -----------------------------------------------------------------------------
module hqc_code_decode #(
    parameter int N1=46, parameter int K=16, parameter int N2=384,
    parameter int MULT=3, parameter int DELTA=15,
    parameter int STREAM=0            // 0: flat em_flat ; 1: block-serial em read
) (
    input  logic              clk, rst_n, start,
    input  logic [N1*N2-1:0]  em_flat,       // used when STREAM==0
    output logic [9:0]        em_addr,        // STREAM==1: block-serial read address
    input  logic [63:0]       em_word,        // STREAM==1: read data (1-cycle latency)
    output logic [K*8-1:0]    msg_flat,
    output logic              busy, done
);
    logic rm_start, rm_done, rs_start, rs_done;
    logic [N1*8-1:0] rm_tmp;

    reed_muller_decode #(.N1(N1), .N2(N2), .MULT(MULT), .STREAM(STREAM)) u_rm (
        .clk, .rst_n, .start(rm_start), .cdw_flat(em_flat),
        .cdw_addr(em_addr), .cdw_word(em_word), .msg_flat(rm_tmp), .busy(), .done(rm_done));
    reed_solomon_decode #(.N1(N1), .K(K), .DELTA(DELTA)) u_rs (
        .clk, .rst_n, .start(rs_start), .cdw_flat(rm_tmp), .msg_flat(msg_flat), .busy(), .done(rs_done));

    typedef enum logic [1:0] {D_IDLE, D_RM, D_RS, D_DONE} st_t;
    st_t st;
    assign busy = (st != D_IDLE) && (st != D_DONE);
    assign done = (st == D_DONE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st <= D_IDLE; rm_start <= 0; rs_start <= 0; end
        else begin
            rm_start <= 0; rs_start <= 0;
            unique case (st)
                D_IDLE: if (start) begin rm_start <= 1; st <= D_RM; end
                D_RM  : if (rm_done) begin rs_start <= 1; st <= D_RS; end
                D_RS  : if (rs_done) st <= D_DONE;
                D_DONE: st <= D_IDLE;
                default: st <= D_IDLE;
            endcase
        end
    end
endmodule
