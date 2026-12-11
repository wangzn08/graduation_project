// hqc_hash_msg_stream.v
// 作用：按消息描述组织哈希输入，输出数据、有效字节掩码和结束标志。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 8f12aeb。

module hqc_hash_msg_stream (
	clk,
	rst_n,
	start,
	desc,
	scalar_data,
	suffix,
	msg_data,
	msg_keep,
	msg_valid,
	msg_last,
	msg_ready,
	busy,
	done
);
	reg _sv2v_0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [40:0] desc;
	input wire [255:0] scalar_data;
	input wire [7:0] suffix;
	output reg [63:0] msg_data;
	output reg [7:0] msg_keep;
	output reg msg_valid;
	output reg msg_last;
	input wire msg_ready;
	output reg busy;
	output reg done;
	reg [255:0] scalar_q;
	reg [7:0] suffix_q;
	reg [15:0] remaining_q;
	reg [2:0] beat_q;
	reg active_q;
	wire msg_fire = msg_valid && msg_ready;
	function automatic [7:0] keep_mask;
		input reg [15:0] remaining;
		case (remaining)
			16'd1: keep_mask = 8'h01;
			16'd2: keep_mask = 8'h03;
			16'd3: keep_mask = 8'h07;
			16'd4: keep_mask = 8'h0f;
			16'd5: keep_mask = 8'h1f;
			16'd6: keep_mask = 8'h3f;
			16'd7: keep_mask = 8'h7f;
			default: keep_mask = 8'hff;
		endcase
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		case (beat_q)
			3'd0: msg_data = scalar_q[63:0];
			3'd1: msg_data = scalar_q[127:64];
			3'd2: msg_data = scalar_q[191:128];
			3'd3: msg_data = scalar_q[255:192];
			default: msg_data = {56'd0, suffix_q};
		endcase
		msg_keep = keep_mask(remaining_q);
		msg_valid = active_q;
		msg_last = active_q && (remaining_q <= 8);
		busy = active_q;
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			scalar_q <= 1'sb0;
			suffix_q <= 1'sb0;
			remaining_q <= 1'sb0;
			beat_q <= 1'sb0;
			active_q <= 1'b0;
			done <= 1'b0;
		end
		else begin
			done <= 1'b0;
			if (start) begin
				scalar_q <= scalar_data;
				suffix_q <= suffix;
				remaining_q <= desc[22-:16];
				beat_q <= 1'sb0;
				active_q <= desc[22-:16] != 0;
				if (desc[22-:16] == 0)
					done <= 1'b1;
			end
			else if (msg_fire) begin
				if (remaining_q <= 8) begin
					remaining_q <= 1'sb0;
					active_q <= 1'b0;
					done <= 1'b1;
				end
				else begin
					remaining_q <= remaining_q - 8;
					beat_q <= beat_q + 1'b1;
				end
			end
		end
	always @(posedge clk) begin
		if (rst_n && start)
			;
		if (rst_n && msg_fire)
			;
	end
	initial _sv2v_0 = 0;
endmodule
