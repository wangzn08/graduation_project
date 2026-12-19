// 第 34 轮。组合证明中的 LUT 按 INIT 索引，O5 使用低 32 项，O6 使用全部 64 项。
module LUT6_2 #(parameter [63:0] INIT=0)(
    input wire I0,I1,I2,I3,I4,I5, output wire O5,O6);
    assign O5=INIT[{1'b0,I4,I3,I2,I1,I0}];
    assign O6=INIT[{I5,I4,I3,I2,I1,I0}];
endmodule
module LUT6 #(parameter [63:0] INIT=0)(
    input wire I0,I1,I2,I3,I4,I5, output wire O);
    assign O=INIT[{I5,I4,I3,I2,I1,I0}];
endmodule
