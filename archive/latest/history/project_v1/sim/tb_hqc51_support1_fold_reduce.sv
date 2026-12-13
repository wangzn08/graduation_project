`timescale 1ns/1ps
module tb_hqc51_support1_fold_reduce;
    logic clk=0, load=1;
    logic [23:0] candidate=0;
    wire [14:0] residue;
    hqc51_support1_fold_reduce dut(.clk,.load,.candidate,.residue);
    always #1 clk=~clk;

    initial begin
        for (int x=0;x<(1<<24);x++) begin
            candidate=24'(x);
            @(negedge clk);
            if (residue !== 15'(x%17669))
                $fatal(1,"Folded remainder mismatch at candidate %0d",x);
        end
        load=0;
        candidate=0;
        @(negedge clk);
        if (residue !== 15'(((1<<24)-1)%17669))
            $fatal(1,"Folded remainder changed with load deasserted");
        $display("HQC51 SUPPORT1 FOLD PASS: 16777216 candidates");
        $finish;
    end
endmodule
