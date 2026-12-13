// 作用：将 512 位环乘结果分四拍写入一个 128 位读写库，供流输出和常驻结果回读。
// 迭代：AT10 四抽头 FIR 使用后续块的计算间隙完成写回，末字仅保留五个有效位。
module hqc_fir_result_store (
    input wire clk, rst_n, block_valid,
    input wire [7:0] block_num,
    input wire [511:0] block_data,
    input wire external_write, zero_write,
    input wire [7:0] external_addr, stream_addr, read_addr,
    input wire [127:0] external_data,
    output wire [127:0] read_data
);
    (* ram_style="distributed" *) reg [127:0] memory [0:138];
    reg [511:0] pending_data;
    reg [7:0] pending_addr;
    reg writing;
    wire final_word = pending_addr[1:0] == 3 || pending_addr == 138;
    wire [127:0] word_data = pending_data[128*pending_addr[1:0]+:128];
    wire [127:0] masked_word = pending_addr == 138 ? {123'd0, word_data[4:0]} : word_data;
    wire [7:0] write_addr = external_write ? external_addr : zero_write ? stream_addr : pending_addr;
    assign read_data = memory[read_addr];

    always @(posedge clk) begin
        if (rst_n && (external_write || zero_write || writing))
            memory[write_addr] <= external_write ? external_data : zero_write ? 128'd0 : masked_word;
        if (!rst_n)
            writing <= 0;
        else if (block_valid) begin
            pending_data <= block_data;
            pending_addr <= block_num << 2;
            writing <= 1;
        end else if (writing) begin
            pending_addr <= pending_addr + 1'b1;
            if (final_word) writing <= 0;
        end
    end
    // synthesis translate_off
    always @(posedge clk) if (rst_n && writing && ((!final_word && block_valid) || external_write || zero_write))
        $fatal(1,"concurrent FIR result writes");
    // synthesis translate_on
endmodule
