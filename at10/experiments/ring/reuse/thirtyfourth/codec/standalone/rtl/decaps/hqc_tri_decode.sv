// 作用：串联三档 RM 与 RS 译码器，接收 128 位残差流并倒序交付消息字节。
// 第三十四轮：独立测量与 gamma 相同的八路 RM 和 compact RS，不增加缓冲或握手延迟。
module hqc_tri_decode(
    input wire clk, rst_n, start,
    input wire [1:0] mode,
    input wire take, input wire [127:0] data,
    output wire valid, output wire [4:0] address,
    output wire [7:0] octet, output wire last
);
    wire give, rm_last;
    wire [7:0] symbol;
    hqc_tri_rm rm(.clk(clk), .rst_n(rst_n), .start(start), .mode(mode),
        .take(take), .data(data), .valid(give), .symbol(symbol), .last(rm_last));
    hqc_rs_forward rs(.clk(clk), .rst_n(rst_n), .start(start), .mode(mode),
        .give(give), .symbol(symbol), .valid(valid), .address(address),
        .octet(octet), .last(last));
endmodule
