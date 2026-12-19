// 作用：隔离“两个数组写表达式”和“选址后单写”对同步 RAM 推断的影响。
// 第三十三轮：只保留 128 位全字写、A 优先和同步读旧值，不接入 KEM。
module hqc_ram_branch #(parameter integer AW=9) (
    input wire clk, we_a, we_b,
    input wire [AW-1:0] rd, wa, wb,
    input wire [127:0] da, db,
    output reg [127:0] q
);
    (* ram_style="block" *) reg [127:0] mem[0:(1<<AW)-1];
    always @(posedge clk) begin
        q <= mem[rd];
        if(we_a) mem[wa] <= da;
        else if(we_b) mem[wb] <= db;
    end
endmodule

module hqc_ram_mux #(parameter integer AW=9) (
    input wire clk, we_a, we_b,
    input wire [AW-1:0] rd, wa, wb,
    input wire [127:0] da, db,
    output reg [127:0] q
);
    (* ram_style="block" *) reg [127:0] mem[0:(1<<AW)-1];
    wire [AW-1:0] address = we_a ? wa : wb;
    wire [127:0] data = we_a ? da : db;
    always @(posedge clk) begin
        q <= mem[rd];
        if(we_a || we_b) mem[address] <= data;
    end
endmodule

// 四个实例只有 clk 共用。使能、地址、输入和输出均独立引到 OOC 顶层。
module hqc_memory_probe (
    input wire clk, input wire [3:0] we_a, we_b,
    input wire [37:0] rd, wa, wb,
    input wire [511:0] da, db,
    output wire [511:0] q
);
    (* keep_hierarchy="yes" *) hqc_ram_branch #(.AW(9)) branch_512 (
        clk,we_a[0],we_b[0],rd[8:0],wa[8:0],wb[8:0],da[127:0],db[127:0],q[127:0]);
    (* keep_hierarchy="yes" *) hqc_ram_mux #(.AW(9)) mux_512 (
        clk,we_a[1],we_b[1],rd[17:9],wa[17:9],wb[17:9],da[255:128],db[255:128],q[255:128]);
    (* keep_hierarchy="yes" *) hqc_ram_branch #(.AW(10)) branch_1024 (
        clk,we_a[2],we_b[2],rd[27:18],wa[27:18],wb[27:18],da[383:256],db[383:256],q[383:256]);
    (* keep_hierarchy="yes" *) hqc_ram_mux #(.AW(10)) mux_1024 (
        clk,we_a[3],we_b[3],rd[37:28],wa[37:28],wb[37:28],da[511:384],db[511:384],q[511:384]);
endmodule
