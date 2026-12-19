// 作用：开源仿真器用的组合真值表，验证选择与异或的逻辑功能。
// 第十轮：仅用于独立快速回归。对未知选择位合并两个分支，保留清零等无关输入的确定结果。
module LUT6 #(parameter [63:0] INIT=0)(
    input wire I0,I1,I2,I3,I4,I5,output wire O
);
    function automatic lookup(input [5:0] index);
        integer i;
        reg [63:0] table_bits;
        begin
            if(^index!==1'bx) lookup=INIT[index];
            else begin
                table_bits=INIT;
                for(i=5;i>=0;i=i-1)
                    table_bits=index[i] ? (table_bits>>(1<<i)) : table_bits;
                lookup=table_bits[0];
            end
        end
    endfunction
    assign O=lookup({I5,I4,I3,I2,I1,I0});
endmodule
module LUT6_2 #(parameter [63:0] INIT=0)(
    input wire I0,I1,I2,I3,I4,I5,output wire O5,O6
);
    LUT6 #(.INIT(INIT)) low(I0,I1,I2,I3,I4,1'b0,O5);
    LUT6 #(.INIT(INIT)) full(I0,I1,I2,I3,I4,I5,O6);
endmodule
