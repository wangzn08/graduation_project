// -----------------------------------------------------------------------------
// hqc_pke_keygen : HQC PKE key generation core (Stage 6b). Mirrors C:
//   s = x + y*h        (y sparse weight OMEGA; x,h dense; GF(2) add)
// y supplied as support indices; x,h dense (NWORDS words); output s dense.
// Defaults hqc-1.
// -----------------------------------------------------------------------------
module hqc_pke_keygen #(
    parameter int N=17669, parameter int NWORDS=277, parameter int MAX_W=75,
    parameter int LOGN=15, parameter int W=64,
    parameter int P=1                          // multiplier lanes: 1 = ref, >1 = P-lane
) (
    input  logic                       clk, rst_n, start,
    input  logic [MAX_W*LOGN-1:0]      y_idx_flat,
    input  logic [$clog2(MAX_W+1)-1:0] y_weight,
    input  logic [NWORDS*W-1:0]        x_flat, h_flat,
    output logic [NWORDS*W-1:0]        s_flat,
    output logic                       busy, done
);
    localparam int AW_B   = $clog2(NWORDS);
    localparam int AW_ACC = $clog2(2*NWORDS);
    logic [W-1:0] b_mem[0:NWORDS-1], acc_mem[0:2*NWORDS-1], o_mem[0:NWORDS-1], s_reg[0:NWORDS-1];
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

    genvar w;
    generate for (w=0;w<NWORDS;w++) assign s_flat[64*w +: 64] = s_reg[w]; endgenerate

    typedef enum logic [1:0] {G_IDLE,G_LH,G_MUL,G_DONE} st_t;
    st_t st;
    assign busy = (st!=G_IDLE) && (st!=G_DONE);
    assign done = (st==G_DONE);
    integer i;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st<=G_IDLE; mul_start<=0; end
        else begin
            mul_start<=0;
            unique case (st)
                G_IDLE: if (start) st<=G_LH;
                G_LH:   begin for(i=0;i<NWORDS;i++) b_mem[i]<=h_flat[64*i +: 64]; mul_start<=1; st<=G_MUL; end
                G_MUL:  if (mul_done) begin for(i=0;i<NWORDS;i++) s_reg[i]<=x_flat[64*i +: 64]^o_mem[i]; st<=G_DONE; end
                G_DONE: st<=G_IDLE;
                default: st<=G_IDLE;
            endcase
        end
    end
endmodule
