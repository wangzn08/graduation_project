`timescale 1ns/1ps
module tb_wb_basis_retire #(parameter bit EXTERNAL_ARITH=0);
    logic clk=0,rst_n=0,init=0,step_valid=0,peek_valid=0;
    logic [7:0] symbol_in,anchor_value,inverse_weight,inverse_anchor,point,next_point;
    wire step_ready,busy,step_done,peek_done;
    wire [5:0] step_index;
    wire winner_row;
    logic [4:0] peek_addr;
    wire [31:0] peek_data;
    logic [7:0] reference_coeff [0:3][0:31];
    int rank_ref [0:1];
    longint cycles=0;
    always #5 clk=~clk;
    always @(posedge clk) cycles<=cycles+1;
    wire [31:0] shared_mul_a,shared_mul_b,shared_mul_product;
    wire [7:0] shared_inverse_a,shared_inverse_value;
    if(EXTERNAL_ARITH) begin : g_shared_arithmetic
        for(genvar lane=0;lane<4;lane++) begin : g_lane
            gf256_mul u_mul(.a(shared_mul_a[8*lane +:8]),.b(shared_mul_b[8*lane +:8]),
                           .p(shared_mul_product[8*lane +:8]));
        end
        gf256_inv u_inv(.a(shared_inverse_a),.inv(shared_inverse_value));
    end else begin : g_unused_arithmetic
        assign shared_mul_product=0;
        assign shared_inverse_value=0;
    end
`ifdef HQC_RANK_BUDGET
    hqc_wb_basis_ranked #(.EXTERNAL_ARITH(EXTERNAL_ARITH)) dut(.*);
`else
    hqc_wb_basis_retire #(.EXTERNAL_ARITH(EXTERNAL_ARITH)) dut(.*);
`endif
    function automatic logic [7:0] product(input logic [7:0] x,y);
        logic [7:0] a,b,p;
        begin
            a=x; b=y; p=0;
            for(int i=0;i<8;i++) begin
                if(b[0]) p^=a;
                a={a[6:0],1'b0}^(8'h1d & {8{a[7]}}); b>>=1;
            end
            return p;
        end
    endfunction
    function automatic logic [7:0] inverse(input logic [7:0] x);
        logic [7:0] result,power;
        begin
            result=1; power=x;
            for(int i=0;i<8;i++) begin
                if((254>>i)&1) result=product(result,power);
                power=product(power,power);
            end
            return result;
        end
    endfunction
    function automatic logic [7:0] evaluate(input int bank,input logic [7:0] a);
        logic [7:0] v;
        begin
            v=0;
            for(int k=31;k>=0;k--) v=product(v,a)^reference_coeff[bank][k];
            return v;
        end
    endfunction
    task automatic reference_update;
        logic [7:0] delta[0:1],ratio,y,old_coeff[0:3][0:31];
        int pivot;
        begin
            y=product(product(symbol_in,inverse_weight)^anchor_value,inverse_anchor);
            for(int r=0;r<2;r++) delta[r]=evaluate(2*r,point)^product(y,evaluate(2*r+1,point));
            if(delta[0]==0 && delta[1]==0) $fatal(1,"reference zero discrepancy");
            pivot=delta[0]!=0 && (delta[1]==0 || rank_ref[0]<rank_ref[1]) ? 0 : 1;
            ratio=product(delta[1-pivot],inverse(delta[pivot]));
            for(int b=0;b<4;b++) for(int k=0;k<32;k++) old_coeff[b][k]=reference_coeff[b][k];
            for(int component=0;component<2;component++) for(int k=0;k<32;k++) begin
                reference_coeff[2*(1-pivot)+component][k]=old_coeff[2*(1-pivot)+component][k]^
                    product(ratio,old_coeff[2*pivot+component][k]);
                reference_coeff[2*pivot+component][k]=product(point,old_coeff[2*pivot+component][k])^
                    (k!=0 ? old_coeff[2*pivot+component][k-1] : 8'd0);
            end
            rank_ref[pivot]+=2;
        end
    endtask
    task automatic initialize_frame;
        begin
            @(negedge clk); init=1;
            @(negedge clk); init=0;
            for(int b=0;b<4;b++) for(int k=0;k<32;k++) reference_coeff[b][k]=0;
            reference_coeff[0][0]=1; reference_coeff[3][0]=1;
            rank_ref[0]=2; rank_ref[1]=1;
        end
    endtask
    task automatic check_coefficients(input int t);
        begin
            for(int k=0;k<=t+1;k++) begin
                @(negedge clk); peek_valid=1; peek_addr=k;
                @(negedge clk);
                if(!peek_done) $fatal(1,"missing coefficient response");
                for(int b=0;b<4;b++) if(peek_data[8*b +:8]!==reference_coeff[b][k])
                    $fatal(1,"WB coefficient mismatch step=%0d bank=%0d k=%0d got=%02h exp=%02h",
                           t,b,k,peek_data[8*b +:8],reference_coeff[b][k]);
                peek_valid=0;
            end
            if(dut.rank_q[0]!==rank_ref[0] || dut.rank_q[1]!==rank_ref[1])
                $fatal(1,"WB rank mismatch");
        end
    endtask
    task automatic abort_test(input int wait_cycles,input int prepare_points=0);
        logic [7:0] a;
        begin
            initialize_frame();
            a=76;
            for(int t=0;t<prepare_points;t++) begin
                @(negedge clk);
                symbol_in=$urandom; anchor_value=0; inverse_weight=1; inverse_anchor=1;
                point=a; next_point=product(a,2); step_valid=1;
                @(negedge clk); step_valid=0;
                while(!step_done) @(negedge clk);
                a=product(a,2);
            end
            @(negedge clk);
            symbol_in=17; anchor_value=3; inverse_weight=1; inverse_anchor=1;
            point=a; next_point=product(a,2); step_valid=1;
            @(negedge clk); step_valid=0;
            repeat(wait_cycles) @(negedge clk);
            rst_n=0;
            repeat(3) @(negedge clk);
            rst_n=1;
            repeat(2) @(negedge clk);
            if(busy || step_ready || step_done) $fatal(1,"WB reset recovery failed");
        end
    endtask
    initial begin
        repeat(4) @(negedge clk); rst_n=1;
        abort_test(1); abort_test(4);
        abort_test(8,20); abort_test(23,20);
        for(int frame=0;frame<128;frame++) begin
            logic [7:0] a;
            initialize_frame(); a=1;
            repeat(16) a=product(a,2);
            for(int t=0;t<30;t++) begin
                longint accepted;
                int expected;
                @(negedge clk);
                symbol_in=frame<8 ? frame : $urandom;
                anchor_value=frame<8 ? 0 : $urandom;
                inverse_weight=frame<8 ? 1 : $urandom_range(1,255);
                inverse_anchor=frame<8 ? 1 : $urandom_range(1,255);
                point=a; next_point=product(a,2);
                if(!step_ready) $fatal(1,"WB unexpected backpressure");
                reference_update();
                step_valid=1;
                @(posedge clk); accepted=cycles;
                @(negedge clk); step_valid=0;
                while(!step_done && cycles-accepted<150) @(negedge clk);
                expected=t==29 ? t+7 : 2*t+7;
`ifdef HQC_RANK_BUDGET
                expected=t+10;
`endif
                if(!step_done || cycles-accepted!=expected)
                    $fatal(1,"WB schedule mismatch step=%0d cycles=%0d expected=%0d",t,cycles-accepted,expected);
                if(step_index!=t+1) $fatal(1,"WB point count mismatch");
                check_coefficients(t); a=product(a,2);
            end
            if(step_ready) $fatal(1,"WB accepted a 31st point");
        end
        $display("WB BASIS RETIRE: 128 frames / 3840 point updates PASSED");
`ifdef HQC_RANK_BUDGET
        $display("WB BASIS RETIRE: rank-budget public service t+10 PASSED");
`else
        $display("WB BASIS RETIRE: public service 2*t+7; last t+7 PASSED");
`endif
        $finish;
    end
    initial begin #20000000; $fatal(1,"WB global timeout"); end
endmodule
