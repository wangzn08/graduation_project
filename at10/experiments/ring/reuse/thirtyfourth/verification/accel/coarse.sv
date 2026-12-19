// 第 34 轮。任意初值、连续三个时钟沿后，比较全部 768 位粗移结果。
module compare_coarse(
    input wire clk,enable,input wire [5:0] turn,input wire [767:0] banks,
    output wire bad
);
    wire [767:0] a,b;
    hqc_six_coarse original(clk,enable,turn,banks,a);
    vector_coarse fast(clk,enable,turn,banks,b);
    assign bad=|(a^b);
endmodule
