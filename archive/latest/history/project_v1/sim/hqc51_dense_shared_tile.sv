// Shared GF(4) ternary tile: two leaf lanes, three public issue phases.
module hqc51_dense_shared_tile #(parameter int W=32, BASE=16) (
    input logic clk,rst_n,in_valid,
    input logic [3*W-1:0] a,b,
    output wire in_ready,
    output logic out_valid,
    output logic [6*W-2:0] product
);
    localparam int P=2*W-1, O=6*W-1, LEAF_STAGES=1+$clog2(W/BASE);
    logic [1:0] phase_q;
    logic [3*W-1:0] a_q,b_q;
    wire first=phase_q==0;
    wire issue=first ? in_valid : 1'b1;
    logic [1:0] tags[0:LEAF_STAGES-1];
    logic [W-1:0] aa[0:1],bb[0:1];
    wire [W-1:0] a0=a_q[0+:W],a1=a_q[W+:W],a2=a_q[2*W+:W];
    wire [W-1:0] b0=b_q[0+:W],b1=b_q[W+:W],b2=b_q[2*W+:W];
    wire [P-1:0] x[0:1];
    wire [1:0] got;
    logic [LEAF_STAGES-1:0] live_q;
    logic [P-1:0] x0_q,x1_q,x2_q,x3_q;
    assign in_ready=rst_n && first;

    always_comb begin
        case(phase_q)
            0: begin
                aa[0]=a[0+:W]; aa[1]=a[2*W+:W];
                bb[0]=b[0+:W]; bb[1]=b[2*W+:W];
            end
            1: begin
                aa[0]=a0^a1^a2; aa[1]=a0^a2;
                bb[0]=b0^b1^b2; bb[1]=b0^b2;
            end
            default: begin
                aa[0]=a1^a2; aa[1]=a0^a1;
                bb[0]=b1^b2; bb[1]=b0^b1;
            end
        endcase
    end
    for (genvar lane=0; lane<2; lane++) begin : g_leaf
        hqc51_dense_leaf_probe #(.W(W),.BASE(BASE)) u_leaf(
            .clk,.in_valid(issue),.a(aa[lane]),.b(bb[lane]),.out_valid(got[lane]),.product(x[lane]));
    end
    wire [P-1:0] c1=x3_q^x2_q^x[0]^x1_q;
    wire [P-1:0] c2=x2_q^x[0]^x[1];
    wire [P-1:0] c3=x3_q^x0_q^x2_q^x[1];
    wire [1:0] retire=tags[LEAF_STAGES-1];
    always_ff @(posedge clk) begin
        if (in_ready && in_valid) begin a_q<=a; b_q<=b; end
        tags[0]<=phase_q;
        for (int i=1; i<LEAF_STAGES; i++) tags[i]<=tags[i-1];
        if (live_q[LEAF_STAGES-1]) begin
            case(retire)
                0: begin x0_q<=x[0]; x1_q<=x[1]; end
                1: begin x2_q<=x[0]; x3_q<=x[1]; end
                2: product<=O'(x0_q)^(O'(c1)<<W)^(O'(c2)<<(2*W))^(O'(c3)<<(3*W))^(O'(x1_q)<<(4*W));
                default: ;
            endcase
        end
    end
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            phase_q<=0; live_q<=0; out_valid<=0;
        end else begin
            if (issue) phase_q<=phase_q==2 ? 2'd0 : phase_q+1'b1;
            live_q<=(live_q<<1)|LEAF_STAGES'(issue);
            out_valid<=live_q[LEAF_STAGES-1] && retire==2;
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n && live_q[LEAF_STAGES-1])
        assert (&got) else $fatal(1,"Shared tile lane phases lost alignment");
`endif
endmodule

module hqc51_dense_shared_tile_ooc #(parameter int W=32) (
    input logic clk,rst_n,in_valid,
    input logic [3*W-1:0] a,b,
    output wire in_ready,out_valid,
    output wire [6*W-2:0] product
);
    logic valid_q;
    logic [3*W-1:0] a_q,b_q;
    wire core_ready;
    assign in_ready=rst_n && (core_ready || !valid_q);
    always_ff @(posedge clk) begin
        if (!rst_n) valid_q<=0;
        else if (in_ready) valid_q<=in_valid;
        if (in_ready && in_valid) begin a_q<=a; b_q<=b; end
    end
    hqc51_dense_shared_tile #(.W(W)) u_core(
        .clk,.rst_n,.in_valid(valid_q),.a(a_q),.b(b_q),
        .in_ready(core_ready),.out_valid,.product);
endmodule
