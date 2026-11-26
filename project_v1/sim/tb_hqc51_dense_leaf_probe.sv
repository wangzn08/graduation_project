`timescale 1ns/1ps
module tb_hqc51_dense_leaf_probe;
    localparam int W=128, LATENCY=4, CASES=W*W+1024;
    logic clk=0, in_valid=0;
    logic [W-1:0] a,b;
    wire out_valid;
    wire [2*W-2:0] product;
    hqc51_dense_leaf_probe #(.W(W)) dut(.*);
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
                a=128'b1<<(k/W);
                b=128'b1<<(k%W);
            end else begin
                a={$random,$random,$random,$random};
                b={$random,$random,$random,$random};
            end
            expected[k]='0;
            for (int i=0;i<W;i++) if (b[i]) expected[k]^=255'(a)<<i;
            @(negedge clk);
        end
        in_valid=0;
        repeat (LATENCY+1) @(negedge clk);
        if (checked!=CASES) $fatal(1,"Leaf did not return every product");
        $display("DENSE LEAF PASS: %0d cases, width=%0d stages=%0d II=1",checked,W,LATENCY);
        $finish;
    end
endmodule
