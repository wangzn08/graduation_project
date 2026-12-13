// 作用：把 Support2 扫描器每拍给出的一个最终位置写成可按 128 位读取的向量。
// 迭代：AT10 复用三个支撑集的反向扫描，每次采样开始时使上一向量的行失效。
module hqc_scan_dense (
    input wire clk, rst_n, start, index_valid,
    input wire [14:0] index_data,
    input wire read_enable,
    input wire [7:0] read_addr,
    output reg [127:0] read_data
);
    localparam ROWS = 139;
    (* ram_style = "distributed" *) reg [127:0] words [0:ROWS-1];
    reg [ROWS-1:0] present;
    wire [7:0] row = index_data[14:7];
    wire [127:0] previous = present[row] ? words[row] : 128'd0;
    always @(posedge clk) begin
        if (!rst_n || start)
            present <= 0;
        else if (index_valid)
            present[row] <= 1'b1;
        if (index_valid)
            words[row] <= previous | (128'd1 << index_data[6:0]);
        if (read_enable)
            read_data <= present[read_addr] ? words[read_addr] : 128'd0;
    end
endmodule
