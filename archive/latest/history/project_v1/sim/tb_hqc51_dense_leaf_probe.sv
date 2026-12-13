`timescale 1ns/1ps
module tb_hqc51_dense_leaf_probe #(parameter int W=128, BASE=16, MODE=0);
    localparam int CORE_WIDTH=MODE==1 ? W/3 : (MODE==2 ? 128 : W);
    localparam int LATENCY=1+$clog2(CORE_WIDTH/BASE)+(MODE==1 ? 1:0), CASES=W*W+1024;
    logic clk=0, in_valid=0;
    logic [W-1:0] a,b;
    wire out_valid;
    wire [2*W-2:0] product;
    if (MODE==1) begin : g_toom
        hqc51_dense_toom3_probe #(.W(W/3),.BASE(BASE)) dut(.*);
    end else if (MODE==2) begin : g_padded
        wire [254:0] padded_product;
        hqc51_dense_leaf_probe #(.W(128),.BASE(BASE)) dut(
            .clk,.in_valid,.a({32'd0,a}),.b({32'd0,b}),.out_valid,.product(padded_product));
        assign product=padded_product[2*W-2:0];
    end else begin : g_binary
        hqc51_dense_leaf_probe #(.W(W),.BASE(BASE)) dut(.*);
    end
    always #4 clk=~clk;
    logic [2*W-2:0] expected[0:CASES-1];
    int edges=0, checked=0;
    always @(posedge clk) begin
        logic expected_valid;
        edges++;
        expected_valid=edges>=LATENCY && edges<CASES+LATENCY;
        #1;
        if (edges>=LATENCY && out_valid!==expected_valid)
            $fatal(1,"Leaf valid mismatch at edge %0d",edges);
        if (expected_valid) begin
            if (product!==expected[checked]) $fatal(1,"Leaf product mismatch case %0d",checked);
            checked++;
        end
    end
    initial begin
        for (int k=0;k<CASES;k++) begin
            in_valid=1;
            if (k<W*W) begin
                a=W'(1)<<(k/W);
                b=W'(1)<<(k%W);
            end else begin
                for (int i=0;i<W;i+=32) a[i+:32]=$random;
                for (int i=0;i<W;i+=32) b[i+:32]=$random;
            end
            expected[k]='0;
            for (int i=0;i<W;i++) if (b[i]) expected[k]^=(2*W-1)'(a)<<i;
            @(negedge clk);
        end
        in_valid=0;
        repeat (LATENCY+1) @(negedge clk);
        if (checked!=CASES) $fatal(1,"Leaf did not return every product");
        $display("DENSE LEAF PASS: %0d cases, width=%0d base=%0d stages=%0d II=1",checked,W,BASE,LATENCY);
        $finish;
    end
endmodule
