// 迭代：AT10 将尾字标志和数据一起寄存，写入 RAM 时再清除高 123 位。
// 迭代：AT10 向量存储实验，同步接口与原时序保持一致，八个 bank 映射到分布式 RAM。
// 作用：八个向量存储体共用主时钟，端口 A 服务标量，端口 B 服务乘法器或辅助读取。
// 迭代：替换双相 SDP 调度，保留请求返回延迟、末字掩码和原有辅助读优先级。
module hqc_vec128_single_clock(
    input wire clk, rst,
    input wire [7:0] mul_re, input wire [55:0] mul_row,
    output reg [7:0] mul_valid, output reg [1023:0] mul_data,
    input wire scalar_re, scalar_we, scalar_tail,
    input wire [2:0] scalar_bank, input wire [6:0] scalar_row,
    input wire [127:0] scalar_wdata,
    output reg scalar_valid, output reg [127:0] scalar_data,
    input wire aux_re, input wire [2:0] aux_bank, input wire [6:0] aux_row,
    output reg aux_valid, output reg [127:0] aux_data
);
    reg [7:0] mul_q, mul_ram_valid;
    reg [55:0] rows_q;
    reg scalar_q, write_q, aux_q;
    reg [2:0] scalar_bank_q, aux_bank_q, scalar_return_bank, aux_return_bank;
    reg [6:0] scalar_row_q, aux_row_q;
    reg [127:0] write_data_q;
    reg write_tail_q;
    wire [127:0] masked_data = write_tail_q ? {123'd0,write_data_q[4:0]} : write_data_q;
    reg [1:0] scalar_pipe, aux_pipe;
    reg [127:0] scalar_mux_q, aux_mux_q;
    wire [127:0] port_a [0:7], port_b [0:7];
    genvar b;
    generate for (b=0;b<8;b=b+1) begin : g_bank
        (* ram_style="distributed" *) reg [127:0] mem [0:127];
        reg [127:0] a, d;
        wire [6:0] b_addr = aux_q ? aux_row_q : rows_q[(7-b)*7+:7];
        always @(posedge clk) begin
            if (write_q && scalar_bank_q==b) mem[scalar_row_q]<=masked_data;
            if (scalar_q && scalar_bank_q==b) a<=mem[scalar_row_q];
            if (mul_q[b] || (aux_q && aux_bank_q==b)) d<=mem[b_addr];
            if (mul_ram_valid[b]) mul_data[(7-b)*128+:128]<=d;
        end
        assign port_a[b]=a;
        assign port_b[b]=d;
    end endgenerate
    always @(posedge clk) begin
        mul_q<=rst || aux_re ? 0 : mul_re;
        rows_q<=mul_row;
        mul_ram_valid<=rst ? 0 : mul_q;
        mul_valid<=rst ? 0 : mul_ram_valid;
        write_q<=!rst && scalar_we;
        write_data_q<=scalar_wdata;
        write_tail_q<=scalar_tail;
        scalar_q<=!rst && scalar_re;
        aux_q<=!rst && aux_re;
        scalar_row_q<=scalar_row;
        aux_row_q<=aux_row;
        scalar_bank_q<=scalar_bank;
        aux_bank_q<=aux_bank;
        scalar_return_bank<=scalar_bank_q;
        aux_return_bank<=aux_bank_q;
        scalar_pipe<=rst ? 0 : {scalar_pipe[0],scalar_q};
        aux_pipe<=rst ? 0 : {aux_pipe[0],aux_q};
        scalar_valid<=!rst && scalar_pipe[1];
        aux_valid<=!rst && aux_pipe[1];
        if (scalar_pipe[0]) scalar_mux_q<=port_a[scalar_return_bank];
        if (aux_pipe[0]) aux_mux_q<=port_b[aux_return_bank];
        if (scalar_pipe[1]) scalar_data<=scalar_mux_q;
        if (aux_pipe[1]) aux_data<=aux_mux_q;
    end
endmodule
