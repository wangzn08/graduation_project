// 作用：在同一块双端口向量 RAM 中存放七个槽，A 口服务标量，B 口服务乘法或比较。
// 迭代：20k LUT 实验将八个并行读口收为一个 128 位端口，乘法器逐字装入。
module hqc_vec128_single_clock(
    input wire clk, rst,
    input wire [7:0] mul_re, input wire [55:0] mul_row,
    output reg [7:0] mul_valid, output wire [1023:0] mul_data,
    input wire scalar_re, scalar_we, scalar_tail,
    input wire [2:0] scalar_bank, input wire [6:0] scalar_row,
    input wire [127:0] scalar_wdata,
    output reg scalar_valid, output reg [127:0] scalar_data,
    input wire aux_re, input wire [2:0] aux_bank, input wire [6:0] aux_row,
    output reg aux_valid, output reg [127:0] aux_data
);
    (* ram_style="block" *) reg [127:0] memory [0:1023];
    wire [2:0] mul_bank = {|(mul_re & 8'hf0), |(mul_re & 8'hcc), |(mul_re & 8'haa)};
    reg [9:0] a_addr, b_addr;
    reg [127:0] wdata, a_read, b_read, a_pipe, b_pipe, mul_word;
    reg we, a_re, b_re;
    reg [1:0] av, bv; reg scalar_return, aux_return;
    reg [7:0] mul_q, mul_ram_valid;
    assign mul_data={8{mul_word}};
    always @(posedge clk) begin
        a_addr<={scalar_row,scalar_bank};
        b_addr<=aux_re ? {aux_row,aux_bank} : {mul_row[6:0],mul_bank};
        wdata<=scalar_tail ? {123'b0,scalar_wdata[4:0]} : scalar_wdata;
        we<=!rst && scalar_we;
        a_re<=!rst && scalar_re;
        b_re<=!rst && (aux_re || |mul_re);
        if(we) memory[a_addr]<=wdata;
        if(a_re) a_read<=memory[a_addr];
        if(b_re) b_read<=memory[b_addr];
        mul_q<=rst || aux_re ? 0 : mul_re;
        mul_ram_valid<=rst ? 0 : mul_q;
        mul_valid<=rst ? 0 : mul_ram_valid;
        if(|mul_ram_valid) mul_word<=b_read;
        av<=rst ? 0 : {av[0],scalar_re};
        bv<=rst ? 0 : {bv[0],aux_re};
        // 标量和比较读取比乘法读晚一拍发布，与原控制器接口一致。
        a_pipe<=a_read;
        b_pipe<=b_read;
        scalar_data<=a_pipe;
        aux_data<=b_pipe;
        scalar_valid<=!rst && scalar_return;
        aux_valid<=!rst && aux_return;
    end

    always @(posedge clk) begin
        scalar_return<=!rst && av[1];
        aux_return<=!rst && bv[1];
    end
    // synthesis translate_off
    always @(posedge clk) if (!rst && |mul_re &&
        ((mul_re & (mul_re-1'b1)) != 0 || mul_row != {8{mul_row[6:0]}}))
        $fatal(1,"word loader requires one bank and a shared row address");
    // synthesis translate_on
endmodule
