// 作用：用四个独立的 128 位字库保存一个环乘输出块，按原字序读回。
// 迭代：AT10 降 LUT 对照，直接按块写入，省去 512 位暂存和串行字选择。
module hqc_fir_result_store (
    input wire clk, rst_n, block_valid,
    input wire [7:0] block_num,
    input wire [511:0] block_data,
    input wire external_write, zero_write,
    input wire [7:0] external_addr, stream_addr, read_addr,
    input wire [127:0] external_data,
    output wire [127:0] read_data
);
    wire single_write = external_write || zero_write;
    wire [7:0] single_addr = external_write ? external_addr : stream_addr;
    wire [127:0] single_data = external_write ? external_data : 128'd0;
    wire [5:0] write_row = single_write ? single_addr[7:2] : block_num[5:0];
    wire [127:0] words [0:3];
    genvar bank;
    generate for (bank=0; bank<4; bank=bank+1) begin : g_result_bank
        localparam ROWS = bank == 3 ? 34 : 35;
        (* ram_style="distributed" *) reg [127:0] memory [0:ROWS-1];
        wire [127:0] block_word = block_data[128*bank+:128];
        wire [127:0] valid_word = bank == 2 && block_num == 34
            ? {123'd0, block_word[4:0]} : block_word;
        wire write_bank = single_write ? single_addr[1:0] == bank
                                       : block_valid && (bank != 3 || block_num != 34);
        always @(posedge clk)
            if (rst_n && write_bank)
                memory[write_row] <= single_write ? single_data : valid_word;
        assign words[bank] = memory[read_addr[7:2]];
    end endgenerate
    assign read_data = words[read_addr[1:0]];
endmodule
