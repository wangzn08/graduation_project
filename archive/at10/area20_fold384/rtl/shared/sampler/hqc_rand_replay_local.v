// 迭代：改用分布式小容量存储。
// 迭代：20k LUT 版同步预读下一随机字，并旁路同址写入。
// 作用：在本地保存 Support2 随机字，按原握手回放或跳过已直送 r2 的前缀。
// 迭代：AT10 用 64 位分布式 RAM 替代共享向量库的往返读，避免每两个随机字等待一次返回。
module hqc_rand_replay_local #(parameter RAW_WORDS=113, BYPASS_WORDS=0) (
    input wire clk, rst_n, capture_start, bypass_prefix,
    input wire [63:0] capture_data, input wire capture_valid,
    output wire capture_ready, output reg capture_done,
    input wire replay_enable, output wire [63:0] replay_data,
    output wire replay_valid, input wire replay_ready
);
    localparam INDEX_BITS = RAW_WORDS > 1 ? $clog2(RAW_WORDS+1) : 1;
    (* ram_style = "distributed" *) reg [63:0] words [0:RAW_WORDS-1];
    reg [INDEX_BITS-1:0] write_addr, read_addr;
    reg capturing, captured;
    assign capture_ready = capturing;
    assign replay_valid = replay_enable && captured;
    wire advance = replay_valid && replay_ready && read_addr < RAW_WORDS-1;
    wire [INDEX_BITS-1:0] address = capture_start ? (bypass_prefix ? BYPASS_WORDS : 0)
                                                    : (advance ? read_addr+1'b1 : read_addr);
    reg [63:0] data_q, bypass_data;
    reg bypass_q;
    always @(posedge clk) begin
        data_q <= words[address];
        bypass_q <= capture_valid && capture_ready && address==write_addr;
        if(capture_valid && capture_ready) bypass_data <= capture_data;
    end
    assign replay_data = bypass_q ? bypass_data : data_q;
    always @(posedge clk) begin
        if (capture_valid && capture_ready) words[write_addr] <= capture_data;
        if (!rst_n || capture_start) begin
            capturing <= rst_n && capture_start;
            captured <= 0;
            capture_done <= 0;
            write_addr <= 0;
            read_addr <= bypass_prefix ? BYPASS_WORDS : 0;
        end else begin
            capture_done <= 0;
            if (capture_valid && capture_ready) begin
                if (write_addr == RAW_WORDS-1) begin
                    capturing <= 0;
                    captured <= read_addr < RAW_WORDS;
                    capture_done <= 1;
                end else write_addr <= write_addr + 1'b1;
            end
            if (replay_valid && replay_ready) begin
                if (read_addr == RAW_WORDS-1) captured <= 0;
                else read_addr <= read_addr + 1'b1;
            end
        end
    end
endmodule
