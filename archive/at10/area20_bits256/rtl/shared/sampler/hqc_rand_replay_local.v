// 迭代：回放起点先于捕获末字写入，直接使用 RAM 预读数据。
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
    (* ram_style = "block" *) reg [63:0] words [0:RAW_WORDS-1];
    reg [INDEX_BITS-1:0] write_addr, read_addr;
    reg capturing, captured;
    assign capture_ready = capturing;
    assign replay_valid = replay_enable && captured;
    wire advance = replay_valid && replay_ready && read_addr < RAW_WORDS-1;
    wire [INDEX_BITS-1:0] address = capture_start ? (bypass_prefix ? BYPASS_WORDS : 0)
                                                    : (advance ? read_addr+1'b1 : read_addr);
    // 回放首地址为 0 或 38，完整接收 114 个字后才允许取数。
    reg [63:0] data_q;
    always @(posedge clk) data_q<=words[address];
    assign replay_data=data_q;
    // synthesis translate_off
    initial if(BYPASS_WORDS>=RAW_WORDS-1) $fatal(1,"replay start overlaps last write");
    // synthesis translate_on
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
