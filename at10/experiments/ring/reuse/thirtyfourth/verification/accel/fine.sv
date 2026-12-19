// 第 34 轮。独立允许两个细移量、两个修正信号及 1536 位粗移输出任意变化。
module compare_fine(
    input wire clk,input wire [767:0] x,y,input wire [1:0] ctrl,
    input wire [3:0] first,last,output wire bad
);
    wire [741:0] a,b;
    original_fine original(clk,x,y,ctrl,first,last,a);
    vector_fine fast(clk,x,y,ctrl,first,last,b);
    assign bad=|(a^b);
endmodule
