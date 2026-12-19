// 第三十五轮。θ 同列同位跨行配对。列差分与 θ 并行发射，保留 fused 的 χ 和吸收边界。
// 第三十五轮。将第 19 号通道的 θ 异或直接并入共享 χ 对及本通道输出。
// hqc_keccak_round.v
// 第三十四轮。仅在合并吸收模式将末行五个通道的 θ 异或并入 χ，复用各列的 Δ。
// 末行无需吸收选择。保留其余二十个通道的原更新方式、轮常量与接口。
// 作用：按轮号对 Keccak 状态执行一轮置换。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 f99c820。

module hqc_keccak_round (
	state_in,
	round_index,
	state_out,
	permute,
	absorb_data
);
	parameter [0:0] FUSED_CHI = 1;
	parameter [0:0] PACKED_UPDATE = 0;
	input wire [1599:0] state_in;
	input wire [4:0] round_index;
	output wire [1599:0] state_out;
	input wire permute;
	input wire [63:0] absorb_data;
	wire [63:0] a [0:24];
	wire [63:0] c [0:4];
	wire [63:0] d [0:4];
	wire [63:0] theta [0:24];
	wire [63:0] b [0:24];
	wire [63:0] b_state [0:24];
	wire [63:0] b_delta [0:24];
	wire [63:0] chi [0:24];
	function automatic signed [31:0] rho_offset;
		input reg signed [31:0] lane;
		case (lane)
			0: rho_offset = 0;
			1: rho_offset = 1;
			2: rho_offset = 62;
			3: rho_offset = 28;
			4: rho_offset = 27;
			5: rho_offset = 36;
			6: rho_offset = 44;
			7: rho_offset = 6;
			8: rho_offset = 55;
			9: rho_offset = 20;
			10: rho_offset = 3;
			11: rho_offset = 10;
			12: rho_offset = 43;
			13: rho_offset = 25;
			14: rho_offset = 39;
			15: rho_offset = 41;
			16: rho_offset = 45;
			17: rho_offset = 15;
			18: rho_offset = 21;
			19: rho_offset = 8;
			20: rho_offset = 18;
			21: rho_offset = 2;
			22: rho_offset = 61;
			23: rho_offset = 56;
			default: rho_offset = 14;
		endcase
	endfunction
	function automatic [63:0] round_constant;
		input reg [4:0] round_i;
		case (round_i)
			0: round_constant = 64'h0000000000000001;
			1: round_constant = 64'h0000000000008082;
			2: round_constant = 64'h800000000000808a;
			3: round_constant = 64'h8000000080008000;
			4: round_constant = 64'h000000000000808b;
			5: round_constant = 64'h0000000080000001;
			6: round_constant = 64'h8000000080008081;
			7: round_constant = 64'h8000000000008009;
			8: round_constant = 64'h000000000000008a;
			9: round_constant = 64'h0000000000000088;
			10: round_constant = 64'h0000000080008009;
			11: round_constant = 64'h000000008000000a;
			12: round_constant = 64'h000000008000808b;
			13: round_constant = 64'h800000000000008b;
			14: round_constant = 64'h8000000000008089;
			15: round_constant = 64'h8000000000008003;
			16: round_constant = 64'h8000000000008002;
			17: round_constant = 64'h8000000000000080;
			18: round_constant = 64'h000000000000800a;
			19: round_constant = 64'h800000008000000a;
			20: round_constant = 64'h8000000080008081;
			21: round_constant = 64'h8000000000008080;
			22: round_constant = 64'h0000000080000001;
			23: round_constant = 64'h8000000080008008;
			default: round_constant = 1'sb0;
		endcase
	endfunction
	genvar _gv_lane_1;
	generate
		for (_gv_lane_1 = 0; _gv_lane_1 < 25; _gv_lane_1 = _gv_lane_1 + 1) begin : g_unpack
			localparam lane = _gv_lane_1;
			assign a[lane] = state_in[64 * lane+:64];
		end
	endgenerate
	genvar _gv_x_1;
	generate
		for (_gv_x_1 = 0; _gv_x_1 < 5; _gv_x_1 = _gv_x_1 + 1) begin : g_theta_columns
			localparam x = _gv_x_1;
			assign c[x] = (((a[x] ^ a[x + 5]) ^ a[x + 10]) ^ a[x + 15]) ^ a[x + 20];
			if (PACKED_UPDATE) begin : g_packed
				// 列 x=3 的 Δ 由下方同列剩余的 θ 通道同时生成。
				if (x != 3) begin : g_separate
					genvar _gv_z_1;
					for (_gv_z_1 = 0; _gv_z_1 < 64; _gv_z_1 = _gv_z_1 + 2) begin : g_pair
						localparam z = _gv_z_1;
						LUT6_2 #(.INIT(64'h0ff00ff066666666)) u_delta(
							.I0(c[(x + 4) % 5][z]),
							.I1(c[(x + 1) % 5][(z + 63) % 64]),
							.I2(c[(x + 4) % 5][z + 1]),
							.I3(c[(x + 1) % 5][z]),
							.I4(1'b0),
							.I5(1'b1),
							.O5(d[x][z]),
							.O6(d[x][z + 1])
						);
					end
				end
			end
			else begin : g_plain
				assign d[x] = c[(x + 4) % 5] ^ {c[(x + 1) % 5][62:0], c[(x + 1) % 5][63]};
			end
		end
	endgenerate
	genvar _gv_y_1;
	generate
		for (_gv_y_1 = 0; _gv_y_1 < 5; _gv_y_1 = _gv_y_1 + 1) begin : g_theta_rows
			localparam y = _gv_y_1;
			genvar _gv_x_2;
			for (_gv_x_2 = 0; _gv_x_2 < 5; _gv_x_2 = _gv_x_2 + 1) begin : g_theta_lanes
				localparam x = _gv_x_2;
				localparam signed [31:0] LANE = x + (5 * y);
				if (PACKED_UPDATE) begin : g_packed
					// 目标行为 4 的五个通道和第 19 号通道直接使用状态与 Δ。
					localparam integer DEST_ROW = ((2 * x) + (3 * y)) % 5;
					if (DEST_ROW == 4 || (DEST_ROW == 3 && y == 4)) begin : g_direct
						assign theta[LANE] = 64'b0;
					end
					// π 中源行加二，目标行加一。分别配对目的行 0/1 和 2/3。
					else if (DEST_ROW == 0 || DEST_ROW == 2) begin : g_first
						localparam integer NEXT = x + 5 * ((y + 2) % 5);
						genvar _gv_z_2;
						for (_gv_z_2 = 0; _gv_z_2 < 64; _gv_z_2 = _gv_z_2 + 1) begin : g_bit
							localparam z = _gv_z_2;
							if (x == 3 && DEST_ROW == 2) begin : g_single
								// 目标 19 已在 χ 内融合。O5 产生 Δ，O6 产生目标 12 的 θ。
								LUT6_2 #(.INIT(64'h9696969666666666)) u_delta_theta(
									.I0(c[(x + 4) % 5][z]),
									.I1(c[(x + 1) % 5][(z + 63) % 64]),
									.I2(a[LANE][z]),
									.I3(1'b0),
									.I4(1'b0),
									.I5(1'b1),
									.O5(d[x][z]),
									.O6(theta[LANE][z])
								);
							end
							else begin : g_pair
								LUT6_2 #(.INIT(64'h9966996696969696)) u_theta(
									.I0(c[(x + 4) % 5][z]),
									.I1(c[(x + 1) % 5][(z + 63) % 64]),
									.I2(a[LANE][z]),
									.I3(a[NEXT][z]),
									.I4(1'b0),
									.I5(1'b1),
									.O5(theta[LANE][z]),
									.O6(theta[NEXT][z])
								);
							end
						end
					end
				end
				else begin : g_plain
					assign theta[LANE] = a[LANE] ^ d[x];
				end
			end
		end
	endgenerate
	genvar _gv_y_2;
	generate
		for (_gv_y_2 = 0; _gv_y_2 < 5; _gv_y_2 = _gv_y_2 + 1) begin : g_rhopi_rows
			localparam y = _gv_y_2;
			genvar _gv_x_3;
			for (_gv_x_3 = 0; _gv_x_3 < 5; _gv_x_3 = _gv_x_3 + 1) begin : g_rhopi_lanes
				localparam x = _gv_x_3;
				localparam signed [31:0] SOURCE = x + (5 * y);
				localparam signed [31:0] DEST = y + (5 * (((2 * x) + (3 * y)) % 5));
				localparam signed [31:0] ROT = rho_offset(SOURCE);
				if (ROT == 0) begin : g_no_rotate
					assign b[DEST] = theta[SOURCE];
					assign b_state[DEST] = a[SOURCE];
					assign b_delta[DEST] = d[x];
				end
				else begin : g_rotate
					assign b[DEST] = {theta[SOURCE][63 - ROT:0], theta[SOURCE][63:64 - ROT]};
					assign b_state[DEST] = {a[SOURCE][63 - ROT:0], a[SOURCE][63:64 - ROT]};
					assign b_delta[DEST] = {d[x][63 - ROT:0], d[x][63:64 - ROT]};
				end
			end
		end
	endgenerate
	genvar _gv_y_3;
	generate
		for (_gv_y_3 = 0; _gv_y_3 < 5; _gv_y_3 = _gv_y_3 + 1) begin : g_chi_rows
			localparam y = _gv_y_3;
			genvar _gv_x_4;
			for (_gv_x_4 = 0; _gv_x_4 < 5; _gv_x_4 = _gv_x_4 + 1) begin : g_chi_lanes
				localparam x = _gv_x_4;
				localparam signed [31:0] LANE = x + (5 * y);
				if (PACKED_UPDATE) begin : g_update
					localparam signed [31:0] N1 = ((x + 1) % 5) + (5 * y);
					localparam signed [31:0] N2 = ((x + 2) % 5) + (5 * y);
					localparam signed [31:0] N3 = ((x + 3) % 5) + (5 * y);
					wire [63:0] rc = round_constant(round_index);
					genvar _gv_z_3;
					for (_gv_z_3 = 0; _gv_z_3 < 64; _gv_z_3 = _gv_z_3 + 1) begin : g_bit
						localparam z = _gv_z_3;
						if (LANE < 17) begin : g_rate
							wire chi_a;
							if ((LANE == 0) && ((64'h800000008000808b >> z) & 1)) begin : genblk1
								// 仅 ι 注入位重算 θ[0] 与轮常量的异或，避免单独串行一级。
								LUT6 #(.INIT(64'h6996699669966996)) u_iota(
									.I0(c[4][z]),
									.I1(c[1][(z + 63) % 64]),
									.I2(a[0][z]),
									.I3(rc[z]),
									.I4(1'b0),
									.I5(1'b0),
									.O(chi_a)
								);
							end
							else begin : genblk1
								assign chi_a = b[LANE][z];
							end
							LUT6 #(.INIT(64'h9a9a9a9a00ffff00)) u_update(
								.I0(chi_a),
								.I1(b[N1][z]),
								.I2(b[N2][z]),
								.I3(a[LANE][z]),
								.I4(absorb_data[z]),
								.I5(permute),
								.O(state_out[(64 * LANE) + z])
							);
						end
						else if (LANE >= 20) begin : g_last_row
							(* dont_touch = "yes" *) LUT6 #(.INIT(64'h6666966996696666)) u_chi(
								.I0(b_state[LANE][z]),
								.I1(b_delta[LANE][z]),
								.I2(b_state[N1][z]),
								.I3(b_delta[N1][z]),
								.I4(b_state[N2][z]),
								.I5(b_delta[N2][z]),
								.O(state_out[(64 * LANE) + z])
							);
						end
						else if (LANE == 17) begin : g_pair
							LUT6_2 #(.INIT(64'h3cc3cccca99aa99a)) u_chi_pair(
								.I0(b[LANE][z]),
								.I1(b[N1][z]),
								.I2(b_state[N2][z]),
								.I3(b_delta[N2][z]),
								.I4(b[N3][z]),
								.I5(1'b1),
								.O5(state_out[(64 * LANE) + z]),
								.O6(state_out[(64 * N1) + z])
							);
						end
						else if (LANE == 19) begin : g_single
							assign state_out[(64 * LANE) + z] = b_state[LANE][z] ^ b_delta[LANE][z] ^ (~b[N1][z] & b[N2][z]);
						end
					end
				end
				else if (FUSED_CHI) begin : g_fused
					genvar _gv_z_4;
					for (_gv_z_4 = 0; _gv_z_4 < 64; _gv_z_4 = _gv_z_4 + 1) begin : g_bit
						localparam z = _gv_z_4;
						(* dont_touch = "yes" *) LUT6 #(.INIT(64'h6666966996696666)) u_chi(
							.I0(b_state[LANE][z]),
							.I1(b_delta[LANE][z]),
							.I2(b_state[((x + 1) % 5) + (5 * y)][z]),
							.I3(b_delta[((x + 1) % 5) + (5 * y)][z]),
							.I4(b_state[((x + 2) % 5) + (5 * y)][z]),
							.I5(b_delta[((x + 2) % 5) + (5 * y)][z]),
							.O(chi[LANE][z])
						);
					end
				end
				else begin : g_reference
					assign chi[LANE] = b[LANE] ^ (~b[((x + 1) % 5) + (5 * y)] & b[((x + 2) % 5) + (5 * y)]);
				end
				if (!PACKED_UPDATE && (LANE == 0)) begin : g_iota
					assign state_out[64 * LANE+:64] = chi[LANE] ^ round_constant(round_index);
				end
				else if (!PACKED_UPDATE) begin : g_plain
					assign state_out[64 * LANE+:64] = chi[LANE];
				end
			end
		end
	endgenerate
endmodule
