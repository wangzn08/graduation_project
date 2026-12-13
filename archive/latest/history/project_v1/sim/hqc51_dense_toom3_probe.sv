// GF(4) interpolation screen. z denotes X**W, not the GF(4) element omega.
module hqc51_dense_toom3_probe #(parameter int W=32, BASE=16) (
    input logic clk, in_valid,
    input logic [3*W-1:0] a,b,
    output logic out_valid,
    output logic [6*W-2:0] product
);
    localparam int P=2*W-1, O=6*W-1;
    wire [W-1:0] a0=a[0+:W],a1=a[W+:W],a2=a[2*W+:W];
    wire [W-1:0] b0=b[0+:W],b1=b[W+:W],b2=b[2*W+:W];
    wire [W-1:0] u[0:5],v[0:5];
    assign u[0]=a0; assign v[0]=b0;
    assign u[1]=a2; assign v[1]=b2;
    assign u[2]=a0^a1^a2; assign v[2]=b0^b1^b2;
    assign u[3]=a0^a2; assign v[3]=b0^b2;
    assign u[4]=a1^a2; assign v[4]=b1^b2;
    assign u[5]=a0^a1; assign v[5]=b0^b1;
    wire [P-1:0] x[0:5];
    wire [5:0] valid;
    for(genvar i=0;i<6;i++) begin : g_eval
        hqc51_dense_leaf_probe #(.W(W),.BASE(BASE)) u_leaf(
            .clk,.in_valid,.a(u[i]),.b(v[i]),.out_valid(valid[i]),.product(x[i]));
    end
    // With omega**2=omega+1, the real and omega components
    // of the conjugate evaluation are t0^t1 and t2^t0.
    wire [P-1:0] ext_real=x[3]^x[4],ext_imag=x[5]^x[3];
    wire [P-1:0] c2=x[2]^ext_real^ext_imag;
    wire [P-1:0] c1=ext_imag^c2^x[1],c3=ext_real^x[0]^c2;
    always_ff @(posedge clk) begin
        out_valid<=valid[0];
        product<=O'(x[0])^(O'(c1)<<W)^(O'(c2)<<(2*W))^(O'(c3)<<(3*W))^(O'(x[1])<<(4*W));
    end
endmodule

module hqc51_dense96_ooc #(parameter bit TOOM3=1, parameter int BASE=16) (
    input logic clk,in_valid,
    input logic [95:0] a,b,
    output wire out_valid,
    output wire [190:0] product
);
    logic [95:0] a_q,b_q;
    logic valid_q;
    always_ff @(posedge clk) begin
        valid_q<=in_valid;
        a_q<=a;
        b_q<=b;
    end
    if (TOOM3) begin : g_ternary
        hqc51_dense_toom3_probe #(.BASE(BASE)) u_core(
            .clk,.in_valid(valid_q),.a(a_q),.b(b_q),.out_valid,.product);
    end else begin : g_binary
        wire [254:0] padded_product;
        hqc51_dense_leaf_probe #(.W(128),.BASE(BASE)) u_core(
            .clk,.in_valid(valid_q),.a({32'd0,a_q}),.b({32'd0,b_q}),
            .out_valid,.product(padded_product));
        assign product=padded_product[190:0];
    end
endmodule
