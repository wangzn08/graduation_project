// hqc_sdp_clock.v
// 作用：从主时钟生成向量存储所用快时钟，并控制复位释放和就绪信号。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 cf48d15。MMCM 输入周期已对齐 6.667 ns 约束。

module hqc_sdp_clock (
	clk,
	rst_n,
	clk_fast,
	rst_fast,
	ready
);
	input wire clk;
	input wire rst_n;
	output wire clk_fast;
	output wire rst_fast;
	output reg ready;
	wire clk_fb_raw;
	wire clk_fb;
	wire fast_raw;
	wire locked;
	MMCME2_BASE #(
		.CLKIN1_PERIOD(6.667),
		.DIVCLK_DIVIDE(1),
		.CLKFBOUT_MULT_F(8.0),
		.CLKOUT0_DIVIDE_F(4.0),
		.CLKOUT0_PHASE(180.0),
		.CLKOUT0_DUTY_CYCLE(0.5),
		.STARTUP_WAIT("FALSE")
	) u_mmcm(
		.CLKIN1(clk),
		.CLKFBIN(clk_fb),
		.CLKFBOUT(clk_fb_raw),
		.CLKOUT0(fast_raw),
		.LOCKED(locked),
		.PWRDWN(1'b0),
		.RST(!rst_n)
	);
	BUFG u_fb(
		.I(clk_fb_raw),
		.O(clk_fb)
	);
	BUFG u_fast(
		.I(fast_raw),
		.O(clk_fast)
	);
	wire release_n = rst_n && locked;
	(* ASYNC_REG = "TRUE" *) reg [1:0] core_reset_q;
	reg [1:0] fast_reset_q;
	always @(posedge clk or negedge release_n)
		if (!release_n)
			core_reset_q <= 1'sb1;
		else
			core_reset_q <= {core_reset_q[0], 1'b0};
	always @(posedge clk_fast or negedge release_n)
		if (!release_n)
			fast_reset_q <= 1'sb1;
		else
			fast_reset_q <= {fast_reset_q[0], core_reset_q[1]};
	assign rst_fast = fast_reset_q[1];
	always @(posedge clk or negedge release_n)
		if (!release_n)
			ready <= 1'b0;
		else
			ready <= !rst_fast;
endmodule
