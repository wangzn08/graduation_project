// Both carry chains share one XOR/XNOR LUT per operand bit.
module hqc_addsub9(input wire [8:0] a,b,output wire [8:0] sum,difference);
`ifdef SYNTHESIS
    wire [11:0] p,np;
    wire [11:0] co_sum,co_diff,out_sum,out_diff;
    for(genvar bitpos=0;bitpos<9;bitpos++) begin : g_prop
        LUT6_2 #(.INIT(64'h6666666699999999)) u_lut(
            .I0(a[bitpos]),.I1(b[bitpos]),.I2(1'b0),.I3(1'b0),.I4(1'b0),.I5(1'b1),
            .O6(p[bitpos]),.O5(np[bitpos]));
    end
    assign p[11:9]=0;
    assign np[11:9]=0;
    for(genvar blockpos=0;blockpos<3;blockpos++) begin : g_carry
        CARRY4 u_sum(.CI(blockpos==0 ? 1'b0:co_sum[blockpos*4-1]),
            .CYINIT(1'b0),.DI(12'(a) >> (blockpos*4)),.S(p[blockpos*4 +:4]),
            .CO(co_sum[blockpos*4 +:4]),.O(out_sum[blockpos*4 +:4]));
        CARRY4 u_diff(.CI(blockpos==0 ? 1'b0:co_diff[blockpos*4-1]),
            .CYINIT(blockpos==0),.DI(12'(a) >> (blockpos*4)),.S(np[blockpos*4 +:4]),
            .CO(co_diff[blockpos*4 +:4]),.O(out_diff[blockpos*4 +:4]));
    end
    assign sum=out_sum[8:0];
    assign difference=out_diff[8:0];
`else
    assign sum=a+b;
    assign difference=a-b;
`endif
endmodule
