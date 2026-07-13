// -----------------------------------------------------------------------------
// hqc_pke_encrypt : HQC PKE encryption core (Stage 6b). Mirrors C hqc_pke_encrypt
//   u = r1 + r2*h                                  [mult + add]
//   v = code_encode(m) + truncate(r2*s + e)        [mult + add + truncate + add]
// r2 supplied as support indices (sparse, weight OMEGA_R); h,s,r1,e dense
// (NWORDS words); m = K bytes. Reuses ONE multiplier for r2*h then r2*s.
// Composes the multiplier (x2) + concatenated-code encode. Defaults hqc-1.
// -----------------------------------------------------------------------------
module hqc_pke_encrypt #(
    parameter int N=17669, parameter int NWORDS=277, parameter int MAX_W=75,
    parameter int LOGN=15, parameter int W=64,
    parameter int N1=46, parameter int K=16, parameter int N2=384, parameter int MULT=3,
    parameter int P=1                          // multiplier lanes: 1 = ref, >1 = P-lane
) (
    input  logic                       clk, rst_n, start,
    input  logic [MAX_W*LOGN-1:0]      r2_idx_flat,
    input  logic [$clog2(MAX_W+1)-1:0] r2_weight,
    input  logic [NWORDS*W-1:0]        h_flat, s_flat, r1_flat, e_flat,
    input  logic [K*8-1:0]             m_flat,
    output logic [NWORDS*W-1:0]        u_flat,
    output logic [N1*N2-1:0]           v_flat,
    output logic                       busy, done
);
    localparam int N1N2W = (N1*N2)/W;          // 276

    // multiplier + (register-array) SRAMs.  b_mem loaded by FSM; acc/o owned by mult.
    localparam int AW_B   = $clog2(NWORDS);
    localparam int AW_ACC = $clog2(2*NWORDS);
    logic [W-1:0] b_mem[0:NWORDS-1], acc_mem[0:2*NWORDS-1], o_mem[0:NWORDS-1];
    logic [W-1:0] u_reg[0:NWORDS-1];
    logic mul_start, mul_done;

    generate
    if (P == 1) begin : g_p1
        logic [AW_B-1:0]   b_addr;   logic [W-1:0] b_rdata;
        logic [AW_ACC-1:0] acc_addr; logic [W-1:0] acc_rdata, acc_wdata; logic acc_we;
        logic [AW_B-1:0]   o_addr;   logic [W-1:0] o_wdata; logic o_we;
        assign b_rdata = b_mem[b_addr];  assign acc_rdata = acc_mem[acc_addr];
        always_ff @(posedge clk) begin
            if (acc_we) acc_mem[acc_addr] <= acc_wdata;
            if (o_we)   o_mem[o_addr]     <= o_wdata;
        end
        hqc_sparse_mul #(.N(N), .NWORDS(NWORDS), .MAX_W(MAX_W), .LOGN(LOGN), .W(W)) u_mul (
            .clk, .rst_n, .start(mul_start), .weight(r2_weight), .idx_flat(r2_idx_flat),
            .b_addr, .b_rdata, .acc_addr, .acc_rdata, .acc_we, .acc_wdata,
            .o_addr, .o_we, .o_wdata, .busy(), .done(mul_done));
    end else begin : g_pn
        logic [P*AW_B-1:0]   b_addr_flat;   logic [P*W-1:0] b_rdata_flat;
        logic [P*AW_ACC-1:0] acc_addr_flat; logic [P*W-1:0] acc_rdata_flat, acc_wdata_flat; logic [P-1:0] acc_we;
        logic [P*AW_B-1:0]   o_addr_flat;   logic [P*W-1:0] o_wdata_flat;   logic [P-1:0] o_we;
        always_comb begin
            for (int p = 0; p < P; p++) begin
                b_rdata_flat[p*W +: W]   = b_mem[b_addr_flat[p*AW_B +: AW_B]];
                acc_rdata_flat[p*W +: W] = acc_mem[acc_addr_flat[p*AW_ACC +: AW_ACC]];
            end
        end
        always_ff @(posedge clk) begin
            for (int p = 0; p < P; p++) begin
                if (acc_we[p]) acc_mem[acc_addr_flat[p*AW_ACC +: AW_ACC]] <= acc_wdata_flat[p*W +: W];
                if (o_we[p])   o_mem[o_addr_flat[p*AW_B +: AW_B]]         <= o_wdata_flat[p*W +: W];
            end
        end
        hqc_sparse_mul_p #(.N(N), .NWORDS(NWORDS), .MAX_W(MAX_W), .LOGN(LOGN), .W(W), .P(P)) u_mul (
            .clk, .rst_n, .start(mul_start), .weight(r2_weight), .idx_flat(r2_idx_flat),
            .b_addr_flat, .b_rdata_flat, .acc_addr_flat, .acc_rdata_flat, .acc_we, .acc_wdata_flat,
            .o_addr_flat, .o_we, .o_wdata_flat, .busy(), .done(mul_done));
    end
    endgenerate

    // code_encode(m)
    logic ce_start, ce_done;
    logic [N1*N2-1:0] code_em;
    hqc_code_encode #(.N1(N1), .K(K), .N2(N2), .MULT(MULT)) u_ce (
        .clk, .rst_n, .start(ce_start), .msg_flat(m_flat), .em_flat(code_em), .busy(), .done(ce_done));

    genvar w;
    generate
        for (w = 0; w < NWORDS; w++) assign u_flat[64*w +: 64] = u_reg[w];
    endgenerate

    logic [N1*N2-1:0] v_reg;
    assign v_flat = v_reg;

    typedef enum logic [3:0] {E_IDLE,E_CE,E_LH,E_MH,E_LS,E_MS,E_V,E_DONE} st_t;
    st_t st;
    assign busy = (st != E_IDLE) && (st != E_DONE);
    assign done = (st == E_DONE);

    integer i;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st<=E_IDLE; mul_start<=0; ce_start<=0; end
        else begin
            mul_start<=0; ce_start<=0;
            unique case (st)
                E_IDLE: if (start) begin ce_start<=1; st<=E_CE; end
                E_CE:   if (ce_done) st<=E_LH;                       // code_em ready
                E_LH:   begin for(i=0;i<NWORDS;i++) b_mem[i]<=h_flat[64*i +: 64]; mul_start<=1; st<=E_MH; end
                E_MH:   if (mul_done) begin                          // o = r2*h ; u = r1 ^ o
                            for(i=0;i<NWORDS;i++) u_reg[i] <= r1_flat[64*i +: 64] ^ o_mem[i];
                            st<=E_LS;
                        end
                E_LS:   begin for(i=0;i<NWORDS;i++) b_mem[i]<=s_flat[64*i +: 64]; mul_start<=1; st<=E_MS; end
                E_MS:   if (mul_done) begin                          // o = r2*s ; v = code_em ^ truncate(e ^ o)
                            for(i=0;i<N1N2W;i++)
                                v_reg[64*i +: 64] <= code_em[64*i +: 64] ^ e_flat[64*i +: 64] ^ o_mem[i];
                            st<=E_DONE;
                        end
                E_DONE: st<=E_IDLE;
                default: st<=E_IDLE;
            endcase
        end
    end
endmodule
