// -----------------------------------------------------------------------------
// hqc_pke_decrypt : HQC PKE decryption core (capstone composition, Stage 6b).
// Mirrors C hqc_pke_decrypt:
//   tmp1 = y * u  (sparse y, dense u)         [hqc_sparse_mul]
//   tmp1 = truncate(tmp1) to N1N2 bits        [N1N2 = 276*64 exactly -> drop word 276]
//   tmp2 = v XOR tmp1                          [GF(2) add]
//   m    = code_decode(tmp2)                   [hqc_code_decode = RM->RS]
// Composes the two largest verified blocks (multiplier + concatenated code).
// y is supplied as its support indices (weight OMEGA); u dense (NWORDS words);
// v dense (N1N2 bits). Defaults = hqc-1.
// -----------------------------------------------------------------------------
module hqc_pke_decrypt #(
    parameter int N=17669, parameter int NWORDS=277, parameter int MAX_W=75,
    parameter int LOGN=15, parameter int W=64,
    parameter int N1=46, parameter int K=16, parameter int N2=384,
    parameter int MULT=3, parameter int DELTA=15,
    parameter int P=1                          // multiplier lanes: 1 = ref, >1 = P-lane
) (
    input  logic                       clk, rst_n, start,
    input  logic [MAX_W*LOGN-1:0]      y_idx_flat,
    input  logic [$clog2(MAX_W+1)-1:0] y_weight,
    input  logic [NWORDS*W-1:0]        u_flat,
    input  logic [N1*N2-1:0]           v_flat,
    output logic [K*8-1:0]             m_flat,
    output logic                       busy, done
);
    localparam int N1N2W = (N1*N2)/W;          // 276 (exact)
    localparam int AW_B   = $clog2(NWORDS);
    localparam int AW_ACC = $clog2(2*NWORDS);

    // multiplier (register-array) SRAMs
    logic [W-1:0] b_mem[0:NWORDS-1], acc_mem[0:2*NWORDS-1], o_mem[0:NWORDS-1];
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
            .clk, .rst_n, .start(mul_start), .weight(y_weight), .idx_flat(y_idx_flat),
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
            .clk, .rst_n, .start(mul_start), .weight(y_weight), .idx_flat(y_idx_flat),
            .b_addr_flat, .b_rdata_flat, .acc_addr_flat, .acc_rdata_flat, .acc_we, .acc_wdata_flat,
            .o_addr_flat, .o_we, .o_wdata_flat, .busy(), .done(mul_done));
    end
    endgenerate

    // em = v XOR truncate(y*u)   (words 0..N1N2W-1; word NWORDS-1 dropped = truncate)
    logic [N1*N2-1:0] em_flat;
    genvar w;
    generate for (w = 0; w < N1N2W; w++)
        assign em_flat[64*w +: 64] = v_flat[64*w +: 64] ^ o_mem[w];
    endgenerate

    logic cd_start, cd_done;
    hqc_code_decode #(.N1(N1), .K(K), .N2(N2), .MULT(MULT), .DELTA(DELTA)) u_cd (
        .clk, .rst_n, .start(cd_start), .em_flat(em_flat), .msg_flat(m_flat),
        .busy(), .done(cd_done));

    typedef enum logic [2:0] {P_IDLE, P_LOAD, P_MUL, P_DEC, P_DONE} st_t;
    st_t st;
    assign busy = (st != P_IDLE) && (st != P_DONE);
    assign done = (st == P_DONE);

    integer i;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st <= P_IDLE; mul_start <= 0; cd_start <= 0; end
        else begin
            mul_start <= 0; cd_start <= 0;
            unique case (st)
                P_IDLE: if (start) st <= P_LOAD;
                P_LOAD: begin
                    for (i = 0; i < NWORDS; i++) b_mem[i] <= u_flat[64*i +: 64];
                    mul_start <= 1; st <= P_MUL;
                end
                P_MUL:  if (mul_done) begin cd_start <= 1; st <= P_DEC; end
                P_DEC:  if (cd_done) st <= P_DONE;
                P_DONE: st <= P_IDLE;
                default: st <= P_IDLE;
            endcase
        end
    end
endmodule
