// hqc_rm_fast.v
// 作用：在 RM 消息符号与码字之间执行编码和译码。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 7fd5e73。

module hqc_rm_fast (
	clk,
	rst_n,
	start,
	decode,
	symbol_in,
	rm_word_in,
	rm_word_out,
	symbol_out,
	busy,
	done
);
	reg _sv2v_0;
	parameter signed [31:0] PEAK_LANES = 16;
	parameter [0:0] FOLD_FHT = 1;
	parameter [0:0] STREAM_PEAK = 0;
	parameter signed [31:0] TERMINAL_BITS = 0;
	parameter signed [31:0] TERMINAL_W = 10;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire decode;
	input wire [7:0] symbol_in;
	input wire [383:0] rm_word_in;
	output reg [383:0] rm_word_out;
	output reg [7:0] symbol_out;
	output wire busy;
	output wire done;
	localparam signed [31:0] TILES = 128 >> TERMINAL_BITS;
	localparam signed [31:0] TILE_SIZE = 1 << TERMINAL_BITS;
	localparam signed [31:0] BATCHES = TILES / PEAK_LANES;
	localparam signed [31:0] BATCH_W = (BATCHES > 1 ? $clog2(BATCHES) : 1);
	localparam signed [31:0] LANE_W = $clog2(PEAK_LANES);
	reg [3:0] state_q;
	reg [2:0] pass_q;
	reg subtract_q;
	reg [127:0] encoded_q;
	reg signed [9:0] metric_q [0:127];
	reg signed [9:0] metric_next [0:127];
	reg signed [9:0] butterfly_sum_q [0:63];
	reg signed [8:0] metric_adjusted [0:PEAK_LANES - 1];
	reg [7:0] metric_abs [0:PEAK_LANES - 1];
	reg [BATCH_W - 1:0] peak_batch_q;
	reg [15:0] candidate_next [0:PEAK_LANES - 1];
	reg [15:0] candidate_q [0:PEAK_LANES - 1];
	reg [15:0] cmp_l1 [0:(PEAK_LANES / 2) - 1];
	reg [15:0] cmp_l2 [0:(PEAK_LANES / 4) - 1];
	reg [15:0] batch8_q [0:(PEAK_LANES / 4) - 1];
	reg [15:0] cmp_l3 [0:(PEAK_LANES / 8) - 1];
	reg [15:0] batch4_q [0:(PEAK_LANES / 8) - 1];
	reg [15:0] cmp_l4 [0:(PEAK_LANES >= 16 ? PEAK_LANES / 16 : 1) - 1];
	reg [15:0] batch_winner;
	reg [BATCH_W - 1:0] candidate_tag_q;
	reg [BATCH_W - 1:0] batch8_tag_q;
	reg [BATCH_W - 1:0] batch_tag_q;
	reg [15:0] batch_best_q [0:BATCHES - 1];
	reg [15:0] pair_best_q [0:(BATCHES > 1 ? BATCHES / 2 : 1) - 1];
	reg [15:0] final_winner;
	reg [7:0] final_symbol;
	reg [15:0] stream_best_q;
	reg [2:0] peak_valid_q;
	wire [15:0] stream_next = ((batch_winner[15:8] > stream_best_q[15:8]) || ((batch_winner[15:8] == stream_best_q[15:8]) && (batch_winner[6:0] < stream_best_q[6:0])) ? batch_winner : stream_best_q);
	function automatic [127:0] encode_symbol;
		input reg [7:0] m;
		reg [31:0] first_word;
		reg [31:0] word0;
		reg [31:0] word1;
		reg [31:0] word2;
		reg [31:0] word3;
		begin
			first_word = {32 {m[7]}};
			first_word = first_word ^ ({32 {m[0]}} & 32'haaaaaaaa);
			first_word = first_word ^ ({32 {m[1]}} & 32'hcccccccc);
			first_word = first_word ^ ({32 {m[2]}} & 32'hf0f0f0f0);
			first_word = first_word ^ ({32 {m[3]}} & 32'hff00ff00);
			first_word = first_word ^ ({32 {m[4]}} & 32'hffff0000);
			word0 = first_word;
			first_word = first_word ^ {32 {m[5]}};
			word1 = first_word;
			first_word = first_word ^ {32 {m[6]}};
			word3 = first_word;
			first_word = first_word ^ {32 {m[5]}};
			word2 = first_word;
			encode_symbol = {word3, word2, word1, word0};
		end
	endfunction
	function automatic [15:0] select_winner;
		input reg [15:0] left;
		input reg [15:0] right;
		select_winner = ((right[15:8] > left[15:8]) || (((TERMINAL_BITS != 0) && (right[15:8] == left[15:8])) && (right[6:0] < left[6:0])) ? right : left);
	endfunction
	function automatic [8:0] sv2v_cast_9;
		input reg [8:0] inp;
		sv2v_cast_9 = inp;
	endfunction
	function automatic signed [9:0] sv2v_cast_10_signed;
		input reg signed [9:0] inp;
		sv2v_cast_10_signed = inp;
	endfunction
	function automatic signed [6:0] sv2v_cast_7_signed;
		input reg signed [6:0] inp;
		sv2v_cast_7_signed = inp;
	endfunction
	function automatic [7:0] sv2v_cast_8;
		input reg [7:0] inp;
		sv2v_cast_8 = inp;
	endfunction
	function automatic signed [LANE_W - 1:0] sv2v_cast_3FA0D_signed;
		input reg signed [LANE_W - 1:0] inp;
		sv2v_cast_3FA0D_signed = inp;
	endfunction
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 64; i = i + 1)
				if (FOLD_FHT) begin : sv2v_autoblock_2
					reg [10:0] with_carry;
					with_carry = {metric_q[2 * i], 1'b1} + {metric_q[(2 * i) + 1] ^ {10 {subtract_q}}, subtract_q};
					metric_next[i] = with_carry[10:1];
					metric_next[i + 64] = $signed(sv2v_cast_9(metric_next[i]));
				end
				else begin
					if (i == 0)
						metric_next[i] = metric_q[2 * i] + metric_q[(2 * i) + 1];
					else
						metric_next[i] = $signed(sv2v_cast_9(metric_q[2 * i] + metric_q[(2 * i) + 1]));
					metric_next[i + 64] = $signed(sv2v_cast_9(metric_q[2 * i] - metric_q[(2 * i) + 1]));
				end
		end
		begin : sv2v_autoblock_3
			reg signed [31:0] i;
			for (i = 0; i < PEAK_LANES; i = i + 1)
				if (TERMINAL_BITS != 0) begin : sv2v_autoblock_4
					reg signed [TERMINAL_W - 1:0] tile [0:TILE_SIZE - 1];
					reg signed [TERMINAL_W - 1:0] temp [0:TILE_SIZE - 1];
					reg [15:0] best;
					reg signed [31:0] group_id;
					group_id = (sv2v_cast_32_signed(peak_batch_q) * PEAK_LANES) + i;
					begin : sv2v_autoblock_5
						reg signed [31:0] k;
						for (k = 0; k < TILE_SIZE; k = k + 1)
							tile[k] = metric_q[(group_id * TILE_SIZE) + k] - (group_id == 0 ? sv2v_cast_10_signed(192 / TILE_SIZE) : 10'd0);
					end
					begin : sv2v_autoblock_6
						reg signed [31:0] s;
						for (s = 0; s < (TERMINAL_BITS - 1); s = s + 1)
							begin
								begin : sv2v_autoblock_7
									reg signed [31:0] k;
									for (k = 0; k < (TILE_SIZE / 2); k = k + 1)
										begin
											temp[k] = tile[2 * k] + tile[(2 * k) + 1];
											temp[k + (TILE_SIZE / 2)] = tile[2 * k] - tile[(2 * k) + 1];
										end
								end
								begin : sv2v_autoblock_8
									reg signed [31:0] k;
									for (k = 0; k < TILE_SIZE; k = k + 1)
										tile[k] = temp[k];
								end
							end
					end
					best = 1'sb0;
					begin : sv2v_autoblock_9
						reg signed [31:0] k;
						for (k = 0; k < (TILE_SIZE / 2); k = k + 1)
							begin : sv2v_autoblock_10
								reg signed [TERMINAL_W - 1:0] a;
								reg signed [TERMINAL_W - 1:0] b;
								reg [TERMINAL_W - 1:0] aa;
								reg [TERMINAL_W - 1:0] bb;
								reg branch;
								reg positive;
								reg [6:0] position;
								reg [15:0] witness;
								a = tile[2 * k];
								b = tile[(2 * k) + 1];
								aa = (a < 0 ? -a : a);
								bb = (b < 0 ? -b : b);
								branch = ((a != 0) && (b != 0)) && (a[TERMINAL_W - 1] != b[TERMINAL_W - 1]);
								positive = (a != 0 ? a > 0 : b > 0);
								position = sv2v_cast_7_signed(group_id + ((k + (branch ? TILE_SIZE / 2 : 0)) * TILES));
								witness = {sv2v_cast_8(aa + bb), positive, position};
								best = (k == 0 ? witness : select_winner(best, witness));
							end
					end
					candidate_next[i] = best;
					metric_adjusted[i] = 1'sb0;
					metric_abs[i] = 1'sb0;
				end
				else begin
					metric_adjusted[i] = metric_q[{peak_batch_q, sv2v_cast_3FA0D_signed(i)}];
					if ((peak_batch_q == 0) && (i == 0))
						metric_adjusted[i] = metric_q[0] - 10'sd192;
					metric_abs[i] = (metric_adjusted[i][8] ? -metric_adjusted[i] : metric_adjusted[i]);
					candidate_next[i] = {metric_abs[i], metric_adjusted[i] > 0, peak_batch_q, sv2v_cast_3FA0D_signed(i)};
				end
		end
		begin : sv2v_autoblock_11
			reg signed [31:0] i;
			for (i = 0; i < (PEAK_LANES / 2); i = i + 1)
				cmp_l1[i] = select_winner(candidate_q[2 * i], candidate_q[(2 * i) + 1]);
		end
		begin : sv2v_autoblock_12
			reg signed [31:0] i;
			for (i = 0; i < (PEAK_LANES / 4); i = i + 1)
				cmp_l2[i] = select_winner(cmp_l1[2 * i], cmp_l1[(2 * i) + 1]);
		end
		begin : sv2v_autoblock_13
			reg signed [31:0] i;
			for (i = 0; i < (PEAK_LANES / 8); i = i + 1)
				cmp_l3[i] = select_winner(batch8_q[2 * i], batch8_q[(2 * i) + 1]);
		end
		begin : sv2v_autoblock_14
			reg signed [31:0] i;
			for (i = 0; i < (PEAK_LANES / 16); i = i + 1)
				cmp_l4[i] = select_winner(batch4_q[2 * i], batch4_q[(2 * i) + 1]);
		end
		if (PEAK_LANES == 8)
			batch_winner = batch4_q[0];
		else if (PEAK_LANES == 32)
			batch_winner = select_winner(cmp_l4[0], cmp_l4[1]);
		else
			batch_winner = cmp_l4[0];
		final_winner = pair_best_q[0];
		begin : sv2v_autoblock_15
			reg signed [31:0] i;
			for (i = 1; i < (BATCHES / 2); i = i + 1)
				final_winner = select_winner(final_winner, pair_best_q[i]);
		end
		final_symbol = final_winner[7:0];
	end
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_16
			reg signed [31:0] copy;
			for (copy = 0; copy < 3; copy = copy + 1)
				rm_word_out[(2 - copy) * 128+:128] = encoded_q;
		end
	end
	assign busy = state_q != 4'd0;
	assign done = state_q == 4'd8;
	function automatic signed [2:0] sv2v_cast_3_signed;
		input reg signed [2:0] inp;
		sv2v_cast_3_signed = inp;
	endfunction
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state_q <= 4'd0;
			pass_q <= 1'sb0;
			subtract_q <= 1'b0;
			encoded_q <= 1'sb0;
			symbol_out <= 1'sb0;
		end
		else
			(* full_case, parallel_case *)
			case (state_q)
				4'd0:
					if (start) begin
						if (decode) begin
							pass_q <= 1'sb0;
							subtract_q <= 1'b0;
							state_q <= 4'd1;
						end
						else begin
							encoded_q <= encode_symbol(symbol_in);
							state_q <= 4'd8;
						end
					end
				4'd1: begin
					if (FOLD_FHT)
						subtract_q <= !subtract_q;
					if (!FOLD_FHT || subtract_q) begin
						if (pass_q == sv2v_cast_3_signed(6 - TERMINAL_BITS))
							state_q <= 4'd2;
						else
							pass_q <= pass_q + 1'b1;
					end
				end
				4'd2:
					if (peak_batch_q == (BATCHES - 1))
						state_q <= 4'd3;
				4'd3: state_q <= 4'd4;
				4'd4: state_q <= 4'd5;
				4'd5:
					if (STREAM_PEAK) begin
						symbol_out <= stream_next[7:0];
						state_q <= 4'd8;
					end
					else
						state_q <= 4'd6;
				4'd6: state_q <= 4'd7;
				4'd7: begin
					symbol_out <= final_symbol;
					state_q <= 4'd8;
				end
				4'd8: state_q <= 4'd0;
				default: state_q <= 4'd0;
			endcase
	function automatic [9:0] sv2v_cast_10;
		input reg [9:0] inp;
		sv2v_cast_10 = inp;
	endfunction
	always @(posedge clk) begin
		if (((state_q == 4'd0) && start) && decode)
			peak_valid_q <= 1'sb0;
		else
			peak_valid_q <= {peak_valid_q[1:0], state_q == 4'd2};
		if (((state_q == 4'd0) && start) && decode)
			stream_best_q <= 1'sb0;
		else if (STREAM_PEAK && peak_valid_q[2])
			stream_best_q <= stream_next;
		if (((state_q == 4'd0) && start) && decode) begin : sv2v_autoblock_17
			reg signed [31:0] i;
			for (i = 0; i < 128; i = i + 1)
				metric_q[i] <= (sv2v_cast_10(rm_word_in[256 + i]) + sv2v_cast_10(rm_word_in[128 + i])) + sv2v_cast_10(rm_word_in[0 + i]);
		end
		else if (state_q == 4'd1) begin
			if (FOLD_FHT && !subtract_q) begin : sv2v_autoblock_18
				reg signed [31:0] i;
				for (i = 0; i < 64; i = i + 1)
					butterfly_sum_q[i] <= (i == 0 ? metric_next[i] : $signed(sv2v_cast_9(metric_next[i])));
			end
			else begin
				begin : sv2v_autoblock_19
					reg signed [31:0] i;
					for (i = 0; i < 64; i = i + 1)
						begin
							metric_q[i] <= (FOLD_FHT ? butterfly_sum_q[i] : metric_next[i]);
							metric_q[i + 64] <= metric_next[i + 64];
						end
				end
				if (pass_q == sv2v_cast_3_signed(6 - TERMINAL_BITS))
					peak_batch_q <= 1'sb0;
			end
		end
		if (state_q == 4'd2) begin
			candidate_tag_q <= peak_batch_q;
			batch8_tag_q <= candidate_tag_q;
			batch_tag_q <= batch8_tag_q;
			begin : sv2v_autoblock_20
				reg signed [31:0] i;
				for (i = 0; i < PEAK_LANES; i = i + 1)
					candidate_q[i] <= candidate_next[i];
			end
			begin : sv2v_autoblock_21
				reg signed [31:0] i;
				for (i = 0; i < (PEAK_LANES / 4); i = i + 1)
					batch8_q[i] <= cmp_l2[i];
			end
			begin : sv2v_autoblock_22
				reg signed [31:0] i;
				for (i = 0; i < (PEAK_LANES / 8); i = i + 1)
					batch4_q[i] <= cmp_l3[i];
			end
			if (!STREAM_PEAK && (peak_batch_q >= 3))
				batch_best_q[batch_tag_q] <= batch_winner;
			if (peak_batch_q != (BATCHES - 1))
				peak_batch_q <= peak_batch_q + 1'b1;
		end
		else if (state_q == 4'd3) begin
			batch8_tag_q <= candidate_tag_q;
			batch_tag_q <= batch8_tag_q;
			begin : sv2v_autoblock_23
				reg signed [31:0] i;
				for (i = 0; i < (PEAK_LANES / 4); i = i + 1)
					batch8_q[i] <= cmp_l2[i];
			end
			begin : sv2v_autoblock_24
				reg signed [31:0] i;
				for (i = 0; i < (PEAK_LANES / 8); i = i + 1)
					batch4_q[i] <= cmp_l3[i];
			end
			if (!STREAM_PEAK)
				batch_best_q[batch_tag_q] <= batch_winner;
		end
		else if (state_q == 4'd4) begin
			batch_tag_q <= batch8_tag_q;
			begin : sv2v_autoblock_25
				reg signed [31:0] i;
				for (i = 0; i < (PEAK_LANES / 8); i = i + 1)
					batch4_q[i] <= cmp_l3[i];
			end
			if (!STREAM_PEAK)
				batch_best_q[batch_tag_q] <= batch_winner;
		end
		else if (state_q == 4'd5) begin
			if (!STREAM_PEAK)
				batch_best_q[batch_tag_q] <= batch_winner;
		end
		else if (state_q == 4'd6) begin : sv2v_autoblock_26
			reg signed [31:0] i;
			for (i = 0; i < (BATCHES / 2); i = i + 1)
				pair_best_q[i] <= select_winner(batch_best_q[2 * i], batch_best_q[(2 * i) + 1]);
		end
	end
	always @(posedge clk) begin
		if ((rst_n && (state_q == 4'd2)) && (TERMINAL_BITS != 0)) begin : sv2v_autoblock_27
			reg signed [31:0] i;
			for (i = 0; i < 128; i = i + 1)
				begin : sv2v_autoblock_28
					reg signed [31:0] centered;
					centered = sv2v_cast_32_signed($signed(metric_q[i])) - (i < TILE_SIZE ? 192 / TILE_SIZE : 0);
				end
		end
		if (rst_n && (state_q == 4'd2)) begin : sv2v_autoblock_29
			reg signed [31:0] i;
			for (i = 0; i < PEAK_LANES; i = i + 1) begin end
		end
		if (rst_n && (state_q == 4'd1)) begin
			begin : sv2v_autoblock_30
				reg signed [31:0] i;
				for (i = 1; i < 64; i = i + 1) begin end
			end
			begin : sv2v_autoblock_31
				reg signed [31:0] i;
				for (i = 0; i < 64; i = i + 1) begin end
			end
		end
	end
	initial _sv2v_0 = 0;
endmodule
