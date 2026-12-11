// hqc_rs_coeff_rf.v
// 作用：为 RS 运算提供系数寄存器文件及读数据有效标志。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 6ccb395。

module hqc_rs_coeff_rf (
	clk,
	rst_n,
	re,
	raddr,
	rdata,
	rvalid,
	we,
	waddr,
	wdata
);
	input wire clk;
	input wire rst_n;
	input wire [1:0] re;
	input wire [5:0] raddr;
	output wire [255:0] rdata;
	output reg [1:0] rvalid;
	input wire [31:0] we;
	input wire [5:0] waddr;
	input wire [255:0] wdata;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			rvalid <= 1'sb0;
		else
			rvalid <= re;
	genvar _gv_bank_5;
	generate
		for (_gv_bank_5 = 0; _gv_bank_5 < 2; _gv_bank_5 = _gv_bank_5 + 1) begin : g_bank
			localparam bank = _gv_bank_5;
			xpm_memory_sdpram #(
				.ADDR_WIDTH_A(3),
				.ADDR_WIDTH_B(3),
				.BYTE_WRITE_WIDTH_A(8),
				.WRITE_DATA_WIDTH_A(128),
				.READ_DATA_WIDTH_B(128),
				.MEMORY_SIZE(1024),
				.CLOCKING_MODE("common_clock"),
				.MEMORY_PRIMITIVE("block"),
				.READ_LATENCY_B(1),
				.WRITE_MODE_B("read_first"),
				.ECC_MODE("no_ecc"),
				.MEMORY_INIT_FILE("none"),
				.MEMORY_INIT_PARAM("0"),
				.USE_MEM_INIT(0),
				.SIM_ASSERT_CHK(1),
				.WAKEUP_TIME("disable_sleep")
			) u_ram(
				.clka(clk),
				.clkb(clk),
				.ena(|we[(1 - bank) * 16+:16]),
				.enb(re[bank]),
				.addra(waddr[(1 - bank) * 3+:3]),
				.addrb(raddr[(1 - bank) * 3+:3]),
				.dina(wdata[(1 - bank) * 128+:128]),
				.wea(we[(1 - bank) * 16+:16]),
				.doutb(rdata[(1 - bank) * 128+:128]),
				.rstb(1'b0),
				.regceb(1'b1),
				.sleep(1'b0),
				.injectdbiterra(1'b0),
				.injectsbiterra(1'b0),
				.dbiterrb(),
				.sbiterrb()
			);
		end
	endgenerate
endmodule
