// hqc_bram_sdpram.v
// 作用：封装独立读写地址的简单双口 RAM。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 2d3a685。

module hqc_bram_sdpram (
	clk,
	we,
	waddr,
	wdata,
	raddr,
	rdata
);
	parameter signed [31:0] DEPTH = 2048;
	parameter signed [31:0] AW = $clog2(DEPTH);
	parameter signed [31:0] W = 64;
	input wire clk;
	input wire we;
	input wire [AW - 1:0] waddr;
	input wire [W - 1:0] wdata;
	input wire [AW - 1:0] raddr;
	output wire [W - 1:0] rdata;
	xpm_memory_sdpram #(
		.ADDR_WIDTH_A(AW),
		.ADDR_WIDTH_B(AW),
		.AUTO_SLEEP_TIME(0),
		.BYTE_WRITE_WIDTH_A(W),
		.CLOCKING_MODE("common_clock"),
		.ECC_MODE("no_ecc"),
		.MEMORY_INIT_FILE("none"),
		.MEMORY_INIT_PARAM("0"),
		.MEMORY_OPTIMIZATION("true"),
		.MEMORY_PRIMITIVE("block"),
		.MEMORY_SIZE(DEPTH * W),
		.MESSAGE_CONTROL(0),
		.READ_DATA_WIDTH_B(W),
		.READ_LATENCY_B(1),
		.READ_RESET_VALUE_B("0"),
		.RST_MODE_A("SYNC"),
		.RST_MODE_B("SYNC"),
		.SIM_ASSERT_CHK(0),
		.USE_EMBEDDED_CONSTRAINT(0),
		.USE_MEM_INIT(0),
		.WAKEUP_TIME("disable_sleep"),
		.WRITE_DATA_WIDTH_A(W),
		.WRITE_MODE_B("read_first")
	) u_ram(
		.clka(clk),
		.ena(1'b1),
		.wea(we),
		.addra(waddr),
		.dina(wdata),
		.injectsbiterra(1'b0),
		.injectdbiterra(1'b0),
		.clkb(clk),
		.enb(1'b1),
		.addrb(raddr),
		.regceb(1'b1),
		.rstb(1'b0),
		.doutb(rdata),
		.sbiterrb(),
		.dbiterrb(),
		.sleep(1'b0)
	);
endmodule
