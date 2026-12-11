// hqc_mul_idx_store8.v
// 作用：按组向八路乘法器提供稀疏索引，处理索引写入和并行读取。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 713b895。

module hqc_mul_idx_store8 (
	clk,
	rst,
	wr_valid,
	wr_addr,
	wr_data,
	rd_en,
	rd_group,
	rd_data,
	rd_valid
);
	parameter signed [31:0] DATA_W = 15;
	parameter signed [31:0] BANKS = 8;
	parameter signed [31:0] DEPTH = 10;
	input wire clk;
	input wire rst;
	input wire [3:0] wr_valid;
	input wire [27:0] wr_addr;
	input wire [(4 * DATA_W) - 1:0] wr_data;
	input wire rd_en;
	input wire [3:0] rd_group;
	output wire [(BANKS * DATA_W) - 1:0] rd_data;
	output reg [BANKS - 1:0] rd_valid;
	genvar _gv_bank_2;
	function automatic signed [2:0] sv2v_cast_3_signed;
		input reg signed [2:0] inp;
		sv2v_cast_3_signed = inp;
	endfunction
	generate
		for (_gv_bank_2 = 0; _gv_bank_2 < BANKS; _gv_bank_2 = _gv_bank_2 + 1) begin : g_read_data
			localparam bank = _gv_bank_2;
			localparam signed [31:0] WR_LANE = bank % 4;
			(* ram_style = "distributed" *) reg [DATA_W - 1:0] mem [0:DEPTH - 1];
			reg [DEPTH - 1:0] valid_rows;
			reg [DATA_W - 1:0] rd_data_q;
			wire write_en = ((!rst && wr_valid[WR_LANE]) && (wr_addr[(3 - WR_LANE) * 7+:7] < (BANKS * DEPTH))) && (wr_addr[((3 - WR_LANE) * 7) + 2-:3] == sv2v_cast_3_signed(bank));
			assign rd_data[((BANKS - 1) - bank) * DATA_W+:DATA_W] = rd_data_q;
			always @(posedge clk) begin
				if (write_en)
					mem[wr_addr[((3 - WR_LANE) * 7) + 6-:4]] <= wr_data[(3 - WR_LANE) * DATA_W+:DATA_W];
				if (!rst && rd_en)
					rd_data_q <= ((rd_group < DEPTH) && valid_rows[rd_group] ? mem[rd_group] : {DATA_W {1'sb0}});
			end
			always @(posedge clk)
				if (rst)
					valid_rows <= 1'sb0;
				else if (write_en)
					valid_rows[wr_addr[((3 - WR_LANE) * 7) + 6-:4]] <= 1'b1;
		end
	endgenerate
	always @(posedge clk)
		if (rst)
			rd_valid <= 1'sb0;
		else begin
			rd_valid <= (rd_en ? {BANKS {1'b1}} : {BANKS {1'sb0}});
			begin : sv2v_autoblock_1
				reg signed [31:0] lane;
				for (lane = 0; lane < 4; lane = lane + 1)
					if (wr_valid[lane])
						;
			end
			begin : sv2v_autoblock_2
				reg signed [31:0] left;
				for (left = 0; left < 4; left = left + 1)
					begin : sv2v_autoblock_3
						reg signed [31:0] right;
						for (right = left + 1; right < 4; right = right + 1)
							if ((wr_valid[left] && wr_valid[right]) && (wr_addr[((3 - left) * 7) + 2-:3] == wr_addr[((3 - right) * 7) + 2-:3]))
								$error("hqc_mul_idx_store8 write-bank collision");
					end
			end
		end
	initial if ((BANKS != 8) || (DEPTH != 10))
		$error("hqc_mul_idx_store8 requires eight 10-entry banks");
endmodule
