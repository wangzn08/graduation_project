// hqc_retire_ram16.sv
// 作用：四路实验中同时读取累加槽和输出槽，使用单一核心时钟。
// 迭代：沿用当前八路乘法器的 RAM32M 存储布局，替换历史实验的二倍频读端口。
module hqc_retire_ram16 #(parameter int W=128)(
    input wire clk, clk_fast, rst_fast, we, base_valid, retire_valid,
    input wire [3:0] wa, ra,
    input wire [W-1:0] contribution,
    output wire [W-1:0] retired
);
    wire [W-1:0] old_word, retire_word;
    wire [W-1:0] next_word = contribution ^ (old_word & {W{base_valid}});
    assign retired = retire_word & {W{retire_valid}};
    for (genvar i=0; i<W; i+=4) begin : g_ram
        RAM32M ram(.WCLK(clk), .WE(we), .ADDRA({1'b0,ra}), .ADDRB({1'b0,ra}),
            .ADDRC({1'b0,wa}), .ADDRD({1'b0,wa}),
            .DIA(next_word[i+:2]), .DIB(next_word[i+2+:2]),
            .DIC(next_word[i+:2]), .DID(next_word[i+2+:2]),
            .DOA(retire_word[i+:2]), .DOB(retire_word[i+2+:2]),
            .DOC(old_word[i+:2]), .DOD(old_word[i+2+:2]));
    end
endmodule
