// Dense carryless arithmetic probe only; no ring reduction or memory.
module hqc51_dense_leaf_probe #(parameter int W=128, BASE=16) (
    input logic clk, in_valid,
    input logic [W-1:0] a,b,
    output logic out_valid,
    output logic [2*W-2:0] product
);
    if (W==BASE) begin : g_base
        logic [2*W-2:0] comb_product;
        always_comb begin
            comb_product='0;
            for (int i=0; i<W; i++)
                comb_product ^= ({{(W-1){1'b0}},(a & {W{b[i]}})} << i);
        end
        always_ff @(posedge clk) begin
            out_valid<=in_valid;
            product<=comb_product;
        end
    end else begin : g_split
        localparam int H=W/2;
        wire [W-2:0] lo,hi,mid;
        wire valid;
        hqc51_dense_leaf_probe #(.W(H),.BASE(BASE)) u_lo(.clk,.in_valid,.a(a[H-1:0]),.b(b[H-1:0]),
                                            .out_valid(valid),.product(lo));
        hqc51_dense_leaf_probe #(.W(H),.BASE(BASE)) u_hi(.clk,.in_valid,.a(a[W-1:H]),.b(b[W-1:H]),
                                            .out_valid(),.product(hi));
        hqc51_dense_leaf_probe #(.W(H),.BASE(BASE)) u_mid(.clk,.in_valid,.a(a[H-1:0]^a[W-1:H]),
            .b(b[H-1:0]^b[W-1:H]),.out_valid(),.product(mid));
        always_ff @(posedge clk) begin
            out_valid<=valid;
            product<={{W{1'b0}},lo} ^ ({{W{1'b0}},(mid^lo^hi)} << H) ^ {hi,{W{1'b0}}};
        end
    end
endmodule

module hqc51_dense_leaf_ooc #(parameter int W=128, BASE=16) (
    input logic clk, in_valid,
    input logic [W-1:0] a,b,
    output wire out_valid,
    output wire [2*W-2:0] product
);
    logic [W-1:0] a_q,b_q;
    logic valid_q;
    always_ff @(posedge clk) begin
        a_q<=a;
        b_q<=b;
        valid_q<=in_valid;
    end
    hqc51_dense_leaf_probe #(.W(W),.BASE(BASE)) u_leaf(.clk,.in_valid(valid_q),.a(a_q),.b(b_q),.out_valid,.product);
endmodule
