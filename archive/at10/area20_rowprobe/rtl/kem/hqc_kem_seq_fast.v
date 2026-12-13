// 迭代：20k LUT 实验按 64 位字显式译码种子与摘要写使能。
// 迭代：20k LUT 单抽头同步 RAM 环乘，三个发布期限随候选配置。
// 迭代：AT10 封装的随机流在本地保存并按需回放。
// 迭代：AT10 的 r2、e 与 r1 共用定长扫描器，后两者在线写入稠密向量。
// 迭代：AT10 三抽头试验的外部发布周期为 1620/3890/6100。
// 迭代：AT10 四抽头 FIR 替换八路乘法，沿用原共享向量库接口。
// 迭代：AT10 仅在 Y 无可用输入并请求取字时请求补充秘密流。
// 迭代：AT10 在恒定接收的哈希状态就地判定握手，移除采样器到哈希写使能的路径。
// hqc_kem_seq_fast.v
// 作用：调度 KeyGen、Encaps、Decaps 的共享运算单元、访存和结果提交。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。

// 迭代：向量存储和计算共用主时钟。
module hqc_kem_seq_fast (
	clk,
	rst_n,
	start,
	mode,
	seed,
	seed_ek_in,
	m_in,
	salt_in,
	seed_dk_in,
	sigma_in,
	key_data,
	key_valid,
	key_ready,
	key_last,
	ct_data,
	ct_valid,
	ct_ready,
	ct_last,
	seed_ek,
	seed_dk,
	rd_vec,
	rd_addr,
	rd_data,
	rd_valid,
	k_out,
	busy,
	done
);
	reg _sv2v_0;
	parameter signed [31:0] N = 17669;
	parameter signed [31:0] LOGN = 15;
	parameter signed [31:0] OMEGA = 66;
	parameter signed [31:0] OMEGA_R = 75;
	parameter signed [31:0] OMEGA_E = 75;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [1:0] mode;
	input wire [255:0] seed;
	input wire [255:0] seed_ek_in;
	input wire [127:0] m_in;
	input wire [127:0] salt_in;
	input wire [255:0] seed_dk_in;
	input wire [127:0] sigma_in;
	input wire [63:0] key_data;
	input wire key_valid;
	output wire key_ready;
	input wire key_last;
	input wire [63:0] ct_data;
	input wire ct_valid;
	output wire ct_ready;
	input wire ct_last;
	output reg [255:0] seed_ek;
	output reg [255:0] seed_dk;
	input wire [1:0] rd_vec;
	input wire [9:0] rd_addr;
	output reg [63:0] rd_data;
	output reg rd_valid;
	output wire [255:0] k_out;
	output wire busy;
	output wire done;
	localparam signed [31:0] hqc_kem_pkg_VEC128_WORDS = 139;
	localparam signed [31:0] WORDS = hqc_kem_pkg_VEC128_WORDS;
	localparam signed [31:0] MAX_SUPPORT_WEIGHT = (OMEGA > OMEGA_R ? OMEGA : OMEGA_R);
	localparam signed [31:0] SUPPORT_RAW_WORDS = (((2 * OMEGA_R) + OMEGA_E) + 1) / 2;
	localparam [0:0] SUPPORT_HALF_WORD = (OMEGA_R % 2) != 0;
	localparam [0:0] HASH_MUL_OVERLAP = 1'b0;
	reg hj_early_done_q;
	reg product_valid_q;
	reg enc_early_mul_q;
	reg kg_early_mul_q;
	wire x_direct_arm;
	localparam [0:0] VECTOR_PIPELINE = 1'b1;
	localparam [0:0] HQC51_BASELINE = 1;
	reg [6:0] state_q;
	wire [6:0] hash_state;
	reg dc_hj_codec_q;
	reg dc_hj_done_q;
	localparam [0:0] DEC_H_OVERLAP = 0;
	reg dec_h_run_q;
	reg dec_h_ready_q;
	assign hash_state = (dec_h_run_q ? 7'd20 : (dc_hj_codec_q ? 7'd61 : state_q));
	localparam [0:0] EARLY_REJECT_HASH = 1;
	reg [1:0] op_mode_q;
	reg rebuild_q;
	localparam [0:0] COPY_MUL_OVERLAP = HQC51_BASELINE && !HASH_MUL_OVERLAP;
	wire kg_flow = (op_mode_q == 2'd0) || (HQC51_BASELINE && rebuild_q);
	wire rebuild_copy;
	reg [7:0] rebuild_req_q;
	reg [7:0] rebuild_rsp_q;
	wire rebuild_read;
	wire rebuild_valid;
	wire [127:0] rebuild_word;
	assign rebuild_copy = state_q == 7'd65;
	wire rng_normal = op_mode_q == 2'd1;
	wire retain_rebuilt_h = (HQC51_BASELINE && (op_mode_q == 2'd2)) && !DEC_H_OVERLAP;
	reg rng_reenc_q;
	wire rng_use_replay = rng_normal || rng_reenc_q;
	reg [2:0] pc_q;
	reg [40:0] active_desc;
	function automatic [40:0] keygen_desc;
		input reg [2:0] pc;
		reg [40:0] d;
		begin
			d = 1'sb0;
			d[35-:3] = 3'd0;
			d[32-:3] = 3'd0;
			d[29-:3] = 3'd0;
			d[26-:3] = 3'd0;
			d[23] = 1'd0;
			case (pc)
				3'd0: begin
					d[40-:5] = 5'd1;
					d[26-:3] = 3'd0;
					d[22-:16] = 16'd33;
				end
				3'd1: begin
					d[40-:5] = 5'd2;
					d[26-:3] = 3'd4;
					d[22-:16] = 16'd32;
					d[6-:7] = OMEGA[6:0];
				end
				3'd2: begin
					d[40-:5] = 5'd2;
					d[26-:3] = 3'd4;
					d[6-:7] = OMEGA[6:0];
				end
				3'd3: begin
					d[40-:5] = 5'd1;
					d[26-:3] = 3'd4;
					d[22-:16] = 16'd32;
				end
				3'd4: begin
					d[40-:5] = 5'd3;
					d[35-:3] = 3'd3;
					d[29-:3] = 3'd0;
					d[6-:7] = OMEGA[6:0];
				end
				3'd5: begin
					d[40-:5] = 5'd6;
					d[35-:3] = 3'd2;
					d[32-:3] = 3'd1;
					d[29-:3] = 3'd3;
					d[22-:16] = WORDS;
				end
				default: d[40-:5] = 5'd11;
			endcase
			keygen_desc = d;
		end
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		active_desc = keygen_desc(pc_q);
		if (!kg_flow) begin
			active_desc = 1'sb0;
			active_desc[40-:5] = 5'd1;
			active_desc[26-:3] = 3'd4;
			active_desc[23] = 1'd1;
			active_desc[6-:7] = OMEGA_R[6:0];
			case (hash_state)
				7'd18: begin
					active_desc[26-:3] = 3'd1;
					active_desc[22-:16] = 16'd2242;
				end
				7'd19: begin
					active_desc[26-:3] = 3'd2;
					active_desc[22-:16] = 16'd65;
				end
				7'd20: active_desc[22-:16] = (HQC51_BASELINE ? 16'd32 : 16'd33);
				7'd49: begin
					active_desc[26-:3] = 3'd1;
					active_desc[22-:16] = 16'd2242;
				end
				7'd61: begin
					active_desc[26-:3] = 3'd3;
					active_desc[22-:16] = 16'd4482;
				end
				default: active_desc[22-:16] = (HQC51_BASELINE ? 16'd32 : 16'd33);
			endcase
		end
	end
	wire start_accept;
	wire host_write_pending;
	localparam signed [31:0] ENC_RELEASE_CLOCKS = 100000;
	localparam signed [31:0] KG_RELEASE_CLOCKS = 50000;
	localparam signed [31:0] DEC_RELEASE_CLOCKS = 200000;
	localparam signed [31:0] RELEASE_AGE_W = 18;
	function automatic signed [17:0] sv2v_cast_E3CC5_signed;
		input reg signed [17:0] inp;
		sv2v_cast_E3CC5_signed = inp;
	endfunction
	wire [17:0] release_limit = sv2v_cast_E3CC5_signed((op_mode_q == 2'd0 ? KG_RELEASE_CLOCKS : (op_mode_q == 2'd2 ? DEC_RELEASE_CLOCKS : ENC_RELEASE_CLOCKS)));
	wire mode_has_release = ((mode == 2'd0) || (mode == 2'd1)) || (mode == 2'd2);
	reg [17:0] release_age_q;
	reg release_active_q;
	wire release_due = release_age_q == release_limit;
	wire release_allowed = !release_active_q || release_due;
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			release_active_q <= 1'b0;
			release_age_q <= 1'sb0;
		end
		else if (start_accept) begin
			release_active_q <= mode_has_release;
			release_age_q <= 1'sb0;
		end
		else if (release_active_q && !release_due)
			release_age_q <= release_age_q + 1'b1;
	wire release_result = ((state_q == 7'd17) && !host_write_pending) && release_allowed;
	assign rebuild_read = (rebuild_copy && (rebuild_req_q < WORDS)) && !host_write_pending;
	wire host_read_idle = (state_q == 7'd0) || release_result;
	localparam signed [31:0] VECTOR_READ_AHEAD = 2;
	wire vectors_ready = rst_n;
	wire key_fire;
	reg [8:0] key_count_q;
	reg [63:0] key_low_q;
	reg [7:0] key_tail_byte_q;
	reg key_loaded_q;
	wire ct_fire;
	reg [9:0] ct_count_q;
	reg [63:0] ct_low_q;
	reg [63:0] ct_v_low_q;
	reg [55:0] ct_carry_q;
	reg [63:0] ct_uv_boundary_q;
	reg [63:0] ct_vs_boundary_q;
	reg [63:0] ct_salt_mid_q;
	reg [127:0] ct_salt_q;
	reg ct_loaded_q;
	// 空闲且向量存储就绪时才能启动。封装还需载入密钥，解封装还需载入密文。
	assign start_accept = ((vectors_ready && (state_q == 7'd0)) && start) && (((mode == 2'd0) || ((mode == 2'd1) && key_loaded_q)) || ((mode == 2'd2) && ct_loaded_q));
	assign ct_ready = (vectors_ready && (state_q == 7'd0)) && !start_accept;
	assign key_ready = ((vectors_ready && (state_q == 7'd0)) && !start_accept) && !ct_valid;
	assign key_fire = key_valid && key_ready;
	assign ct_fire = ct_valid && ct_ready;
	reg msg_start_q;
	wire [255:0] kg_msg_scalar;
	wire [7:0] kg_msg_suffix;
	wire [63:0] kg_msg_data;
	wire [7:0] kg_msg_keep;
	wire kg_msg_valid;
	wire kg_msg_last;
	reg kg_msg_ready;
	assign kg_msg_scalar = (pc_q == 3'd0 ? seed : (pc_q == 3'd1 ? seed_dk : seed_ek));
	assign kg_msg_suffix = (pc_q == 3'd0 ? 8'h02 : 8'h01);
	hqc_hash_msg_stream u_msg(
		.clk(clk),
		.rst_n(rst_n),
		.start(msg_start_q),
		.desc(active_desc),
		.scalar_data(kg_msg_scalar),
		.suffix(kg_msg_suffix),
		.msg_data(kg_msg_data),
		.msg_keep(kg_msg_keep),
		.msg_valid(kg_msg_valid),
		.msg_last(kg_msg_last),
		.msg_ready(kg_msg_ready),
		.busy(),
		.done()
	);
	reg [255:0] enc_seed_ek_q;
	reg [127:0] enc_m_q;
	reg [127:0] enc_salt_q;
	reg [255:0] hash_ek_q;
	reg [511:0] k_theta_q;
	reg [255:0] dec_seed_dk_q;
	reg [127:0] dec_sigma_q;
	reg [127:0] dec_m_q;
	reg [255:0] k_bar_q;
	reg [255:0] k_dec_q;
	reg dec_reenc_q;
	reg fo_mismatch_q;
	localparam [0:0] FO_PIPELINE = 1;
	wire fo_compare_fire;
	wire fo_pending_q;
	wire [7:0] fo_bad_q;
	reg [9:0] enc_msg_beat_q;
	reg [127:0] hh_buf_q;
	reg [127:0] hh_next_buf_q;
	reg hh_buf_valid_q;
	reg hh_next_valid_q;
	reg hh_read_pending_q;
	reg [8:0] hh_issue_count_q;
	reg hh_word_pop;
	reg [2:0] hh_occupancy_after;
	wire [127:0] hh_head;
	wire hh_head_valid;
	wire hh_can_issue;
	reg [7:0] hj_v_prev_q;
	reg [63:0] enc_msg_data;
	reg [7:0] enc_msg_keep;
	reg enc_msg_valid;
	reg enc_msg_last;
	reg [63:0] enc_pipe_data_q;
	reg [7:0] enc_pipe_keep_q;
	reg [9:0] enc_pipe_beat_q;
	reg enc_pipe_valid_q;
	reg enc_pipe_last_q;
	wire enc_src_ready;
	wire enc_src_fire;
	reg [63:0] msg_data;
	reg [7:0] msg_keep;
	reg msg_valid;
	reg msg_last;
	wire msg_ready;
	always @(*) begin
		if (_sv2v_0)
			;
		enc_msg_data = 1'sb0;
		enc_msg_keep = 8'hff;
		enc_msg_valid = 1'b0;
		enc_msg_last = 1'b0;
		case (hash_state)
			7'd18:
				if (enc_msg_beat_q < 4) begin
					enc_msg_data = enc_seed_ek_q[64 * enc_msg_beat_q+:64];
					enc_msg_valid = 1'b1;
				end
				else if (enc_msg_beat_q < 280) begin
					enc_msg_data = (enc_msg_beat_q[0] ? hh_head[127:64] : hh_head[63:0]);
					enc_msg_valid = hh_head_valid;
				end
				else if (enc_msg_beat_q == 280) begin
					enc_msg_data = {56'h00000000000001, key_tail_byte_q};
					enc_msg_keep = 8'h03;
					enc_msg_valid = 1'b1;
					enc_msg_last = 1'b1;
				end
			7'd19: begin
				enc_msg_valid = enc_msg_beat_q < 9;
				if (enc_msg_beat_q < 4)
					enc_msg_data = hash_ek_q[64 * enc_msg_beat_q+:64];
				else if (enc_msg_beat_q < 6)
					enc_msg_data = enc_m_q[64 * (enc_msg_beat_q - 4)+:64];
				else if (enc_msg_beat_q < 8)
					enc_msg_data = enc_salt_q[64 * (enc_msg_beat_q - 6)+:64];
				else begin
					enc_msg_data = 64'd0;
					enc_msg_keep = 8'h01;
					enc_msg_last = 1'b1;
				end
			end
			7'd20: begin
				enc_msg_valid = !dec_h_ready_q && (enc_msg_beat_q < (HQC51_BASELINE ? 4 : 5));
				if (enc_msg_beat_q < 4) begin
					enc_msg_data = enc_seed_ek_q[64 * enc_msg_beat_q+:64];
					enc_msg_last = HQC51_BASELINE && (enc_msg_beat_q == 3);
				end
				else begin
					enc_msg_data = 64'h0000000000000001;
					enc_msg_keep = 8'h01;
					enc_msg_last = 1'b1;
				end
			end
			7'd21, 7'd63: begin
				enc_msg_valid = ((hash_state != 7'd21) || !rng_use_replay) && (enc_msg_beat_q < (HQC51_BASELINE ? 4 : 5));
				if (enc_msg_beat_q < 4) begin
					enc_msg_data = k_theta_q[256 + (64 * enc_msg_beat_q)+:64];
					enc_msg_last = HQC51_BASELINE && (enc_msg_beat_q == 3);
				end
				else begin
					enc_msg_data = 64'h0000000000000001;
					enc_msg_keep = 8'h01;
					enc_msg_last = 1'b1;
				end
			end
			7'd49:
				if (enc_msg_beat_q < 4) begin
					enc_msg_data = enc_seed_ek_q[64 * enc_msg_beat_q+:64];
					enc_msg_valid = 1'b1;
				end
				else if (enc_msg_beat_q < 280) begin
					enc_msg_data = (enc_msg_beat_q[0] ? hh_head[127:64] : hh_head[63:0]);
					enc_msg_valid = hh_head_valid;
				end
				else if (enc_msg_beat_q == 280) begin
					enc_msg_data = {56'h00000000000001, key_tail_byte_q};
					enc_msg_keep = 8'h03;
					enc_msg_valid = 1'b1;
					enc_msg_last = 1'b1;
				end
			7'd50, 7'd51, 7'd52, 7'd53: begin
				enc_msg_valid = !HQC51_BASELINE && (enc_msg_beat_q < 5);
				if (enc_msg_beat_q < 4)
					enc_msg_data = dec_seed_dk_q[64 * enc_msg_beat_q+:64];
				else begin
					enc_msg_data = 64'h0000000000000001;
					enc_msg_keep = 8'h01;
					enc_msg_last = 1'b1;
				end
			end
			7'd61:
				if (enc_msg_beat_q < 4) begin
					enc_msg_data = hash_ek_q[64 * enc_msg_beat_q+:64];
					enc_msg_valid = 1'b1;
				end
				else if (enc_msg_beat_q < 6) begin
					enc_msg_data = dec_sigma_q[64 * (enc_msg_beat_q - 4)+:64];
					enc_msg_valid = 1'b1;
				end
				else if (enc_msg_beat_q < 282) begin
					enc_msg_data = (enc_msg_beat_q[0] ? hh_head[127:64] : hh_head[63:0]);
					enc_msg_valid = hh_head_valid;
				end
				else if (enc_msg_beat_q == 282) begin
					enc_msg_data = ct_uv_boundary_q;
					enc_msg_valid = 1'b1;
				end
				else if (enc_msg_beat_q < 558) begin
					if ((enc_msg_beat_q - 283) & 1)
						enc_msg_data = {hh_head[55:0], hj_v_prev_q};
					else
						enc_msg_data = hh_head[119:56];
					enc_msg_valid = hh_head_valid;
				end
				else if (enc_msg_beat_q == 558) begin
					enc_msg_data = ct_vs_boundary_q;
					enc_msg_valid = 1'b1;
				end
				else if (enc_msg_beat_q == 559) begin
					enc_msg_data = ct_salt_mid_q;
					enc_msg_valid = 1'b1;
				end
				else if (enc_msg_beat_q == 560) begin
					enc_msg_data = {56'h00000000000003, ct_salt_q[127:120]};
					enc_msg_keep = 8'h03;
					enc_msg_valid = 1'b1;
					enc_msg_last = 1'b1;
				end
			default:
				;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		hh_word_pop = 1'b0;
		if (enc_src_fire) begin
			if (((((hash_state == 7'd18) || (hash_state == 7'd49)) && (enc_msg_beat_q >= 4)) && (enc_msg_beat_q < 280)) && enc_msg_beat_q[0])
				hh_word_pop = 1'b1;
			else if ((((hash_state == 7'd61) && (enc_msg_beat_q >= 6)) && (enc_msg_beat_q < 282)) && enc_msg_beat_q[0])
				hh_word_pop = 1'b1;
			else if ((((hash_state == 7'd61) && (enc_msg_beat_q >= 283)) && (enc_msg_beat_q < 558)) && !((enc_msg_beat_q - 283) & 1))
				hh_word_pop = 1'b1;
		end
	end
	assign enc_src_ready = !kg_flow && (!enc_pipe_valid_q || msg_ready);
	assign enc_src_fire = enc_msg_valid && enc_src_ready;
	always @(*) begin
		if (_sv2v_0)
			;
		if (!kg_flow) begin
			msg_data = enc_pipe_data_q;
			msg_keep = enc_pipe_keep_q;
			msg_valid = enc_pipe_valid_q;
			msg_last = enc_pipe_last_q;
			kg_msg_ready = 1'b0;
		end
		else begin
			msg_data = kg_msg_data;
			msg_keep = kg_msg_keep;
			msg_valid = kg_msg_valid;
			msg_last = kg_msg_last;
			kg_msg_ready = msg_ready;
		end
	end
	reg sp_start_q;
	wire sp_launch;
	reg [15:0] sp_sq_len;
	wire [63:0] sp_sq_data;
	wire sp_sq_valid;
	reg sp_sq_ready;
	wire sp_busy;
	wire sp_done;
	reg [8:0] hash_lane_q;
	reg [63:0] hash_low_q;
	localparam [0:0] PARALLEL_H = 1'b1;
	reg [2:0] kg_h_msg_lane_q;
	reg kg_h_ready_q;
	wire kg_h_start = (state_q == 7'd2) && sp_start_q;
	wire kg_h_msg_ready;
	wire kg_h_sq_valid;
	wire kg_h_sq_two;
	wire [63:0] kg_h_sq_data;
	wire [63:0] kg_h_sq_hi;
	localparam [8:0] H_JOIN_AGE = 9'd472;
	reg [8:0] h_age_q;
	wire h_join_open = h_age_q == H_JOIN_AGE;
	always @(posedge clk)
		if (!rst_n || kg_h_start)
			h_age_q <= 1'sb0;
		else if (!h_join_open)
			h_age_q <= h_age_q + 1'b1;
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			kg_h_msg_lane_q <= 1'sb0;
			kg_h_ready_q <= 1'b0;
		end
		else if (kg_h_start) begin
			kg_h_msg_lane_q <= 1'sb0;
			kg_h_ready_q <= 1'b0;
		end
		else begin
			if (kg_h_msg_ready && (kg_h_msg_lane_q < 4))
				kg_h_msg_lane_q <= kg_h_msg_lane_q + 1'b1;
			if (kg_h_sq_valid && (hash_lane_q == 9'd276))
				kg_h_ready_q <= 1'b1;
		end
	wire [7:0] join_addr;
	wire [127:0] join_data;
	assign kg_h_msg_ready = 0;
	assign kg_h_sq_two = join_addr != 138;
	assign kg_h_sq_data = join_data[63:0];
	assign kg_h_sq_hi = join_data[127:64];
	wire kg_h_word_fire = kg_h_sq_valid || ((state_q == 7'd6) && sp_sq_valid);
	wire [63:0] kg_h_word = (kg_h_sq_valid ? kg_h_sq_data : sp_sq_data);
	wire [127:0] kg_h_pair = (kg_h_sq_two && !hash_lane_q[0] ? {kg_h_sq_hi, kg_h_word} : {kg_h_word, hash_low_q});
	wire tb_stall_y = 1'b0;
	wire tb_stall_x = 1'b0;
	wire sp_sq_continuous;
	wire sp_sq_stop;
	reg rng_capture_q;
	reg rng_r2_done_q;
	wire rng_mem_re;
	wire rng_mem_we;
	wire rng_capture_ready;
	wire rng_capture_done;
	wire [5:0] rng_mem_addr;
	wire [127:0] rng_mem_wdata;
	wire [63:0] rng_replay_data;
	wire rng_replay_valid;
	localparam signed [31:0] R2_CAPTURE_WORDS = OMEGA_R / 2;
	wire tap_r2 = retain_rebuilt_h;
	reg [6:0] tap_words_q;
	wire tap_prefill = tap_r2 && (state_q == 7'd63);
	function automatic signed [6:0] sv2v_cast_7_signed;
		input reg signed [6:0] inp;
		sv2v_cast_7_signed = inp;
	endfunction
	wire tap_feed = tap_prefill && (tap_words_q < sv2v_cast_7_signed(R2_CAPTURE_WORDS));
	always @(posedge clk)
		if (!rst_n || rng_capture_q)
			tap_words_q <= 1'sb0;
		else if ((tap_feed && sp_sq_valid) && sp_sq_ready)
			tap_words_q <= tap_words_q + 1'b1;
	wire rng_r2_phase = ((state_q == 7'd20) || (state_q == 7'd21)) || tap_prefill;
	localparam [0:0] EARLY_R2_MUL = 1'b1;
	wire rng_e_phase = (state_q == 7'd24) || (state_q == 7'd25);
	wire rng_r1_phase = (state_q == 7'd29) || (state_q == 7'd30);
	wire rng_replay_enable = rng_use_replay && ((((rng_r2_phase && !tap_r2) && !rng_r2_done_q) || rng_e_phase) || rng_r1_phase);
	wire rng_h_write = sp_sq_valid && (hash_lane_q[0] || (hash_lane_q == 9'd276));
	wire rng_scalar_ready = (state_q != 7'd20) || !rng_h_write;
	always @(*) begin
		if (_sv2v_0)
			;
		sp_sq_len = 16'd0;
		if (kg_flow)
			case (pc_q)
				3'd0: sp_sq_len = 16'd64;
				3'd1: sp_sq_len = 16'd0;
				default: sp_sq_len = 16'd2209;
			endcase
		else
			case (hash_state)
				7'd18: sp_sq_len = 16'd32;
				7'd19: sp_sq_len = 16'd64;
				7'd20: sp_sq_len = 16'd2209;
				7'd49: sp_sq_len = 16'd32;
				7'd61: sp_sq_len = 16'd32;
				default: sp_sq_len = 16'd0;
			endcase
	end
	assign sp_sq_continuous = (((state_q == 7'd63) || (kg_flow && (pc_q == 3'd1))) || ((((op_mode_q == 2'd2) && !dec_reenc_q) && (state_q >= 7'd50)) && (state_q <= 7'd53))) || ((((op_mode_q == 2'd2) && dec_reenc_q) && (state_q >= 7'd21)) && (state_q <= 7'd31));
	assign sp_sq_stop = (((((state_q == 7'd5) || x_direct_arm) || ((state_q == 7'd31) && !rng_use_replay)) || ((state_q == 7'd63) && rng_capture_done)) || (state_q == 7'd53)) && sp_busy;
	wire seed_owner = state_q == 7'd64;
	wire seed_start;
	wire seed_done;
	wire seed_msg_valid;
	wire seed_msg_last;
	wire seed_sq_ready;
	wire sponge_msg_ready;
	wire sponge_sq_valid;
	wire [15:0] seed_msg_len;
	wire [15:0] seed_sq_len;
	wire [63:0] seed_msg_data;
	wire [7:0] seed_msg_keep;
	wire [255:0] seed_new_dk;
	wire [255:0] seed_new_ek;
	wire [127:0] seed_new_sigma;
	wire [2:0] seed_domain;
	hqc51_seed_expand u_seed(
		.clk(clk),
		.rst_n(rst_n),
		.start(start_accept && (mode != 2'd1)),
		.seed_kem(seed),
		.busy(),
		.done(seed_done),
		.seed_pke(),
		.seed_dk(seed_new_dk),
		.seed_ek(seed_new_ek),
		.sigma(seed_new_sigma),
		.sp_start(seed_start),
		.sp_domain(seed_domain),
		.sp_msg_len(seed_msg_len),
		.sp_sq_len(seed_sq_len),
		.sp_msg_data(seed_msg_data),
		.sp_msg_keep(seed_msg_keep),
		.sp_msg_valid(seed_msg_valid),
		.sp_msg_last(seed_msg_last),
		.sp_msg_ready(seed_owner && sponge_msg_ready),
		.sp_sq_data(sp_sq_data),
		.sp_sq_valid(seed_owner && sponge_sq_valid),
		.sp_sq_ready(seed_sq_ready)
	);
	assign msg_ready = !seed_owner && sponge_msg_ready;
	assign sp_sq_valid = !seed_owner && sponge_sq_valid;
	assign sp_launch = (seed_owner ? seed_start : sp_start_q);
	wire secret_refill_request;
	hqc_sponge_fast u_sponge(
		.secret_refill_request(secret_refill_request),
		.join_start(kg_h_start),
		.secret_seed(seed_dk),
		.public_seed(seed_ek),
		.join_h_we(kg_h_sq_valid),
		.join_h_addr(join_addr),
		.join_h_data(join_data),
		.clk(clk),
		.rst_n(rst_n),
		.start(sp_launch),
		.domain((seed_owner ? seed_domain : active_desc[26-:3])),
		.msg_len_bytes((seed_owner ? seed_msg_len : active_desc[22-:16])),
		.sq_len_bytes((seed_owner ? seed_sq_len : sp_sq_len)),
		.sq_continuous(!seed_owner && sp_sq_continuous),
		.sq_stop(!seed_owner && sp_sq_stop),
		.msg_data((seed_owner ? seed_msg_data : msg_data)),
		.msg_keep((seed_owner ? seed_msg_keep : msg_keep)),
		.msg_valid((seed_owner ? seed_msg_valid : msg_valid)),
		.msg_last((seed_owner ? seed_msg_last : msg_last)),
		.msg_ready(sponge_msg_ready),
		.sq_data(sp_sq_data),
		.sq_valid(sponge_sq_valid),
		.sq_ready((seed_owner ? seed_sq_ready : sp_sq_ready)),
		.busy(sp_busy),
		.done(sp_done)
	);
	reg samp_start_q;
	reg [63:0] samp_rand_data;
	reg samp_rand_valid;
	wire samp_rand_ready;
	reg [3:0] samp_idx_re;
	wire final_idx_valid;
	wire [6:0] final_idx_addr;
	wire [LOGN - 1:0] final_idx_data;
	reg [27:0] samp_idx_raddr_flat;
	wire [(4 * LOGN) - 1:0] samp_idx_rdata_flat;
	wire [3:0] samp_idx_rvalid;
	wire [15:0] samp_rand_bytes_used;
	wire samp_busy;
	wire samp_done;
	localparam [0:0] DENSE_SUPPORT = 1;
	wire [127:0] dense_support_data;
	wire dense_support_valid;
	localparam [0:0] FOLD_DENSE_ERROR = 1;
	wire [127:0] fold_encoded_word;
	wire fold_encoded_valid;
	reg [7:0] dense_issue_q;
	reg [7:0] dense_addr_q;
	wire dense_active = DENSE_SUPPORT && ((((((state_q == 7'd9) || (state_q == 7'd11)) || (state_q == 7'd26)) || (state_q == 7'd28)) || (state_q == 7'd32)) || (state_q == 7'd34));
	wire fold_error = FOLD_DENSE_ERROR && ((state_q == 7'd26) || (state_q == 7'd28));
	function automatic signed [7:0] sv2v_cast_8_signed;
		input reg signed [7:0] inp;
		sv2v_cast_8_signed = inp;
	endfunction
	wire dense_re = dense_active && (dense_issue_q < (fold_error ? 8'd138 : sv2v_cast_8_signed(WORDS)));
	wire direct_r1_read;
	wire [7:0] direct_r1_addr;
	wire dense_last = dense_support_valid && (dense_addr_q == (fold_error ? 8'd137 : sv2v_cast_8_signed(138)));
	always @(posedge clk)
		if (!rst_n || !dense_active)
			dense_issue_q <= 1'sb0;
		else if (dense_re) begin
			dense_addr_q <= dense_issue_q;
			dense_issue_q <= dense_issue_q + 1'b1;
		end
	wire [0:0] sampler_type;
	wire [6:0] sampler_weight;
	assign sampler_type = ((op_mode_q == 2'd1) || ((op_mode_q == 2'd2) && dec_reenc_q) ? 1'd1 : 1'd0);
	assign sampler_weight = (sampler_type == 1'd1 ? OMEGA_R[6:0] : OMEGA[6:0]);
	wire dense_scan = rng_e_phase || rng_r1_phase;
    wire public_r2_owner = (rng_use_replay && rng_r2_phase) || dense_scan;
	reg r2_high_pending_q;
	reg [31:0] r2_high_q;
	wire r2_ready;
	wire r2_busy;
	wire r2_done;
	wire r2_idx_valid;
	wire [6:0] r2_idx_addr;
	wire [6:0] bitmap_idx_addr;
	wire [14:0] r2_idx_data;
	wire [LOGN - 1:0] bitmap_idx_data;
	wire bitmap_ready;
	wire bitmap_busy;
	wire bitmap_done;
	wire bitmap_idx_valid;
	wire [15:0] bitmap_bytes_used;
	wire r2_take_low = ((public_r2_owner && !r2_high_pending_q) && samp_rand_valid) && r2_ready;
	always @(posedge clk)
		if (!rst_n || !public_r2_owner)
			r2_high_pending_q <= 0;
		else if (r2_take_low) begin
			r2_high_pending_q <= 1;
			r2_high_q <= samp_rand_data[63:32];
		end
		else if (r2_high_pending_q && r2_ready)
			r2_high_pending_q <= 0;
	hqc_support2_public_scan #(
		.WEIGHT(OMEGA_R),
		.STREAM_RETIRE(1),
		.SINGLE_PREFETCH(1)
	) u_public_r2(
		.clk(clk),
		.rst_n(rst_n),
		.start(public_r2_owner && samp_start_q),
		.rand_word((r2_high_pending_q ? r2_high_q : samp_rand_data[31:0])),
		.rand_valid(public_r2_owner && (r2_high_pending_q || samp_rand_valid)),
		.rand_ready(r2_ready),
		.busy(r2_busy),
		.done(r2_done),
		.idx_valid(r2_idx_valid),
		.idx_addr(r2_idx_addr),
		.idx_data(r2_idx_data)
	);
	assign samp_rand_ready = (public_r2_owner ? r2_ready && !r2_high_pending_q : bitmap_ready);
	assign samp_busy = (public_r2_owner ? r2_busy : bitmap_busy);
	assign samp_done = (public_r2_owner ? r2_done : bitmap_done);
	function automatic signed [15:0] sv2v_cast_16_signed;
		input reg signed [15:0] inp;
		sv2v_cast_16_signed = inp;
	endfunction
	assign samp_rand_bytes_used = (public_r2_owner ? sv2v_cast_16_signed(4 * OMEGA_R) : bitmap_bytes_used);
	assign final_idx_valid = (public_r2_owner ? r2_idx_valid : bitmap_idx_valid);
	assign final_idx_addr = (public_r2_owner ? r2_idx_addr : bitmap_idx_addr);
	function automatic [LOGN - 1:0] sv2v_cast_0FCEB;
		input reg [LOGN - 1:0] inp;
		sv2v_cast_0FCEB = inp;
	endfunction
	assign final_idx_data = (public_r2_owner ? sv2v_cast_0FCEB(r2_idx_data) : bitmap_idx_data);
	reg [6:0] r2_replay_count_q;
	always @(posedge clk) begin
		if (!rst_n || (public_r2_owner && samp_start_q))
			r2_replay_count_q <= 0;
		else if (r2_take_low)
			r2_replay_count_q <= r2_replay_count_q + 1'b1;
		if (rst_n && r2_done) begin
			if (rng_r2_phase)
				$display("HQC51 PUBLIC R2 HANDOFF: 38 words");
		end
	end
	wire support1_flush_committed;

	hqc_sampler_fast #(
		.N(N),
		.LOGN(LOGN),
		.MAX_W(MAX_SUPPORT_WEIGHT),
		.RANGE_PIPELINE(0),
        .SUPPORT1_ONLY(1),
        .SCAN_WRITES(1),
		.SINGLE_INDEX_SCAN(1)
	) u_sampler(
		.clk(clk),
		.rst_n(rst_n),
		.support1_flush_committed(support1_flush_committed),
        .scan_start(dense_scan && samp_start_q),
        .scan_valid(dense_scan && r2_idx_valid), .scan_index(r2_idx_data),
		.stype(sampler_type),
		.weight(sampler_weight),
		.rand_data(samp_rand_data),
		.rand_last(1'b0),
		.idx_re(samp_idx_re),
		.idx_raddr_flat(samp_idx_raddr_flat),
		.start(!public_r2_owner && samp_start_q),
		.rand_valid(!public_r2_owner && samp_rand_valid),
		.rand_ready(bitmap_ready),
		.final_idx_valid(bitmap_idx_valid),
		.final_idx_addr(bitmap_idx_addr),
		.final_idx_data(bitmap_idx_data),
		.rand_bytes_used(bitmap_bytes_used),
		.busy(bitmap_busy),
		.done(bitmap_done),
		.idx_rdata_flat(samp_idx_rdata_flat),
		.idx_rvalid(samp_idx_rvalid),
		.dense_re(dense_re || direct_r1_read),
		.dense_addr((direct_r1_read ? direct_r1_addr : dense_issue_q)),
		.dense_data(dense_support_data),
		.dense_valid(dense_support_valid)
	);
	reg [63:0] previous_raw_q;
	reg [2:0] y_byte_offset_q;
	reg [15:0] y_rand_bytes_used_q;
	reg [15:0] x_rand_bytes_used_q;
	reg y_tail_replayed_q;
	reg [31:0] support_raw_hi_q;
	reg [31:0] support_aligned_hi_q;
	reg support_replay_word_q;
	reg support_sample_done_q;
	reg [1:0] support_id_q;
	function automatic [63:0] align_random_word;
		input reg [63:0] previous_word;
		input reg [63:0] current_word;
		input reg [2:0] offset;
		case (offset)
			3'd0: align_random_word = current_word;
			3'd1: align_random_word = (previous_word >> 8) | (current_word << 56);
			3'd2: align_random_word = (previous_word >> 16) | (current_word << 48);
			3'd3: align_random_word = (previous_word >> 24) | (current_word << 40);
			3'd4: align_random_word = (previous_word >> 32) | (current_word << 32);
			3'd5: align_random_word = (previous_word >> 40) | (current_word << 24);
			3'd6: align_random_word = (previous_word >> 48) | (current_word << 16);
			default: align_random_word = (previous_word >> 56) | (current_word << 8);
		endcase
	endfunction
	wire [63:0] raw_random_word = (rng_use_replay ? rng_replay_data : sp_sq_data);
	wire raw_random_fire = (rng_use_replay ? (rng_replay_valid && samp_rand_ready) && !(rng_r1_phase && support_replay_word_q) : sp_sq_valid && sp_sq_ready);
	localparam [0:0] S1_LOOKAHEAD = 1'b1;
	wire s1_raw_consume = (samp_rand_valid && samp_rand_ready) && ((state_q == 7'd2) || (state_q == 7'd4));
	wire s1_raw_valid;
	wire s1_raw_ready;
	wire tap_sink_ready = r2_ready && !r2_high_pending_q;
	wire [63:0] s1_raw_word;
	assign secret_refill_request = (state_q == 7'd2) && !s1_raw_valid && samp_rand_ready;
	generate
		if (S1_LOOKAHEAD) begin : g_s1_lookahead
			reg [1:0] rd_q;
			reg [1:0] wr_q;
			reg [2:0] count_q;
			(* ram_style = "distributed" *) reg [63:0] words [0:3];
			wire active = ((state_q == 7'd2) || (state_q == 7'd3)) || (state_q == 7'd4);
			wire push = (active && sp_sq_valid) && sp_sq_ready;
			assign s1_raw_valid = count_q != 0;
			assign s1_raw_ready = count_q < 4;
			assign s1_raw_word = words[rd_q];
			always @(posedge clk)
				if (push)
					words[wr_q] <= sp_sq_data;
			always @(posedge clk or negedge rst_n)
				if (!rst_n) begin
					rd_q <= 1'sb0;
					wr_q <= 1'sb0;
					count_q <= 1'sb0;
				end
				else if (!active) begin
					rd_q <= 1'sb0;
					wr_q <= 1'sb0;
					count_q <= 1'sb0;
				end
				else begin
					if (push)
						wr_q <= wr_q + 1'b1;
					if (s1_raw_consume)
						rd_q <= rd_q + 1'b1;
					case ({push, s1_raw_consume})
						2'b10: count_q <= count_q + 1'b1;
						2'b01: count_q <= count_q - 1'b1;
						default:
							;
					endcase
				end
			always @(posedge clk)
				if (rst_n && active)
					;
		end
		else begin : g_s1_no_lookahead
			assign s1_raw_valid = sp_sq_valid;
			assign s1_raw_word = sp_sq_data;
			assign s1_raw_ready = samp_rand_ready;
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		samp_rand_data = sp_sq_data;
		samp_rand_valid = 1'b0;
		sp_sq_ready = 1'b0;
		case (state_q)
			7'd1, 7'd6, 7'd18, 7'd19, 7'd20, 7'd49, 7'd61: sp_sq_ready = 1'b1;
			7'd2: begin
				samp_rand_data = s1_raw_word;
				samp_rand_valid = s1_raw_valid;
				sp_sq_ready = s1_raw_ready;
			end
			7'd3:
				if (S1_LOOKAHEAD)
					sp_sq_ready = s1_raw_ready;
			7'd4: begin
				// 按 y 的字节偏移拼接前后两个随机字，供采样器读取。
				samp_rand_data = align_random_word(previous_raw_q, s1_raw_word, y_byte_offset_q);
				samp_rand_valid = s1_raw_valid;
				sp_sq_ready = s1_raw_ready;
			end
			7'd21: begin
				samp_rand_data = sp_sq_data;
				samp_rand_valid = !tap_r2 && sp_sq_valid;
				sp_sq_ready = !tap_r2 && samp_rand_ready;
			end
			7'd24, 7'd25: begin
				samp_rand_data = (SUPPORT_HALF_WORD ? {sp_sq_data[31:0], support_raw_hi_q} : sp_sq_data);
				samp_rand_valid = sp_sq_valid;
				sp_sq_ready = samp_rand_ready;
			end
			7'd29, 7'd30:
				if (support_replay_word_q) begin
					samp_rand_data = {support_raw_hi_q, support_aligned_hi_q};
					samp_rand_valid = 1'b1;
				end
				else begin
					samp_rand_data = sp_sq_data;
					samp_rand_valid = sp_sq_valid;
					sp_sq_ready = samp_rand_ready;
				end
			7'd50, 7'd51, 7'd52: begin
				samp_rand_data = sp_sq_data;
				samp_rand_valid = sp_sq_valid;
				sp_sq_ready = samp_rand_ready;
			end
			7'd63: begin
				sp_sq_ready = rng_capture_ready && (!tap_feed || tap_sink_ready);
				samp_rand_valid = (tap_feed && rng_capture_ready) && sp_sq_valid;
			end
			default:
				;
		endcase
		if (rng_replay_enable) begin
			sp_sq_ready = state_q == 7'd20;
			if (!(rng_r1_phase && support_replay_word_q)) begin
				samp_rand_data = (rng_e_phase && SUPPORT_HALF_WORD ? {rng_replay_data[31:0], support_raw_hi_q} : rng_replay_data);
				samp_rand_valid = rng_replay_valid;
			end
		end
		if (dc_hj_codec_q)
			sp_sq_ready = 1'b1;
		if ((tb_stall_y && (state_q == 7'd2)) || (tb_stall_x && (state_q == 7'd4))) begin
			samp_rand_valid = 1'b0;
			sp_sq_ready = 1'b0;
		end
	end
	reg [3:0] y_idx_we;
	reg [27:0] y_idx_waddr;
	reg [(4 * LOGN) - 1:0] y_idx_wdata;
	wire mul_idx_re;
	wire [3:0] mul_idx_group;
	wire [(8 * LOGN) - 1:0] y_idx_rdata;
	wire [7:0] y_idx_rvalid;
	hqc_mul_idx_store8 #(.DATA_W(LOGN)) u_y_idx(
		.clk(clk),
		.rst(!rst_n),
		.wr_valid(y_idx_we),
		.wr_addr(y_idx_waddr),
		.wr_data(y_idx_wdata),
		.rd_en(mul_idx_re),
		.rd_group(mul_idx_group),
		.rd_data(y_idx_rdata),
		.rd_valid(y_idx_rvalid)
	);
	reg [6:0] copy_req_q;
	reg [6:0] copy_rsp_q;
	wire copy_state;
	assign copy_state = ((state_q == 7'd3) || (state_q == 7'd22)) || (state_q == 7'd52);
	localparam [0:0] DIRECT_INDEX = 1;
	wire direct_index_owner = ((((state_q == 7'd2) || (state_q == 7'd51)) || (state_q == 7'd21)) || tap_prefill) || (rng_use_replay && (state_q == 7'd20));
	wire direct_index_issue = direct_index_owner && final_idx_valid;
	reg direct_index_we;
	reg [6:0] direct_index_waddr;
	reg [LOGN - 1:0] direct_index_wdata;
	always @(posedge clk) begin
		direct_index_we <= rst_n && direct_index_issue;
		if (direct_index_issue) begin
			direct_index_waddr <= final_idx_addr;
			direct_index_wdata <= final_idx_data;
		end
	end
	function integer count_direct_seen;
		input [OMEGA_R - 1:0] bits;
		integer i;
		begin
			count_direct_seen = 0;
			for (i = 0; i < OMEGA_R; i = i + 1)
				if (bits[i] === 1'b1)
					count_direct_seen = count_direct_seen + 1;
		end
	endfunction
	reg [OMEGA_R - 1:0] direct_seen_q;
	initial $display("DIRECT INDEX WRITES ACTIVE");
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(posedge clk) begin
		if (!rst_n || samp_start_q)
			direct_seen_q <= 1'sb0;
		else if (direct_index_we)
			direct_seen_q[direct_index_waddr] <= 1'b1;
		if (rst_n && copy_state)
			$display("DIRECT INDEX HANDOFF %0d", count_direct_seen(direct_seen_q) + sv2v_cast_32_signed(direct_index_we));
	end
	function automatic signed [1:0] sv2v_cast_2_signed;
		input reg signed [1:0] inp;
		sv2v_cast_2_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] lane;
			for (lane = 0; lane < 4; lane = lane + 1)
				begin
					y_idx_we[lane] = direct_index_we && (direct_index_waddr[1:0] == sv2v_cast_2_signed(lane));
					y_idx_waddr[(3 - lane) * 7+:7] = direct_index_waddr;
					y_idx_wdata[(3 - lane) * LOGN+:LOGN] = direct_index_wdata;
				end
		end
	end
	reg codec_start_q;
	reg codec_input_pending_q;
	reg codec_done_q;
	reg [7:0] codec_addr_q;
	reg [127:0] dec_codec_word_q;
	reg [7:0] dec_codec_read_addr_q;
	reg [7:0] dec_codec_word_addr_q;
	reg dec_codec_read_pending_q;
	reg dec_codec_input_pending_q;
	wire codec_in_ready;
	wire codec_out_valid;
	wire codec_out_last;
	reg codec_out_ready;
	wire [127:0] codec_out_word;
	wire [15:0] codec_out_keep;
	wire codec_busy;
	wire codec_done;
	localparam [0:0] RESIDUAL_QUEUE = 1;
	wire [127:0] dec_codec_payload;
	wire dec_codec_payload_valid;
	wire dec_codec_payload_last;
	wire dec_codec_can_issue;
	hqc_codec_hybrid_kem #(.HQC51(1)) u_codec(
		.clk(clk),
		.rst_n(rst_n),
		.start(codec_start_q),
		.decode((state_q == 7'd59) || (state_q == 7'd60)),
		.in_word(((state_q == 7'd59) || (state_q == 7'd60) ? dec_codec_payload : enc_m_q)),
		.in_keep(16'hffff),
		.in_valid(((state_q == 7'd59) || (state_q == 7'd60) ? dec_codec_payload_valid : codec_input_pending_q)),
		.in_last(((state_q == 7'd59) || (state_q == 7'd60) ? dec_codec_payload_last : 1'b1)),
		.in_ready(codec_in_ready),
		.out_word(codec_out_word),
		.out_keep(codec_out_keep),
		.out_valid(codec_out_valid),
		.out_last(codec_out_last),
		.out_ready(codec_out_ready),
		.uncorrectable(),
		.busy(codec_busy),
		.done(codec_done)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		// 按当前阶段决定能否接收编解码输出，避免与随机数缓冲区的访存冲突。
		codec_out_ready = 1'b0;
		case (state_q)
			7'd21: codec_out_ready = !rng_mem_re;
			7'd22, 7'd23: codec_out_ready = 1'b1;
			7'd63: codec_out_ready = !rng_mem_we;
			7'd20: codec_out_ready = (rng_use_replay && rng_scalar_ready) && !rng_mem_re;
			7'd59, 7'd60: codec_out_ready = 1'b1;
			default:
				;
		endcase
	end
	reg [2:0] mem_owner;
	reg [2:0] mem_seq_slot;
	reg [2:0] mem_result_slot;
	reg [2:0] mem_mul_slot;
	reg [7:0] mem_seq_addr;
	reg [7:0] mem_result_addr;
	reg mem_seq_we;
	reg mem_seq_re;
	reg mem_result_re;
	reg mem_mul_prepare;
	wire mem_mul_ready;
	wire [127:0] mem_seq_wdata;
	reg [127:0] mem_seq_wdata_legacy;
	wire [127:0] mem_seq_rdata;
	wire [127:0] mem_result_rdata;
	reg [12:0] mem_seq_write_source;
	wire mem_seq_rvalid;
	wire mem_result_rvalid;
	reg [2:0] mem_compare_slot;
	reg [7:0] mem_compare_addr;
	reg mem_compare_re;
	wire mem_compare_rvalid;
	wire [127:0] mem_compare_rdata;
	localparam [0:0] PACK_RESULTS = 1;
	localparam [0:0] DIRECT_RESIDUAL = 1;
	wire codec_mem_re = (dc_hj_codec_q ? mem_compare_re : mem_seq_re);
	initial if (EARLY_REJECT_HASH && ((!COPY_MUL_OVERLAP || !DIRECT_RESIDUAL) || HASH_MUL_OVERLAP))
		$error("Early rejection hash requires the v5.1 direct residual copy-overlap schedule");
	wire codec_mem_rvalid = (dc_hj_codec_q ? mem_compare_rvalid : mem_seq_rvalid);
	wire [127:0] codec_mem_rdata = (dc_hj_codec_q ? mem_compare_rdata : mem_seq_rdata);
	wire [7:0] mem_mul_re;
	wire [7:0] mem_mul_rvalid;
	wire [47:0] mem_mul_row;
	wire [1023:0] mem_mul_rdata;
	wire mem_owner_conflict;
	wire [6:0] mem_slot_loaded;
	always @(*) begin
		if (_sv2v_0)
			;
		hh_occupancy_after = ({2'b00, hh_buf_valid_q} + {2'b00, hh_next_valid_q}) + {2'b00, mem_seq_rvalid};
	end
	generate
		if (1) begin : g_hash_credits
			wire active = ((hash_state == 7'd18) || (hash_state == 7'd49)) || (hash_state == 7'd61);
			(* ram_style = "distributed" *) reg [127:0] queue_mem [0:3];
			reg [1:0] rd_q;
			reg [1:0] wr_q;
			reg [2:0] used_q;
			reg [2:0] reserved_q;
			assign hh_can_issue = (reserved_q < 4) || hh_word_pop;
			assign hh_head = queue_mem[rd_q];
			assign hh_head_valid = used_q != 0;
			always @(posedge clk)
				if ((rst_n && active) && mem_seq_rvalid)
					queue_mem[wr_q] <= mem_seq_rdata;
			always @(posedge clk)
				if (!rst_n || !active) begin
					rd_q <= 1'sb0;
					wr_q <= 1'sb0;
					used_q <= 1'sb0;
					reserved_q <= 1'sb0;
				end
				else begin
					if (mem_seq_rvalid)
						wr_q <= wr_q + 1'b1;
					if (hh_word_pop)
						rd_q <= rd_q + 1'b1;
					case ({mem_seq_rvalid, hh_word_pop})
						2'b10: used_q <= used_q + 1'b1;
						2'b01: used_q <= used_q - 1'b1;
						default:
							;
					endcase
					case ({mem_seq_re, hh_word_pop})
						2'b10: reserved_q <= reserved_q + 1'b1;
						2'b01: reserved_q <= reserved_q - 1'b1;
						default:
							;
					endcase
				end
		end
	endgenerate
	assign rng_mem_we = 0;
    assign rng_mem_re = 0;
    assign rng_mem_addr = 0;
    assign rng_mem_wdata = 0;
    hqc_rand_replay_local #(
		.RAW_WORDS(SUPPORT_RAW_WORDS),
		.BYPASS_WORDS(R2_CAPTURE_WORDS)
	) u_rng_replay(
		.clk(clk),
		.rst_n(rst_n),
		.capture_start(rng_capture_q),
		.capture_data(sp_sq_data),
		.bypass_prefix(tap_r2),
		.capture_valid(((state_q == 7'd63) && sp_sq_valid) && (!tap_feed || tap_sink_ready)),
		.capture_ready(rng_capture_ready),
		.capture_done(rng_capture_done),
		.replay_enable(rng_replay_enable),
		.replay_data(rng_replay_data),
		.replay_valid(rng_replay_valid),
		.replay_ready(samp_rand_ready && !(rng_r1_phase && support_replay_word_q))
	);
	hqc_kem_mem128 #(.IMMUTABLE_V_DUAL_READ(DIRECT_RESIDUAL)) u_mem(
		.clk(clk),
		.rst(!rst_n || !vectors_ready),
		.owner(mem_owner),
		.seq_slot(mem_seq_slot),
		.seq_addr(mem_seq_addr),
		.seq_we(mem_seq_we),
		.seq_re(mem_seq_re),
		.seq_wdata(mem_seq_wdata),
		.seq_rdata(mem_seq_rdata),
		.seq_rvalid(mem_seq_rvalid),
		.result_slot(mem_result_slot),
		.result_addr(mem_result_addr),
		.result_re(!PACK_RESULTS && mem_result_re),
		.result_rdata(mem_result_rdata),
		.result_rvalid(mem_result_rvalid),
		.compare_slot(mem_compare_slot),
		.compare_addr(mem_compare_addr),
		.compare_re(mem_compare_re),
		.compare_rdata(mem_compare_rdata),
		.compare_rvalid(mem_compare_rvalid),
		.mul_slot(mem_mul_slot),
		.mul_prepare(mem_mul_prepare),
		.mul_ready(mem_mul_ready),
		.mul_bank_re(mem_mul_re),
		.mul_bank_row(mem_mul_row),
		.mul_bank_rdata(mem_mul_rdata),
		.mul_bank_rvalid(mem_mul_rvalid),
		.owner_conflict(mem_owner_conflict),
		.slot_loaded(mem_slot_loaded),
		.key_stream_valid(key_valid),
		.key_stream_ready(),
		.ct_stream_valid(ct_valid),
		.ct_stream_ready()
	);
	reg mul_start_q;
	wire mul_busy;
	wire mul_done;
	wire mul_result_we;
	wire [7:0] mul_result_waddr;
	wire [127:0] mul_result_wdata;
	wire mul_preview_valid;
	wire [7:0] mul_preview_addr;
	reg u_stream_seen_q;
	reg enc_mul_phase_q;
	wire kg_stream_run = state_q == 7'd13;
	initial if ((((!DENSE_SUPPORT || !PACK_RESULTS) || !FO_PIPELINE) || !FOLD_DENSE_ERROR) || 1'd0)
		$error("FO retirement requires packed output, folded errors, pipelined FO and C3 reads");
	wire fo_u_stream = (((op_mode_q == 2'd2) && dec_reenc_q) && (state_q == 7'd36)) && !enc_mul_phase_q;
	wire fo_r1_save = (((op_mode_q == 2'd2) && dec_reenc_q) && (state_q == 7'd34)) && dense_support_valid;
	wire fo_v_retire = (((op_mode_q == 2'd2) && dec_reenc_q) && (state_q == 7'd36)) && enc_mul_phase_q;
	wire [127:0] fo_host_word;
	wire fo_host_valid;
	wire fo_v_issue = (fo_v_retire && mul_preview_valid) && (mul_preview_addr < 8'd138);
	wire direct_r1 = (EARLY_R2_MUL && (op_mode_q == 2'd2)) && dec_reenc_q;
	localparam [0:0] DIRECT_X = 1'b1;
	reg x_direct_q;
	reg kg_preview_seen_q;
	reg kg_preview_one_q;
	reg kg_preview_two_q;
	wire kg_preview_first = (kg_early_mul_q && mul_preview_valid) && (mul_preview_addr == 0);
	wire x_preview_prefix = (((DIRECT_X && kg_early_mul_q) && (state_q == 7'd4)) && mul_preview_valid) && (kg_preview_first || kg_preview_one_q);
	wire x_flush_arm = (((DIRECT_X && kg_early_mul_q) && (state_q == 7'd4)) && support1_flush_committed) && kg_preview_two_q;
	assign x_direct_arm = ((DIRECT_X && kg_early_mul_q) && (state_q == 7'd4)) && (x_flush_arm || (samp_done && (((!kg_preview_seen_q || kg_preview_one_q) || kg_preview_two_q) || x_direct_q)));
	wire kg_x_stream = x_direct_arm || ((DIRECT_X && x_direct_q) && kg_stream_run);
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			kg_preview_seen_q <= 1'b0;
			kg_preview_one_q <= 1'b0;
			kg_preview_two_q <= 1'b0;
		end
		else begin
			kg_preview_one_q <= DIRECT_X && kg_preview_first;
			kg_preview_two_q <= kg_preview_one_q;
			if (state_q == 7'd0)
				kg_preview_seen_q <= 1'b0;
			else if (kg_preview_first)
				kg_preview_seen_q <= 1'b1;
		end
	wire u_stream_run = ((rng_normal || fo_u_stream) && (state_q == 7'd36)) && !enc_mul_phase_q;
	wire pk_stream_run = ((kg_stream_run || kg_x_stream) || u_stream_run) && !product_valid_q;
	wire pk_stream_issue = (pk_stream_run && mul_preview_valid) && ((u_stream_seen_q || (mul_preview_addr == 0)) || (x_direct_arm && (kg_preview_one_q || kg_preview_two_q)));
	reg xor_result_re;
	reg xor_result_re_q;
	wire product_seq_we;
	reg [7:0] xor_result_addr;
	reg [7:0] xor_result_addr_q;
	wire [7:0] product_seq_waddr;
	wire product_read_en;
	wire [7:0] product_read_addr;
	generate
		if (1) begin : g_product_read_delay
			reg [1:0] re_q;
			reg [7:0] addr0_q;
			reg [7:0] addr1_q;
			always @(posedge clk) begin
				if (!rst_n)
					re_q <= 1'sb0;
				else
					re_q <= {re_q[0], xor_result_re_q};
				addr0_q <= xor_result_addr_q;
				addr1_q <= addr0_q;
			end
			assign product_read_en = re_q[1];
			assign product_read_addr = addr1_q;
		end
	endgenerate
	wire [127:0] product_seq_wdata;
	wire [127:0] result_ram_rdata;
	wire result_ram_rvalid;
	wire pk_operand_valid = (kg_x_stream ? fo_host_valid : mem_seq_rvalid);
	wire pk_stream_write = ((pk_stream_run && u_stream_seen_q) && result_ram_rvalid) && pk_operand_valid;
	wire fo_v_fire = ((fo_v_retire && fo_host_valid) && result_ram_rvalid) && mem_seq_rvalid;
	generate
		if (RESIDUAL_QUEUE) begin : g_residual_queue
			wire active = state_q == 7'd60;
			wire push = (active && codec_mem_rvalid) && result_ram_rvalid;
			wire pop = (active && dec_codec_payload_valid) && codec_in_ready;
			(* ram_style = "distributed" *) reg [127:0] data_mem [0:3];
			reg [1:0] rd_q;
			reg [1:0] wr_q;
			reg [2:0] used_q;
			reg [2:0] reserved_q;
			reg [7:0] consumed_q;
			assign dec_codec_payload = data_mem[rd_q];
			assign dec_codec_payload_valid = active && (used_q != 0);
			assign dec_codec_payload_last = consumed_q == 8'd137;
			assign dec_codec_can_issue = (reserved_q < 4) || pop;
			always @(posedge clk)
				if (rst_n && push)
					data_mem[wr_q] <= codec_mem_rdata ^ result_ram_rdata;
			always @(posedge clk)
				if (!rst_n || !active) begin
					rd_q <= 1'sb0;
					wr_q <= 1'sb0;
					used_q <= 1'sb0;
					reserved_q <= 1'sb0;
					consumed_q <= 1'sb0;
				end
				else begin
					if (push)
						wr_q <= wr_q + 1'b1;
					if (pop) begin
						rd_q <= rd_q + 1'b1;
						consumed_q <= consumed_q + 1'b1;
					end
					case ({push, pop})
						2'b10: used_q <= used_q + 1'b1;
						2'b01: used_q <= used_q - 1'b1;
						default:
							;
					endcase
					case ({codec_mem_re, pop})
						2'b10: reserved_q <= reserved_q + 1'b1;
						2'b01: reserved_q <= reserved_q - 1'b1;
						default:
							;
					endcase
					if (codec_done)
						;
				end
		end
		else begin : g_residual_legacy
			assign dec_codec_payload = dec_codec_word_q;
			assign dec_codec_payload_valid = dec_codec_input_pending_q;
			assign dec_codec_payload_last = dec_codec_word_addr_q == 8'd137;
			assign dec_codec_can_issue = !dec_codec_input_pending_q && !dec_codec_read_pending_q;
		end
	endgenerate
	initial if (HASH_MUL_OVERLAP)
		$error("Direct residual requires HJ/codec overlap");
	localparam [0:0] RESIDENT_PRODUCT = 1;
	hqc_mul_fir_word #(.W(256),
		.N(N),
		.B(128),
		.WORDS(WORDS),
		.LOGN(LOGN),
		.MAX_W(MAX_SUPPORT_WEIGHT),
		.BANKS(8),
		.READ_AHEAD(VECTOR_READ_AHEAD),
		.RESIDENT_PRODUCT(RESIDENT_PRODUCT),
		.STREAM_RESULT_PORT(1'b1),
		.WINDOW_MODE(1)
	) u_mul(
		.clk(clk),
		.rst_n(rst_n),
		.start(mul_start_q),
		.consumer_ready(!sampler_type || state_q == 7'd36),
		.weight(sampler_weight),
		.idx_re(mul_idx_re),
		.idx_group(mul_idx_group),
		.idx_rdata(y_idx_rdata),
		.idx_rvalid(y_idx_rvalid),
		.src_re(mem_mul_re),
		.src_row(mem_mul_row),
		.src_rdata(mem_mul_rdata),
		.src_rvalid(mem_mul_rvalid),
		.result_we(mul_result_we),
		.result_waddr(mul_result_waddr),
		.result_wdata(mul_result_wdata),
		.result_preview_valid(mul_preview_valid),
		.result_preview_addr(mul_preview_addr),
		.stream_result(pk_stream_run || fo_v_retire),
		.product_re(product_read_en),
		.product_raddr(product_read_addr),
		.product_we(product_seq_we),
		.product_waddr(product_seq_waddr),
		.product_wdata(product_seq_wdata),
		.product_rdata(result_ram_rdata),
		.product_rvalid(result_ram_rvalid),
		.busy(mul_busy),
		.done(mul_done)
	);
	assign fo_compare_fire = (((fo_u_stream && pk_stream_write) && fo_host_valid) || fo_v_fire) || (((((((state_q == 7'd39) || (state_q == 7'd47)) && (op_mode_q == 2'd2)) && dec_reenc_q) && mem_seq_rvalid) && result_ram_rvalid) && mem_compare_rvalid);
	wire fo_retire_active = fo_u_stream || fo_v_retire;
	wire [127:0] fo_compare_word = (fo_retire_active ? mem_seq_rdata : mem_compare_rdata);
	wire [127:0] xor_word = (fo_retire_active || kg_x_stream ? fo_host_word : mem_seq_rdata) ^ result_ram_rdata;
	generate
		if (FO_PIPELINE) begin : g_fo_pipeline
			reg pending_q;
			reg [7:0] bad_q;
			assign fo_pending_q = pending_q;
			assign fo_bad_q = bad_q;
			always @(posedge clk or negedge rst_n)
				if (!rst_n)
					pending_q <= 1'b0;
				else
					pending_q <= fo_compare_fire;
			genvar _gv_chunk_1;
			for (_gv_chunk_1 = 0; _gv_chunk_1 < 8; _gv_chunk_1 = _gv_chunk_1 + 1) begin : g_chunk
				localparam chunk = _gv_chunk_1;
				always @(posedge clk)
					if (fo_compare_fire)
						bad_q[chunk] <= |(xor_word[16 * chunk+:16] ^ fo_compare_word[16 * chunk+:16]);
			end
		end
		else begin : g_fo_direct
			assign fo_pending_q = 1'b0;
			assign fo_bad_q = 1'sb0;
		end
	endgenerate
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			xor_result_re_q <= 1'b0;
			xor_result_addr_q <= 1'sb0;
		end
		else begin
			xor_result_re_q <= xor_result_re;
			if (xor_result_re)
				xor_result_addr_q <= xor_result_addr;
		end
	reg [8:0] hi_lane_q;
	reg [7:0] clear_addr_q;
	reg [6:0] scatter_index_q;
	reg [LOGN - 1:0] scatter_value_q;
	reg [127:0] scatter_mask;
	reg [7:0] xor_addr_q;
	reg [7:0] xor_issue_addr_q;
	wire fo_v_stream = (op_mode_q == 2'd2) && dec_reenc_q;
	wire fo_v_read = (fo_v_stream && (xor_issue_addr_q < 8'd138)) && ((state_q == 7'd46) || (state_q == 7'd47));
	wire vector_aux_pass = VECTOR_PIPELINE && ((!DIRECT_RESIDUAL && ((state_q == 7'd57) || (state_q == 7'd58))) || (((state_q == 7'd46) || (state_q == 7'd47)) && (op_mode_q == 2'd1)));
	wire vector_read_valid = (vector_aux_pass ? mem_compare_rvalid : mem_seq_rvalid);
	wire [127:0] vector_read_data = (vector_aux_pass ? mem_compare_rdata : mem_seq_rdata);
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			xor_issue_addr_q <= 1'sb0;
		else if ((((state_q == 7'd14) || (state_q == 7'd37)) || (state_q == 7'd42)) || (VECTOR_PIPELINE && ((state_q == 7'd45) || (state_q == 7'd56))))
			xor_issue_addr_q <= 1'sb0;
		else if (((((((state_q == 7'd15) || (state_q == 7'd16)) || (state_q == 7'd38)) || (state_q == 7'd39)) || (state_q == 7'd43)) || (state_q == 7'd44)) && mem_seq_re)
			xor_issue_addr_q <= xor_issue_addr_q + 1'b1;
		else if ((vector_aux_pass && mem_compare_re) || fo_v_read)
			xor_issue_addr_q <= xor_issue_addr_q + 1'b1;
	always @(*) begin
		if (_sv2v_0)
			;
		scatter_mask = 1'sb0;
		scatter_mask[scatter_value_q[6:0]] = 1'b1;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		samp_idx_re = 1'sb0;
		samp_idx_raddr_flat = 1'sb0;
		if ((!DIRECT_INDEX && copy_state) && (copy_req_q < (sampler_type == 1'd1 ? OMEGA_R : OMEGA))) begin : sv2v_autoblock_2
			reg signed [31:0] lane;
			for (lane = 0; lane < 4; lane = lane + 1)
				if ((copy_req_q + lane) < (sampler_type == 1'd1 ? OMEGA_R : OMEGA)) begin
					samp_idx_re[lane] = 1'b1;
					samp_idx_raddr_flat[lane * 7+:7] = copy_req_q + lane;
				end
		end
		else if (!DENSE_SUPPORT && (((state_q == 7'd9) || (state_q == 7'd26)) || (state_q == 7'd32))) begin
			samp_idx_re[0] = 1'b1;
			samp_idx_raddr_flat[6:0] = scatter_index_q;
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		mem_owner = 3'd2;
		if ((state_q == 7'd0) || (state_q == 7'd17))
			mem_owner = (ct_fire || key_fire ? 3'd1 : 3'd5);
		else if (((((state_q == 7'd6) || (state_q == 7'd18)) || (state_q == 7'd20)) || (state_q == 7'd49)) || (state_q == 7'd61))
			mem_owner = 3'd4;
		else if (((state_q == 7'd13) || (state_q == 7'd36)) || (state_q == 7'd55))
			mem_owner = 3'd3;
		if ((!HASH_MUL_OVERLAP && (state_q == 7'd49)) && !product_valid_q)
			mem_owner = 3'd6;
		if ((((enc_early_mul_q || kg_early_mul_q) && !product_valid_q) && (state_q != 7'd36)) && (state_q != 7'd13))
			mem_owner = 3'd7;
		if (dc_hj_codec_q)
			mem_owner = (state_q == 7'd55 ? 3'd6 : 3'd4);
		if (pk_stream_run || fo_v_retire)
			mem_owner = 3'd7;
		if (COPY_MUL_OVERLAP && rebuild_copy)
			mem_owner = 3'd7;
		mem_seq_slot = 3'd0;
		mem_seq_addr = 1'sb0;
		mem_seq_we = 1'b0;
		mem_seq_re = 1'b0;
		mem_seq_wdata_legacy = 1'sb0;
		mem_seq_write_source = 1'sb0;
		mem_result_slot = 3'd6;
		mem_result_addr = rd_addr[8:1];
		mem_result_re = (((host_read_idle && (rd_vec == 2'd2)) && !ct_fire) && !key_fire) && !start_accept;
		mem_mul_slot = (((op_mode_q == 2'd2) && !rebuild_q) && !dec_reenc_q ? 3'd2 : (enc_mul_phase_q ? 3'd4 : 3'd0));
		mem_mul_prepare = 1'b0;
		if (ct_fire) begin
			if ((ct_count_q < 10'd276) && ct_count_q[0]) begin
				mem_seq_slot = 3'd2;
				mem_seq_addr = ct_count_q[8:1];
				mem_seq_we = 1'b1;
				mem_seq_wdata_legacy = {ct_data, ct_low_q};
				mem_seq_write_source[0] = 1'b1;
			end
			else if (ct_count_q == 10'd276) begin
				mem_seq_slot = 3'd2;
				mem_seq_addr = 8'd138;
				mem_seq_we = 1'b1;
				mem_seq_wdata_legacy = {120'd0, ct_data[7:0]};
				mem_seq_write_source[1] = 1'b1;
			end
			else if (((ct_count_q >= 10'd278) && (ct_count_q <= 10'd552)) && !ct_count_q[0]) begin
				mem_seq_slot = 3'd3;
				mem_seq_addr = (ct_count_q - 10'd278) >> 1;
				mem_seq_we = 1'b1;
				mem_seq_wdata_legacy = {ct_data[7:0], ct_carry_q, ct_v_low_q};
				mem_seq_write_source[2] = 1'b1;
			end
		end
		else if (key_fire) begin
			if (key_count_q[0]) begin
				mem_seq_slot = 3'd4;
				mem_seq_addr = key_count_q[8:1];
				mem_seq_we = 1'b1;
				mem_seq_wdata_legacy = {key_data, key_low_q};
				mem_seq_write_source[3] = 1'b1;
			end
			else if (key_count_q == 9'd276) begin
				mem_seq_slot = 3'd4;
				mem_seq_addr = 8'd138;
				mem_seq_we = 1'b1;
				mem_seq_wdata_legacy = {120'd0, key_data[7:0]};
				mem_seq_write_source[4] = 1'b1;
			end
		end
		else if (rebuild_valid) begin
			mem_seq_slot = 3'd4;
			mem_seq_addr = rebuild_rsp_q;
			mem_seq_we = 1'b1;
			mem_seq_wdata_legacy = rebuild_word;
			mem_seq_write_source[12] = 1'b1;
		end
		else if (kg_h_word_fire) begin
			mem_seq_slot = 3'd0;
			if (hash_lane_q[0] || kg_h_sq_two) begin
				mem_seq_we = 1'b1;
				mem_seq_addr = hash_lane_q[8:1];
				mem_seq_wdata_legacy = kg_h_pair;
				mem_seq_write_source[5] = 1'b1;
			end
			else if (hash_lane_q == 9'd276) begin
				mem_seq_we = 1'b1;
				mem_seq_addr = 8'd138;
				mem_seq_wdata_legacy = {123'd0, kg_h_word[4:0]};
				mem_seq_write_source[6] = 1'b1;
				mem_mul_prepare = 1'b1;
			end
		end
		else if (rng_mem_we || rng_mem_re) begin
			mem_seq_slot = 3'd5;
			mem_seq_addr = {2'd0, rng_mem_addr};
			mem_seq_we = rng_mem_we;
			mem_seq_re = rng_mem_re;
			mem_seq_wdata_legacy = rng_mem_wdata;
			mem_seq_write_source[7] = 1'b1;
		end
		else if (dense_active && dense_support_valid) begin
			mem_seq_slot = (fold_error ? 3'd6 : (state_q == 7'd28 ? 3'd5 : 3'd1));
			mem_seq_addr = dense_addr_q;
			mem_seq_we = 1'b1;
			mem_seq_wdata_legacy = (fold_error ? dense_support_data ^ fold_encoded_word : dense_support_data);
			mem_seq_write_source[8] = 1'b1;
		end
		else if (!DENSE_SUPPORT && (state_q == 7'd7)) begin
			mem_seq_slot = 3'd1;
			mem_seq_addr = clear_addr_q;
			mem_seq_we = 1'b1;
		end
		else if ((state_q == 7'd10) && samp_idx_rvalid[0]) begin
			mem_seq_slot = 3'd1;
			mem_seq_addr = samp_idx_rdata_flat[LOGN - 1:7];
			mem_seq_re = 1'b1;
		end
		else if ((!DENSE_SUPPORT && (state_q == 7'd11)) && mem_seq_rvalid) begin
			mem_seq_slot = 3'd1;
			mem_seq_addr = scatter_value_q[LOGN - 1:7];
			mem_seq_we = 1'b1;
			mem_seq_wdata_legacy = mem_seq_rdata | scatter_mask;
			mem_seq_write_source[9] = 1'b1;
		end
		else if ((state_q == 7'd15) || ((state_q == 7'd16) && (xor_issue_addr_q < WORDS))) begin
			mem_seq_slot = 3'd1;
			mem_seq_addr = xor_issue_addr_q;
			mem_seq_re = 1'b1;
		end
		else if (((((hash_state == 7'd18) || (hash_state == 7'd49)) || (hash_state == 7'd61)) && (hh_issue_count_q < (hash_state == 7'd61 ? 9'd276 : 9'd138))) && hh_can_issue) begin
			if ((hash_state == 7'd61) && (hh_issue_count_q >= 9'd138)) begin
				mem_seq_slot = 3'd3;
				mem_seq_addr = hh_issue_count_q - 9'd138;
			end
			else begin
				mem_seq_slot = (hash_state == 7'd61 ? 3'd2 : 3'd4);
				mem_seq_addr = hh_issue_count_q[7:0];
			end
			mem_seq_re = 1'b1;
		end
		else if ((retain_rebuilt_h && (state_q == 7'd63)) && (EARLY_R2_MUL ? rng_capture_q : rng_capture_done)) begin
			mem_mul_slot = 3'd0;
			mem_mul_prepare = 1'b1;
		end
		else if (state_q == 7'd50) begin
			mem_mul_slot = 3'd2;
			mem_mul_prepare = 1'b1;
		end
		else if (((((state_q == 7'd20) || dec_h_run_q) && sp_sq_valid) && sp_sq_ready) && (!rng_use_replay || rng_h_write)) begin
			mem_seq_slot = 3'd0;
			if (hash_lane_q[0]) begin
				mem_seq_we = 1'b1;
				mem_seq_addr = hash_lane_q[8:1];
				mem_seq_wdata_legacy = {sp_sq_data, hash_low_q};
				mem_seq_write_source[5] = 1'b1;
			end
			else if (hash_lane_q == 9'd276) begin
				mem_seq_we = 1'b1;
				mem_seq_addr = 8'd138;
				mem_seq_wdata_legacy = {123'd0, sp_sq_data[4:0]};
				mem_seq_write_source[6] = 1'b1;
				mem_mul_prepare = 1'b1;
			end
		end
		else if ((((((((state_q == 7'd21) || (state_q == 7'd22)) || (state_q == 7'd23)) || (state_q == 7'd63)) || (rng_use_replay && (state_q == 7'd20))) && codec_out_valid) && codec_out_ready) && (codec_out_keep == 16'hffff)) begin
			mem_seq_slot = 3'd6;
			mem_seq_addr = codec_addr_q;
			mem_seq_we = 1'b1;
			mem_seq_wdata_legacy = codec_out_word;
			mem_seq_write_source[10] = 1'b1;
		end
		else if (!DENSE_SUPPORT && ((state_q == 7'd24) || (state_q == 7'd29))) begin
			mem_seq_slot = (state_q == 7'd24 ? 3'd5 : 3'd1);
			mem_seq_addr = clear_addr_q;
			mem_seq_we = 1'b1;
		end
		else if (((state_q == 7'd27) || (state_q == 7'd33)) && samp_idx_rvalid[0]) begin
			mem_seq_slot = (state_q == 7'd27 ? 3'd5 : 3'd1);
			mem_seq_addr = samp_idx_rdata_flat[LOGN - 1:7];
			mem_seq_re = 1'b1;
		end
		else if ((!DENSE_SUPPORT && ((state_q == 7'd28) || (state_q == 7'd34))) && mem_seq_rvalid) begin
			mem_seq_slot = (state_q == 7'd28 ? 3'd5 : 3'd1);
			mem_seq_addr = scatter_value_q[LOGN - 1:7];
			mem_seq_we = 1'b1;
			mem_seq_wdata_legacy = mem_seq_rdata | scatter_mask;
			mem_seq_write_source[9] = 1'b1;
		end
		else if ((pk_stream_issue && !kg_x_stream) || fo_v_issue) begin
			mem_seq_slot = (fo_v_issue ? 3'd3 : (fo_u_stream ? 3'd2 : 3'd1));
			mem_seq_addr = mul_preview_addr;
			mem_seq_re = 1'b1;
		end
		else if ((state_q == 7'd38) || ((state_q == 7'd39) && (xor_issue_addr_q < WORDS))) begin
			mem_seq_slot = 3'd1;
			mem_seq_addr = xor_issue_addr_q;
			mem_seq_re = 1'b1;
		end
		else if (state_q == 7'd40) begin
			mem_mul_slot = 3'd4;
			mem_mul_prepare = 1'b1;
		end
		else if ((state_q == 7'd43) || ((state_q == 7'd44) && (xor_issue_addr_q < WORDS))) begin
			mem_seq_slot = 3'd5;
			mem_seq_addr = xor_issue_addr_q;
			mem_seq_re = 1'b1;
		end
		else if (fo_v_read || ((state_q == 7'd46) && !vector_aux_pass)) begin
			mem_seq_slot = 3'd6;
			mem_seq_addr = (fo_v_stream ? xor_issue_addr_q : xor_addr_q);
			mem_seq_re = 1'b1;
		end
		else if (((!fo_v_stream && (state_q == 7'd47)) && vector_read_valid) && result_ram_rvalid) begin
			mem_seq_slot = 3'd6;
			mem_seq_addr = xor_addr_q;
			mem_seq_we = 1'b1;
			mem_seq_wdata_legacy = vector_read_data ^ result_ram_rdata;
			mem_seq_write_source[11] = 1'b1;
		end
		else if ((state_q == 7'd57) && !vector_aux_pass) begin
			mem_seq_slot = 3'd3;
			mem_seq_addr = xor_addr_q;
			mem_seq_re = 1'b1;
		end
		else if (((state_q == 7'd58) && vector_read_valid) && result_ram_rvalid) begin
			mem_seq_slot = 3'd6;
			mem_seq_addr = xor_addr_q;
			mem_seq_we = 1'b1;
			mem_seq_wdata_legacy = vector_read_data ^ result_ram_rdata;
			mem_seq_write_source[11] = 1'b1;
		end
		else if ((((state_q == 7'd60) && !dc_hj_codec_q) && dec_codec_can_issue) && (dec_codec_read_addr_q < 8'd138)) begin
			mem_seq_slot = 3'd6;
			mem_seq_addr = dec_codec_read_addr_q;
			mem_seq_re = 1'b1;
		end
	end
	assign mem_seq_wdata = (((((((((((({128 {mem_seq_write_source[0]}} & {ct_data, ct_low_q}) | ({128 {mem_seq_write_source[1]}} & {120'd0, ct_data[7:0]})) | ({128 {mem_seq_write_source[2]}} & {ct_data[7:0], ct_carry_q, ct_v_low_q})) | ({128 {mem_seq_write_source[3]}} & {key_data, key_low_q})) | ({128 {mem_seq_write_source[4]}} & {120'd0, key_data[7:0]})) | ({128 {mem_seq_write_source[5]}} & kg_h_pair)) | ({128 {mem_seq_write_source[6]}} & {123'd0, kg_h_word[4:0]})) | ({128 {mem_seq_write_source[7]}} & rng_mem_wdata)) | ({128 {mem_seq_write_source[8]}} & (fold_error ? dense_support_data ^ fold_encoded_word : dense_support_data))) | ({128 {mem_seq_write_source[9]}} & (mem_seq_rdata | scatter_mask))) | ({128 {mem_seq_write_source[10]}} & codec_out_word)) | ({128 {mem_seq_write_source[11]}} & (vector_read_data ^ result_ram_rdata))) | ({128 {mem_seq_write_source[12]}} & rebuild_word);
	always @(posedge clk)
		if (rst_n && mem_seq_we)
			;
	always @(*) begin
		if (_sv2v_0)
			;
		mem_compare_slot = 3'd2;
		mem_compare_addr = xor_addr_q;
		mem_compare_re = 1'b0;
		if (((dc_hj_codec_q && (state_q == 7'd60)) && dec_codec_can_issue) && (dec_codec_read_addr_q < 8'd138)) begin
			mem_compare_slot = (DIRECT_RESIDUAL ? 3'd3 : 3'd6);
			mem_compare_addr = dec_codec_read_addr_q;
			mem_compare_re = 1'b1;
		end
		if (vector_aux_pass && (xor_issue_addr_q < 8'd138)) begin
			mem_compare_slot = (op_mode_q == 2'd1 ? 3'd6 : 3'd3);
			mem_compare_addr = xor_issue_addr_q;
			mem_compare_re = 1'b1;
		end
		if ((op_mode_q == 2'd2) && dec_reenc_q) begin
			if ((state_q == 7'd38) || ((state_q == 7'd39) && (xor_issue_addr_q < WORDS))) begin
				mem_compare_slot = 3'd2;
				mem_compare_addr = xor_issue_addr_q;
				mem_compare_re = 1'b1;
			end
			else if (fo_v_read || (state_q == 7'd46)) begin
				mem_compare_slot = 3'd3;
				mem_compare_addr = (fo_v_stream ? xor_issue_addr_q : xor_addr_q);
				mem_compare_re = 1'b1;
			end
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		xor_result_re = 1'b0;
		xor_result_addr = xor_addr_q;
		if ((DIRECT_RESIDUAL && (state_q == 7'd60)) && codec_mem_re) begin
			xor_result_re = 1'b1;
			xor_result_addr = dec_codec_read_addr_q;
		end
		else if ((((state_q == 7'd15) || (state_q == 7'd38)) || (state_q == 7'd43)) || ((((state_q == 7'd16) || (state_q == 7'd39)) || (state_q == 7'd44)) && (xor_issue_addr_q < WORDS))) begin
			xor_result_re = 1'b1;
			xor_result_addr = xor_issue_addr_q;
		end
		else if (vector_aux_pass && (xor_issue_addr_q < 8'd138)) begin
			xor_result_re = 1'b1;
			xor_result_addr = xor_issue_addr_q;
		end
		else if (fo_v_read) begin
			xor_result_re = 1'b1;
			xor_result_addr = xor_issue_addr_q;
		end
		else if (((state_q == 7'd46) || (state_q == 7'd57)) && !vector_aux_pass) begin
			xor_result_re = 1'b1;
			xor_result_addr = xor_addr_q;
		end
	end
	wire s_ram_we;
	wire s_ram_re;
	wire u_ram_we;
	wire u_ram_re;
	wire [7:0] s_ram_waddr;
	wire [7:0] u_ram_waddr;
	wire [127:0] s_ram_wdata;
	wire [127:0] s_ram_rdata;
	wire [127:0] u_ram_wdata;
	wire [127:0] u_ram_rdata;
	wire s_ram_rvalid;
	wire u_ram_rvalid;
	reg [1:0] rd_vec_q;
	reg rd_half_q;
	assign s_ram_we = (kg_stream_run && pk_stream_write) || (((state_q == 7'd16) && mem_seq_rvalid) && result_ram_rvalid);
	assign s_ram_waddr = xor_addr_q;
	assign s_ram_wdata = xor_word;
	assign s_ram_re = host_read_idle && (rd_vec == 2'd0);
	assign u_ram_we = (u_stream_run && pk_stream_write) || (((state_q == 7'd39) && mem_seq_rvalid) && result_ram_rvalid);
	assign u_ram_waddr = xor_addr_q;
	assign u_ram_wdata = xor_word;
	assign u_ram_re = host_read_idle && (rd_vec == 2'd1);
	generate
		if (PACK_RESULTS) begin : g_packed_output
			function automatic [8:0] host_row;
				input reg [1:0] region;
				input reg [7:0] word;
				host_row = (word[7] ? {3'b110, region, word[3:0]} : {region, word[6:0]});
			endfunction
			wire v_shared_we = mem_seq_we && (mem_seq_slot == 3'd6);
			wire v_we = (v_shared_we || fo_v_fire) || ((fo_v_stream && (state_q == 7'd47)) && fo_compare_fire);
			wire vec_write_addr = v_shared_we || fo_r1_save;
			wire [7:0] write_word = (vec_write_addr ? mem_seq_addr : xor_addr_q);
			wire write_tail = (vec_write_addr && (mem_seq_addr == 138)) || (!vec_write_addr && (xor_addr_q == 138));
			wire host_encode = mem_seq_write_source[10];
			wire host_fold = (mem_seq_write_source[8] && fold_error) || fo_r1_save;
			wire [127:0] host_fold_data = dense_support_data ^ (fo_r1_save ? 128'd0 : fold_encoded_word);
			wire host_xor = mem_seq_write_source[11];
			wire host_direct_xor = (s_ram_we || u_ram_we) || (v_we && !v_shared_we);
			wire [127:0] write_word_data = ((({128 {host_encode}} & codec_out_word) | ({128 {host_fold}} & host_fold_data)) | ({128 {host_xor}} & (vector_read_data ^ result_ram_rdata))) | ({128 {host_direct_xor}} & xor_word);
			wire [1:0] write_region = {v_we, u_ram_we || fo_r1_save};
			always @(posedge clk)
				if (rst_n && (((s_ram_we || u_ram_we) || v_we) || fo_r1_save))
					;
			wire [1:0] read_region = (rd_vec[1] ? 2'd2 : {1'b0, rd_vec[0]});
			wire [127:0] host_data;
			wire host_valid;
			wire host_external_re = ((s_ram_re || u_ram_re) || mem_result_re) && (rd_addr[8:1] < WORDS);
			wire fold_re = fold_error && dense_re;
			reg external_read_q;
			always @(posedge clk) external_read_q <= rst_n && host_external_re;
			assign fold_encoded_word = host_data;
			assign fold_encoded_valid = host_valid;
			wire write_valid = ((s_ram_we || u_ram_we) || v_we) || fo_r1_save;
			wire fo_host_preview = (((fo_u_stream || kg_x_stream) && pk_stream_issue) || fo_v_issue) || x_preview_prefix;
			wire fo_host_read;
			wire [8:0] fo_host_row;
			if (1) begin : g_fo_host_read
				reg [3:0] valid_q;
				reg [1:0] bitmap_command_q;
				reg [8:0] row0_q;
				reg [8:0] row1_q;
				reg [127:0] host_word_q;
				wire use_bitmap_operand = (direct_r1 && fo_u_stream) || kg_x_stream;
				always @(posedge clk) begin
					valid_q <= (rst_n ? {valid_q[2], fo_host_read || direct_r1_read, valid_q[0], fo_host_preview} : {4 {1'sb0}});
					bitmap_command_q <= (rst_n ? {bitmap_command_q[0], use_bitmap_operand || x_preview_prefix} : {2 {1'sb0}});
					row0_q <= (use_bitmap_operand || x_preview_prefix ? {1'b0, mul_preview_addr} : host_row((fo_v_issue ? 2'd2 : 2'd1), mul_preview_addr));
					row1_q <= row0_q;
					host_word_q <= (use_bitmap_operand ? dense_support_data : host_data);
				end
				assign direct_r1_read = (valid_q[1] && bitmap_command_q[1]) && use_bitmap_operand;
				assign direct_r1_addr = row1_q[7:0];
				assign fo_host_read = valid_q[1] && !bitmap_command_q[1];
				assign fo_host_row = row1_q;
				assign fo_host_word = host_word_q;
				assign fo_host_valid = valid_q[3];
				always @(posedge clk)
					if (rst_n && use_bitmap_operand)
						;
			end
			always @(posedge clk)
				if (rst_n && write_valid)
					;
			wire [8:0] write_addr = host_row(write_region, write_word);
			wire [127:0] write_data = (write_tail ? {123'd0, write_word_data[4:0]} : write_word_data);
			wire ram_we;
			wire [8:0] ram_waddr;
			wire [127:0] ram_wdata;
			reg write_valid_q;
			reg [8:0] write_addr_q;
			reg [3:0] capture_source_q;
			reg [127:0] capture_encode_q;
			reg [127:0] capture_fold_q;
			reg [127:0] capture_xor_q;
			reg [127:0] capture_direct_q;
			always @(posedge clk) begin
				capture_source_q <= {host_encode, host_fold, host_xor, host_direct_xor};
				capture_encode_q <= codec_out_word;
				capture_fold_q <= host_fold_data;
				capture_xor_q <= vector_read_data ^ result_ram_rdata;
				capture_direct_q <= xor_word;
			end
			wire [127:0] write_data_q = ((({128 {capture_source_q[3]}} & capture_encode_q) | ({128 {capture_source_q[2]}} & capture_fold_q)) | ({128 {capture_source_q[1]}} & capture_xor_q)) | ({128 {capture_source_q[0]}} & capture_direct_q);
			reg [127:0] shadow_data_q;
			always @(posedge clk) shadow_data_q <= write_data;
			always @(posedge clk)
				if (rst_n && ram_we)
					;
			reg write_tail_q;
			always @(posedge clk) begin
				write_valid_q <= rst_n && write_valid;
				write_addr_q <= write_addr;
				write_tail_q <= write_tail;
			end
			assign host_write_pending = write_valid_q;
			assign ram_we = write_valid_q;
			assign ram_waddr = write_addr_q;
			assign ram_wdata = (write_tail_q ? {123'd0, write_data_q[4:0]} : write_data_q);
			hqc_vec128_bram #(
				.MASK_LAST(0),
				.WORDS(512)
			) u_host_result(
				.clk(clk),
				.rst(!rst_n),
				.we(ram_we),
				.waddr(ram_waddr),
				.wdata(ram_wdata),
				.re(((host_external_re || fold_re) || rebuild_read) || fo_host_read),
				.raddr((rebuild_read ? host_row(2'd0, rebuild_req_q) : (fold_re ? host_row(2'd2, dense_issue_q) : (fo_host_read ? fo_host_row : host_row(read_region, rd_addr[8:1]))))),
				.rdata(host_data),
				.rvalid(host_valid)
			);
			assign rebuild_word = host_data;
			assign rebuild_valid = rebuild_copy && host_valid;
			wire [64:1] sv2v_tmp_EE56D;
			assign sv2v_tmp_EE56D = (rd_valid ? (rd_half_q ? host_data[127:64] : host_data[63:0]) : {64 {1'sb0}});
			always @(*) rd_data = sv2v_tmp_EE56D;
			wire [1:1] sv2v_tmp_30ECF;
			assign sv2v_tmp_30ECF = host_valid && (!FOLD_DENSE_ERROR || external_read_q);
			always @(*) rd_valid = sv2v_tmp_30ECF;
			always @(posedge clk)
				if (rst_n) begin
					if (fo_host_read)
						;
					if ((s_ram_we || u_ram_we) || v_we)
						;
				end
		end
		else begin : g_split_output
			assign fo_host_word = 1'sb0;
			assign fo_host_valid = 1'b0;
			assign direct_r1_read = 1'b0;
			assign direct_r1_addr = 1'sb0;
			assign host_write_pending = 1'b0;
			assign fold_encoded_word = 1'sb0;
			assign fold_encoded_valid = 1'b0;
			assign rebuild_word = s_ram_rdata;
			assign rebuild_valid = rebuild_copy && s_ram_rvalid;
			hqc_vec128_bram u_s_result(
				.clk(clk),
				.rst(!rst_n),
				.we(s_ram_we),
				.waddr(s_ram_waddr),
				.wdata(s_ram_wdata),
				.re(s_ram_re || rebuild_read),
				.raddr((rebuild_read ? rebuild_req_q : rd_addr[8:1])),
				.rdata(s_ram_rdata),
				.rvalid(s_ram_rvalid)
			);
			hqc_vec128_bram u_u_result(
				.clk(clk),
				.rst(!rst_n),
				.we(u_ram_we),
				.waddr(u_ram_waddr),
				.wdata(u_ram_wdata),
				.re(u_ram_re),
				.raddr(rd_addr[8:1]),
				.rdata(u_ram_rdata),
				.rvalid(u_ram_rvalid)
			);
			always @(*) begin
				if (_sv2v_0)
					;
				rd_data = 1'sb0;
				rd_valid = 1'b0;
				case (rd_vec_q)
					2'd0: begin
						rd_data = (rd_half_q ? s_ram_rdata[127:64] : s_ram_rdata[63:0]);
						rd_valid = s_ram_rvalid;
					end
					2'd1: begin
						rd_data = (rd_half_q ? u_ram_rdata[127:64] : u_ram_rdata[63:0]);
						rd_valid = u_ram_rvalid;
					end
					default: begin
						rd_data = (rd_half_q ? mem_result_rdata[127:64] : mem_result_rdata[63:0]);
						rd_valid = mem_result_rvalid;
					end
				endcase
			end
		end
	endgenerate
	assign busy = (rst_n && !vectors_ready) || !host_read_idle;
	assign done = release_result;
	assign k_out = (op_mode_q == 2'd2 ? k_dec_q : k_theta_q[255:0]);
	reg sponge_outstanding_q;
	reg sampler_outstanding_q;
	reg mul_outstanding_q;
	reg [2:0] slot_owner_q [0:6];
	reg [6:0] slot_valid_q;
	reg r2_valid_q;
	wire [2:0] enc_mul_source;
	assign enc_mul_source = (enc_mul_phase_q ? 3'd4 : 3'd0);
	wire mul_issue_ready = (((((((((state_q == 7'd12) && slot_valid_q[3'd0]) && slot_valid_q[3'd1]) && (slot_owner_q[3'd0] == 3'd0)) && (slot_owner_q[3'd1] == 3'd0)) && (slot_owner_q[3'd3] == 3'd0)) && mem_mul_ready) && !product_valid_q) && !mul_outstanding_q) && !mul_busy;
	wire xor_issue_ready = ((((((state_q == 7'd14) && product_valid_q) && slot_valid_q[3'd3]) && slot_valid_q[3'd1]) && (slot_owner_q[3'd1] == 3'd0)) && (slot_owner_q[3'd3] == 3'd0)) && (slot_owner_q[3'd2] == 3'd0);
	wire enc_mul_issue_ready = ((((((((state_q == 7'd35) && r2_valid_q) && slot_valid_q[enc_mul_source]) && (slot_owner_q[enc_mul_source] == 3'd0)) && (slot_owner_q[3'd3] == 3'd0)) && mem_mul_ready) && !product_valid_q) && !mul_outstanding_q) && !mul_busy;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			u_stream_seen_q <= 1'b0;
		else if ((state_q == 7'd0) || rebuild_copy)
			u_stream_seen_q <= 1'b0;
		else if ((pk_stream_issue && (mul_preview_addr == 0)) || (x_direct_arm && (kg_preview_one_q || kg_preview_two_q)))
			u_stream_seen_q <= 1'b1;
	wire enc_u_issue_ready = (((((state_q == 7'd37) && product_valid_q) && slot_valid_q[3'd1]) && (slot_owner_q[3'd1] == 3'd0)) && (slot_owner_q[3'd3] == 3'd0)) && (slot_owner_q[3'd2] == 3'd0);
	wire enc_pe_issue_ready = ((((state_q == 7'd42) && product_valid_q) && slot_valid_q[3'd5]) && (slot_owner_q[3'd5] == 3'd0)) && (slot_owner_q[3'd3] == 3'd0);
	wire enc_v_issue_ready = ((((state_q == 7'd45) && product_valid_q) && slot_valid_q[3'd6]) && (slot_owner_q[3'd6] == 3'd0)) && (slot_owner_q[3'd3] == 3'd0);
	wire dc_mul_issue_ready = ((((((((state_q == 7'd54) && r2_valid_q) && slot_valid_q[3'd2]) && (slot_owner_q[3'd2] == 3'd0)) && (slot_owner_q[3'd3] == 3'd0)) && mem_mul_ready) && !product_valid_q) && !mul_outstanding_q) && !mul_busy;
	wire dc_em_issue_ready = ((((state_q == 7'd56) && product_valid_q) && slot_valid_q[3'd3]) && (slot_owner_q[3'd3] == 3'd0)) && (slot_owner_q[3'd6] == 3'd0);
	wire dec_residual_ready = (DIRECT_RESIDUAL ? dc_em_issue_ready : (((state_q == 7'd58) && vector_read_valid) && result_ram_rvalid) && (xor_addr_q == 8'd137));
	assign product_seq_we = ((state_q == 7'd44) && mem_seq_rvalid) && result_ram_rvalid;
	assign product_seq_waddr = xor_addr_q;
	assign product_seq_wdata = mem_seq_rdata ^ result_ram_rdata;
	reg [15:0] enc_hash_cycles_q;
	reg [15:0] enc_support_cycles_q;
	reg [15:0] enc_mul_cycles_q;
	reg [15:0] enc_vector_cycles_q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state_q <= 7'd0;
			op_mode_q <= 2'd0;
			pc_q <= 1'sb0;
			seed_ek <= 1'sb0;
			seed_dk <= 1'sb0;
			enc_seed_ek_q <= 1'sb0;
			enc_m_q <= 1'sb0;
			enc_salt_q <= 1'sb0;
			hash_ek_q <= 1'sb0;
			k_theta_q <= 1'sb0;
			msg_start_q <= 1'b0;
			sp_start_q <= 1'b0;
			rng_capture_q <= 1'b0;
			rng_r2_done_q <= 1'b0;
			samp_start_q <= 1'b0;
			mul_start_q <= 1'b0;
			codec_start_q <= 1'b0;
			codec_input_pending_q <= 1'b0;
			codec_done_q <= 1'b0;
			codec_addr_q <= 1'sb0;
			dec_codec_word_q <= 1'sb0;
			dec_codec_read_addr_q <= 1'sb0;
			dec_codec_word_addr_q <= 1'sb0;
			dec_codec_read_pending_q <= 1'b0;
			dec_codec_input_pending_q <= 1'b0;
			key_count_q <= 1'sb0;
			key_low_q <= 1'sb0;
			key_tail_byte_q <= 1'sb0;
			key_loaded_q <= 1'b0;
			ct_count_q <= 1'sb0;
			ct_low_q <= 1'sb0;
			ct_v_low_q <= 1'sb0;
			ct_carry_q <= 1'sb0;
			ct_uv_boundary_q <= 1'sb0;
			ct_vs_boundary_q <= 1'sb0;
			ct_salt_mid_q <= 1'sb0;
			ct_salt_q <= 1'sb0;
			ct_loaded_q <= 1'b0;
			dec_seed_dk_q <= 1'sb0;
			dec_sigma_q <= 1'sb0;
			dec_m_q <= 1'sb0;
			k_bar_q <= 1'sb0;
			hj_early_done_q <= 1'b0;
			k_dec_q <= 1'sb0;
			dec_reenc_q <= 1'b0;
			rng_reenc_q <= 1'b0;
			fo_mismatch_q <= 1'b0;
			enc_msg_beat_q <= 1'sb0;
			hh_buf_q <= 1'sb0;
			hh_next_buf_q <= 1'sb0;
			hh_buf_valid_q <= 1'b0;
			hh_next_valid_q <= 1'b0;
			hh_read_pending_q <= 1'b0;
			hh_issue_count_q <= 1'sb0;
			enc_pipe_data_q <= 1'sb0;
			enc_pipe_keep_q <= 1'sb0;
			enc_pipe_beat_q <= 1'sb0;
			enc_pipe_valid_q <= 1'b0;
			enc_pipe_last_q <= 1'b0;
			hj_v_prev_q <= 1'sb0;
			previous_raw_q <= 1'sb0;
			y_byte_offset_q <= 1'sb0;
			y_rand_bytes_used_q <= 1'sb0;
			x_rand_bytes_used_q <= 1'sb0;
			y_tail_replayed_q <= 1'b0;
			support_raw_hi_q <= 1'sb0;
			support_aligned_hi_q <= 1'sb0;
			support_replay_word_q <= 1'b0;
			support_sample_done_q <= 1'b0;
			support_id_q <= 1'sb0;
			copy_req_q <= 1'sb0;
			copy_rsp_q <= 1'sb0;
			hi_lane_q <= 1'sb0;
			hash_lane_q <= 1'sb0;
			hash_low_q <= 1'sb0;
			clear_addr_q <= 1'sb0;
			scatter_index_q <= 1'sb0;
			scatter_value_q <= 1'sb0;
			xor_addr_q <= 1'sb0;
			enc_mul_phase_q <= 1'b0;
			sponge_outstanding_q <= 1'b0;
			sampler_outstanding_q <= 1'b0;
			mul_outstanding_q <= 1'b0;
			slot_valid_q <= 1'sb0;
			product_valid_q <= 1'b0;
			enc_early_mul_q <= 1'b0;
			kg_early_mul_q <= 1'b0;
			x_direct_q <= 1'b0;
			rebuild_q <= 1'b0;
			rebuild_req_q <= 1'sb0;
			rebuild_rsp_q <= 1'sb0;
			dc_hj_codec_q <= 1'b0;
			dc_hj_done_q <= 1'b0;
			dec_h_run_q <= 1'b0;
			dec_h_ready_q <= 1'b0;
			r2_valid_q <= 1'b0;
			rd_vec_q <= 1'sb0;
			rd_half_q <= 1'b0;
			enc_hash_cycles_q <= 1'sb0;
			enc_support_cycles_q <= 1'sb0;
			enc_mul_cycles_q <= 1'sb0;
			enc_vector_cycles_q <= 1'sb0;
			begin : sv2v_autoblock_3
				reg signed [31:0] slot;
				for (slot = 0; slot < 7; slot = slot + 1)
					slot_owner_q[slot] <= 3'd0;
			end
		end
		else begin
			msg_start_q <= 1'b0;
			sp_start_q <= 1'b0;
			rng_capture_q <= 1'b0;
			if ((rng_use_replay && rng_r2_phase) && samp_done)
				rng_r2_done_q <= 1'b1;
			samp_start_q <= 1'b0;
			mul_start_q <= 1'b0;
			codec_start_q <= 1'b0;
			if (FO_PIPELINE && fo_pending_q)
				fo_mismatch_q <= fo_mismatch_q | (|fo_bad_q);
			if ((s_ram_re || u_ram_re) || mem_result_re) begin
				rd_vec_q <= rd_vec;
				rd_half_q <= rd_addr[0];
			end
			if (sp_launch)
				sponge_outstanding_q <= 1'b1;
			else if (sp_done)
				sponge_outstanding_q <= 1'b0;
			if (samp_start_q)
				sampler_outstanding_q <= 1'b1;
			else if (samp_done)
				sampler_outstanding_q <= 1'b0;
			if (mul_start_q)
				mul_outstanding_q <= 1'b1;
			else if (mul_done)
				mul_outstanding_q <= 1'b0;
			if (key_fire) begin
				if (!key_count_q[0])
					key_low_q <= key_data;
				if (key_count_q == 9'd276)
					key_tail_byte_q <= key_data[7:0];
				if (key_last || (key_count_q == 9'd276)) begin
					key_loaded_q <= key_last && (key_count_q == 9'd276);
					slot_valid_q[3'd4] <= key_last && (key_count_q == 9'd276);
					key_count_q <= 1'sb0;
				end
				else begin
					key_count_q <= key_count_q + 1'b1;
					if (key_count_q == 0) begin
						key_loaded_q <= 1'b0;
						slot_valid_q[3'd4] <= 1'b0;
					end
				end
			end
			if (ct_fire) begin
				if (ct_count_q == 0) begin
					ct_loaded_q <= 1'b0;
					slot_valid_q[3'd2] <= 1'b0;
					slot_valid_q[3'd3] <= 1'b0;
				end
				if ((ct_count_q < 10'd276) && !ct_count_q[0])
					ct_low_q <= ct_data;
				if (ct_count_q == 10'd276) begin
					ct_uv_boundary_q <= ct_data;
					ct_carry_q <= ct_data[63:8];
				end
				else if ((ct_count_q >= 10'd277) && (ct_count_q <= 10'd552)) begin
					if (ct_count_q[0])
						ct_v_low_q <= {ct_data[7:0], ct_carry_q};
					ct_carry_q <= ct_data[63:8];
					if (ct_count_q == 10'd552)
						ct_vs_boundary_q <= ct_data;
				end
				else if (ct_count_q == 10'd553) begin
					ct_salt_mid_q <= ct_data;
					ct_salt_q[63:0] <= {ct_data[7:0], ct_carry_q};
					ct_carry_q <= ct_data[63:8];
				end
				else if (ct_count_q == 10'd554)
					ct_salt_q[127:64] <= {ct_data[7:0], ct_carry_q};
				if (ct_last || (ct_count_q == 10'd554)) begin
					ct_loaded_q <= ct_last && (ct_count_q == 10'd554);
					slot_valid_q[3'd2] <= ct_last && (ct_count_q == 10'd554);
					slot_valid_q[3'd3] <= ct_last && (ct_count_q == 10'd554);
					ct_count_q <= 1'sb0;
				end
				else
					ct_count_q <= ct_count_q + 1'b1;
			end
			if (kg_flow)
				enc_pipe_valid_q <= 1'b0;
			else if (enc_src_ready) begin
				enc_pipe_valid_q <= enc_msg_valid;
				if (enc_msg_valid) begin
					enc_pipe_data_q <= enc_msg_data;
					enc_pipe_keep_q <= enc_msg_keep;
					enc_pipe_last_q <= enc_msg_last;
					enc_pipe_beat_q <= enc_msg_beat_q;
				end
			end
			if (enc_src_fire)
				enc_msg_beat_q <= enc_msg_beat_q + 1'b1;
			if (((hash_state == 7'd18) || (hash_state == 7'd49)) || (hash_state == 7'd61)) begin
				if (mem_seq_re)
					hh_issue_count_q <= hh_issue_count_q + 1'b1;
				hh_read_pending_q <= mem_seq_re || (hh_read_pending_q && !mem_seq_rvalid);
				case ({hh_word_pop, mem_seq_rvalid})
					2'b01:
						if (!hh_buf_valid_q) begin
							hh_buf_q <= mem_seq_rdata;
							hh_buf_valid_q <= 1'b1;
						end
						else begin
							hh_next_buf_q <= mem_seq_rdata;
							hh_next_valid_q <= 1'b1;
						end
					2'b10:
						if (hh_next_valid_q) begin
							hh_buf_q <= hh_next_buf_q;
							hh_buf_valid_q <= 1'b1;
							hh_next_valid_q <= 1'b0;
						end
						else
							hh_buf_valid_q <= 1'b0;
					2'b11:
						if (hh_next_valid_q) begin
							hh_buf_q <= hh_next_buf_q;
							hh_next_buf_q <= mem_seq_rdata;
							hh_buf_valid_q <= 1'b1;
							hh_next_valid_q <= 1'b1;
						end
						else begin
							hh_buf_q <= mem_seq_rdata;
							hh_buf_valid_q <= 1'b1;
							hh_next_valid_q <= 1'b0;
						end
					default:
						;
				endcase
				if ((((hash_state == 7'd61) && hh_word_pop) && (enc_msg_beat_q >= 283)) && (enc_msg_beat_q < 558))
					hj_v_prev_q <= hh_head[127:120];
			end
			if ((RESIDUAL_QUEUE && (state_q == 7'd60)) && codec_mem_re)
				dec_codec_read_addr_q <= dec_codec_read_addr_q + 1'b1;
			if ((!RESIDUAL_QUEUE && (state_q == 7'd60)) && codec_mem_re)
				dec_codec_read_pending_q <= 1'b1;
			if (((!RESIDUAL_QUEUE && (state_q == 7'd60)) && codec_mem_rvalid) && dec_codec_read_pending_q) begin
				dec_codec_word_q <= (DIRECT_RESIDUAL ? codec_mem_rdata ^ result_ram_rdata : codec_mem_rdata);
				dec_codec_word_addr_q <= dec_codec_read_addr_q;
				dec_codec_read_addr_q <= dec_codec_read_addr_q + 1'b1;
				dec_codec_read_pending_q <= 1'b0;
				dec_codec_input_pending_q <= 1'b1;
			end
			if (dec_codec_input_pending_q && codec_in_ready)
				dec_codec_input_pending_q <= 1'b0;
			if (((state_q == 7'd60) && codec_out_valid) && codec_out_ready)
				dec_m_q <= codec_out_word;
			if (codec_input_pending_q && codec_in_ready)
				codec_input_pending_q <= 1'b0;
			if (((codec_out_valid && codec_out_ready) && (codec_out_keep == 16'hffff)) && !((op_mode_q == 2'd2) && !dec_reenc_q))
				codec_addr_q <= codec_addr_q + 1'b1;
			if (codec_done) begin
				codec_done_q <= 1'b1;
				slot_valid_q[3'd6] <= 1'b1;
				slot_owner_q[3'd6] <= 3'd0;
			end
			if (s1_raw_consume)
				previous_raw_q <= s1_raw_word;
			if (kg_h_sq_valid) begin
				if (hash_lane_q[0] && kg_h_sq_two)
					hash_low_q <= kg_h_sq_hi;
				else if ((!hash_lane_q[0] && !kg_h_sq_two) && (hash_lane_q != 9'd276))
					hash_low_q <= kg_h_sq_data;
				if (hash_lane_q == 9'd276) begin
					slot_valid_q[3'd0] <= 1'b1;
					slot_owner_q[3'd0] <= 3'd0;
				end
				else
					hash_lane_q <= hash_lane_q + (kg_h_sq_two ? 9'd2 : 9'd1);
			end
			if ((state_q == 7'd4) && s1_raw_consume) begin
				if (y_byte_offset_q != 0)
					y_tail_replayed_q <= 1'b1;
			end
			if (((state_q == 7'd21) || (rng_use_replay && (state_q == 7'd20))) && raw_random_fire)
				previous_raw_q <= raw_random_word;
			if (((state_q == 7'd24) || (state_q == 7'd25)) && raw_random_fire) begin
				support_aligned_hi_q <= raw_random_word[31:0];
				support_raw_hi_q <= raw_random_word[63:32];
			end
			if (((((state_q == 7'd29) || (state_q == 7'd30)) && support_replay_word_q) && samp_rand_valid) && samp_rand_ready)
				support_replay_word_q <= 1'b0;
			if (((op_mode_q == 2'd1) && (state_q != 7'd0)) && (state_q != 7'd17)) begin
				if (((state_q == 7'd18) || (state_q == 7'd19)) || (state_q == 7'd20))
					enc_hash_cycles_q <= enc_hash_cycles_q + 1'b1;
				else if ((state_q >= 7'd21) && (state_q <= 7'd34))
					enc_support_cycles_q <= enc_support_cycles_q + 1'b1;
				else if ((((state_q == 7'd35) || (state_q == 7'd36)) || (state_q == 7'd40)) || (state_q == 7'd41))
					enc_mul_cycles_q <= enc_mul_cycles_q + 1'b1;
				else
					enc_vector_cycles_q <= enc_vector_cycles_q + 1'b1;
			end
			if ((enc_early_mul_q || kg_early_mul_q) && mul_done) begin
				slot_owner_q[3'd0] <= 3'd0;
				slot_owner_q[3'd3] <= 3'd0;
				slot_valid_q[3'd3] <= 1'b1;
				product_valid_q <= 1'b1;
			end
			if ((!HASH_MUL_OVERLAP && (state_q == 7'd49)) && mul_done) begin
				slot_owner_q[3'd2] <= 3'd0;
				product_valid_q <= 1'b1;
			end
			if (((dc_hj_codec_q && !dec_h_run_q) && sp_sq_valid) && sp_sq_ready) begin
				case (hash_lane_q)
				    0: k_bar_q[0+:64] <= sp_sq_data;
				    1: k_bar_q[64+:64] <= sp_sq_data;
				    2: k_bar_q[128+:64] <= sp_sq_data;
				    3: k_bar_q[192+:64] <= sp_sq_data;
				    default: ;
				endcase
				if (hash_lane_q == 3)
					dc_hj_done_q <= 1'b1;
				else
					hash_lane_q <= hash_lane_q + 1'b1;
			end
			if ((dec_h_run_q && sp_sq_valid) && sp_sq_ready) begin
				if (!hash_lane_q[0] && (hash_lane_q != 9'd276))
					hash_low_q <= sp_sq_data;
				if (hash_lane_q == 9'd276) begin
					dec_h_run_q <= 1'b0;
					dec_h_ready_q <= 1'b1;
					slot_valid_q[3'd0] <= 1'b1;
					slot_owner_q[3'd0] <= 3'd0;
				end
				else
					hash_lane_q <= hash_lane_q + 1'b1;
			end
			case (state_q)
				7'd0:
					if (start_accept) begin
						// 锁存本次操作模式，并清除上次操作的中间状态。
						op_mode_q <= mode;
						rng_reenc_q <= 1'b0;
						pc_q <= 1'sb0;
						product_valid_q <= 1'b0;
						enc_early_mul_q <= 1'b0;
						kg_early_mul_q <= 1'b0;
						x_direct_q <= 1'b0;
						dc_hj_codec_q <= 1'b0;
						dc_hj_done_q <= 1'b0;
						dec_h_ready_q <= 1'b0;
						r2_valid_q <= 1'b0;
						enc_mul_phase_q <= 1'b0;
						enc_hash_cycles_q <= 1'sb0;
						enc_support_cycles_q <= 1'sb0;
						enc_mul_cycles_q <= 1'sb0;
						enc_vector_cycles_q <= 1'sb0;
						begin : sv2v_autoblock_4
							reg signed [31:0] slot;
							for (slot = 0; slot < 7; slot = slot + 1)
								slot_owner_q[slot] <= 3'd0;
						end
						if (mode == 2'd0) begin
							slot_valid_q <= 1'sb0;
							hi_lane_q <= 1'sb0;
							y_tail_replayed_q <= 1'b0;
							state_q <= 7'd64;
						end
						else if (mode == 2'd1) begin
							slot_valid_q <= 7'b0010000;
							key_loaded_q <= 1'b0;
							enc_seed_ek_q <= seed_ek_in;
							enc_m_q <= m_in;
							enc_salt_q <= salt_in;
							enc_msg_beat_q <= 1'sb0;
							hh_buf_valid_q <= 1'b0;
							hh_next_valid_q <= 1'b0;
							hh_read_pending_q <= 1'b0;
							hh_issue_count_q <= 1'sb0;
							hash_ek_q <= 1'sb0;
							k_theta_q <= 1'sb0;
							hash_lane_q <= 1'sb0;
							sp_start_q <= 1'b1;
							state_q <= 7'd18;
						end
						else begin
							slot_valid_q <= 7'b0011100;
							key_loaded_q <= 1'b0;
							ct_loaded_q <= 1'b0;
							enc_seed_ek_q <= seed_ek_in;
							dec_seed_dk_q <= seed_dk_in;
							dec_sigma_q <= sigma_in;
							enc_salt_q <= ct_salt_q;
							enc_msg_beat_q <= 1'sb0;
							hh_buf_valid_q <= 1'b0;
							hh_next_valid_q <= 1'b0;
							hh_read_pending_q <= 1'b0;
							hh_issue_count_q <= 1'sb0;
							hash_ek_q <= 1'sb0;
							k_theta_q <= 1'sb0;
							k_bar_q <= 1'sb0;
							k_dec_q <= 1'sb0;
							dec_reenc_q <= 1'b0;
							fo_mismatch_q <= HQC51_BASELINE && |ct_uv_boundary_q[7:5];
							hash_lane_q <= 1'sb0;
							slot_valid_q <= 7'b0001100;
							rebuild_q <= 1'b1;
							rebuild_req_q <= 1'sb0;
							rebuild_rsp_q <= 1'sb0;
							y_tail_replayed_q <= 1'b0;
							state_q <= 7'd64;
						end
					end
				7'd64:
					if (seed_done) begin
						seed_dk <= seed_new_dk;
						seed_ek <= seed_new_ek;
						if (rebuild_q) begin
							enc_seed_ek_q <= seed_new_ek;
							dec_sigma_q <= seed_new_sigma;
						end
						pc_q <= (PARALLEL_H ? 3'd1 : 3'd3);
						hash_lane_q <= 1'sb0;
						msg_start_q <= 1'b1;
						sp_start_q <= 1'b1;
						slot_owner_q[3'd0] <= 3'd4;
						samp_start_q <= PARALLEL_H;
						state_q <= (PARALLEL_H ? 7'd2 : 7'd6);
					end
				7'd65: begin
					if (rebuild_read)
						rebuild_req_q <= rebuild_req_q + 1'b1;
					if ((COPY_MUL_OVERLAP && rebuild_read) && (rebuild_req_q == 0)) begin
						product_valid_q <= 1'b0;
						mul_start_q <= 1'b1;
						slot_owner_q[3'd2] <= 3'd3;
					end
					if (rebuild_valid) begin
						if (rebuild_rsp_q == 138) begin
							key_tail_byte_q <= rebuild_word[7:0];
							slot_valid_q[3'd4] <= 1'b1;
							slot_owner_q[3'd4] <= 3'd0;
							rebuild_q <= 1'b0;
							r2_valid_q <= 1'b1;
							product_valid_q <= 1'b0;
							if (COPY_MUL_OVERLAP) begin
								slot_owner_q[3'd2] <= 3'd6;
								slot_owner_q[3'd4] <= 3'd4;
								enc_msg_beat_q <= 1'sb0;
								hash_lane_q <= 1'sb0;
								sp_start_q <= 1'b1;
								state_q <= 7'd49;
							end
							else
								state_q <= 7'd50;
						end
						else
							rebuild_rsp_q <= rebuild_rsp_q + 1'b1;
					end
				end
				7'd1:
					if (sp_sq_valid) begin
						if (hi_lane_q < 4)
							case (hi_lane_q)
							    0: seed_dk[0+:64] <= sp_sq_data;
							    1: seed_dk[64+:64] <= sp_sq_data;
							    2: seed_dk[128+:64] <= sp_sq_data;
							    3: seed_dk[192+:64] <= sp_sq_data;
							    default: ;
							endcase
						else
							case ((hi_lane_q - 4))
							    0: seed_ek[0+:64] <= sp_sq_data;
							    1: seed_ek[64+:64] <= sp_sq_data;
							    2: seed_ek[128+:64] <= sp_sq_data;
							    3: seed_ek[192+:64] <= sp_sq_data;
							    default: ;
							endcase
						if (hi_lane_q == 7) begin
							pc_q <= 3'd3;
							hash_lane_q <= 1'sb0;
							msg_start_q <= 1'b1;
							sp_start_q <= 1'b1;
							slot_owner_q[3'd0] <= 3'd4;
							state_q <= 7'd6;
						end
						else
							hi_lane_q <= hi_lane_q + 1'b1;
					end
				7'd2:
					if (samp_done) begin
						y_rand_bytes_used_q <= samp_rand_bytes_used;
						y_byte_offset_q <= samp_rand_bytes_used[2:0];
						copy_req_q <= 1'sb0;
						copy_rsp_q <= 1'sb0;
						state_q <= 7'd3;
					end
				7'd3: begin
					if (!DIRECT_INDEX && (copy_req_q < OMEGA))
						copy_req_q <= copy_req_q + 3'd4;
					if ((!(!h_join_open) && kg_h_ready_q) && (!PARALLEL_H || mem_mul_ready)) begin
						pc_q <= 3'd2;
						samp_start_q <= 1'b1;
						kg_early_mul_q <= 1'b1;
						slot_owner_q[3'd0] <= 3'd3;
						slot_owner_q[3'd3] <= 3'd3;
						mul_start_q <= 1'b1;
						state_q <= 7'd4;
					end
					else
						copy_rsp_q <= copy_rsp_q + 3'd4;
				end
				7'd4:
					if (samp_done) begin
						x_rand_bytes_used_q <= samp_rand_bytes_used;
						if (x_direct_arm) begin
							x_direct_q <= 1'b1;
							xor_addr_q <= 1'sb0;
							state_q <= 7'd13;
						end
						else
							state_q <= 7'd5;
					end
					else if (x_flush_arm)
						x_direct_q <= 1'b1;
				7'd5:
					if (sp_done) begin
						clear_addr_q <= 1'sb0;
						slot_owner_q[3'd1] <= 3'd2;
						state_q <= 7'd7;
					end
				7'd6:
					if (sp_sq_valid) begin
						if (!hash_lane_q[0] && (hash_lane_q != 9'd276))
							hash_low_q <= sp_sq_data;
						if (hash_lane_q == 9'd276) begin
							slot_valid_q[3'd0] <= 1'b1;
							slot_owner_q[3'd0] <= 3'd0;
							pc_q <= 3'd1;
							msg_start_q <= 1'b1;
							sp_start_q <= 1'b1;
							samp_start_q <= 1'b1;
							state_q <= 7'd2;
						end
						else
							hash_lane_q <= hash_lane_q + 1'b1;
					end
				7'd7:
					if (mem_mul_ready) begin
						scatter_index_q <= 1'sb0;
						state_q <= 7'd9;
					end
					else
						state_q <= 7'd8;
				7'd8:
					if (mem_mul_ready) begin
						scatter_index_q <= 1'sb0;
						state_q <= 7'd9;
					end
				7'd9: state_q <= (DENSE_SUPPORT ? 7'd11 : 7'd10);
				7'd10:
					if (samp_idx_rvalid[0]) begin
						scatter_value_q <= samp_idx_rdata_flat[LOGN - 1:0];
						state_q <= 7'd11;
					end
				7'd11:
					if ((DENSE_SUPPORT ? dense_last : mem_seq_rvalid)) begin
						slot_valid_q[3'd1] <= 1'b1;
						slot_owner_q[3'd1] <= 3'd0;
						xor_addr_q <= 1'sb0;
						if (product_valid_q || mul_done) begin
							pc_q <= 3'd5;
							state_q <= 7'd14;
						end
						else begin
							pc_q <= 3'd4;
							state_q <= 7'd13;
						end
					end
				7'd12:
					if (mul_issue_ready) begin
						slot_owner_q[3'd0] <= 3'd3;
						slot_owner_q[3'd3] <= 3'd3;
						mul_start_q <= 1'b1;
						state_q <= 7'd13;
					end
				7'd13:
					if (mul_done) begin
						slot_owner_q[3'd0] <= 3'd0;
						slot_owner_q[3'd3] <= 3'd0;
						slot_valid_q[3'd3] <= 1'b1;
						product_valid_q <= 1'b1;
						if (u_stream_seen_q) begin
							slot_valid_q[3'd2] <= 1'b1;
							pc_q <= 3'd6;
							kg_early_mul_q <= 1'b0;
							state_q <= (!rebuild_q ? 7'd17 : (COPY_MUL_OVERLAP ? 7'd50 : 7'd65));
						end
						else begin
							pc_q <= 3'd5;
							xor_addr_q <= 1'sb0;
							state_q <= 7'd14;
						end
					end
					else if (pk_stream_write)
						xor_addr_q <= xor_addr_q + 1'b1;
				7'd14:
					if (xor_issue_ready) begin
						slot_owner_q[3'd1] <= 3'd2;
						slot_owner_q[3'd3] <= 3'd2;
						slot_owner_q[3'd2] <= 3'd2;
						state_q <= 7'd15;
					end
				7'd15: state_q <= 7'd16;
				7'd16:
					if (mem_seq_rvalid && result_ram_rvalid) begin
						if (xor_addr_q == 138) begin
							slot_valid_q[3'd2] <= 1'b1;
							slot_owner_q[3'd1] <= 3'd0;
							slot_owner_q[3'd3] <= 3'd0;
							slot_owner_q[3'd2] <= 3'd0;
							pc_q <= 3'd6;
							kg_early_mul_q <= 1'b0;
							state_q <= (!rebuild_q ? 7'd17 : (COPY_MUL_OVERLAP ? 7'd50 : 7'd65));
						end
						else
							xor_addr_q <= xor_addr_q + 1'b1;
					end
				7'd18:
					if (sp_sq_valid) begin
						case (hash_lane_q)
						    0: hash_ek_q[0+:64] <= sp_sq_data;
						    1: hash_ek_q[64+:64] <= sp_sq_data;
						    2: hash_ek_q[128+:64] <= sp_sq_data;
						    3: hash_ek_q[192+:64] <= sp_sq_data;
						    default: ;
						endcase
						if (hash_lane_q == 3) begin
							enc_msg_beat_q <= 1'sb0;
							hash_lane_q <= 1'sb0;
							sp_start_q <= 1'b1;
							state_q <= 7'd19;
						end
						else
							hash_lane_q <= hash_lane_q + 1'b1;
					end
				7'd19:
					if (sp_sq_valid) begin
						case (hash_lane_q)
						    0: k_theta_q[0+:64] <= sp_sq_data;
						    1: k_theta_q[64+:64] <= sp_sq_data;
						    2: k_theta_q[128+:64] <= sp_sq_data;
						    3: k_theta_q[192+:64] <= sp_sq_data;
						    4: k_theta_q[256+:64] <= sp_sq_data;
						    5: k_theta_q[320+:64] <= sp_sq_data;
						    6: k_theta_q[384+:64] <= sp_sq_data;
						    7: k_theta_q[448+:64] <= sp_sq_data;
						    default: ;
						endcase
						if (hash_lane_q == 7) begin
							enc_msg_beat_q <= 1'sb0;
							hash_lane_q <= 1'sb0;
							slot_owner_q[3'd0] <= (dec_h_ready_q || retain_rebuilt_h ? 3'd0 : 3'd4);
							sp_start_q <= !dec_h_ready_q;
							if (rng_normal || (dec_reenc_q && !dec_h_ready_q)) begin
								rng_reenc_q <= !rng_normal;
								rng_capture_q <= 1'b1;
								samp_start_q <= tap_r2;
								rng_r2_done_q <= 1'b0;
								codec_addr_q <= 1'sb0;
								codec_done_q <= 1'b0;
								codec_input_pending_q <= 1'b1;
								codec_start_q <= 1'b1;
								slot_owner_q[3'd5] <= 3'd2;
								state_q <= 7'd63;
							end
							else
								state_q <= 7'd20;
						end
						else
							hash_lane_q <= hash_lane_q + 1'b1;
					end
				7'd63: begin
					if (((((((EARLY_R2_MUL && tap_prefill) && rng_r2_done_q) && !enc_early_mul_q) && mem_mul_ready) && !product_valid_q) && !mul_busy) && !mul_outstanding_q) begin
						enc_early_mul_q <= 1'b1;
						slot_owner_q[3'd0] <= 3'd3;
						slot_owner_q[3'd3] <= 3'd3;
						mul_start_q <= 1'b1;
					end
					if (rng_capture_done) begin
						enc_msg_beat_q <= 1'sb0;
						hash_lane_q <= 1'sb0;
						support_id_q <= 0;
						sp_start_q <= !retain_rebuilt_h;
						samp_start_q <= !tap_r2;
						state_q <= (retain_rebuilt_h ? 7'd21 : 7'd20);
					end
				end
				7'd20:
					if (dec_h_ready_q || sp_sq_valid) begin
						if (!hash_lane_q[0] && (hash_lane_q != 9'd276))
							hash_low_q <= sp_sq_data;
						if (dec_h_ready_q || (hash_lane_q == 9'd276)) begin
							dec_h_ready_q <= 1'b0;
							slot_valid_q[3'd0] <= 1'b1;
							slot_owner_q[3'd0] <= 3'd0;
							enc_msg_beat_q <= 1'sb0;
							support_id_q <= 0;
							if (rng_use_replay) begin
								if (samp_done || rng_r2_done_q) begin
									support_raw_hi_q <= previous_raw_q[63:32];
									copy_req_q <= 1'sb0;
									copy_rsp_q <= 1'sb0;
									state_q <= 7'd22;
								end
								else
									state_q <= 7'd21;
							end
							else begin
								codec_addr_q <= 1'sb0;
								codec_done_q <= 1'b0;
								codec_input_pending_q <= 1'b1;
								sp_start_q <= 1'b1;
								samp_start_q <= 1'b1;
								codec_start_q <= 1'b1;
								state_q <= 7'd21;
							end
						end
						else
							hash_lane_q <= hash_lane_q + 1'b1;
					end
				7'd21:
					if (samp_done || (tap_r2 && rng_r2_done_q)) begin
						support_raw_hi_q <= previous_raw_q[63:32];
						copy_req_q <= 1'sb0;
						copy_rsp_q <= 1'sb0;
						state_q <= 7'd22;
					end
				7'd22: begin
					if (!DIRECT_INDEX && (copy_req_q < OMEGA_R))
						copy_req_q <= copy_req_q + 3'd4;
					r2_valid_q <= 1'b1;
					if (codec_done_q) begin
						clear_addr_q <= 1'sb0;
						slot_owner_q[3'd5] <= 3'd2;
						support_id_q <= 1;
						support_sample_done_q <= 1'b0;
						samp_start_q <= 1'b1;
						state_q <= 7'd24;
					end
					else
						state_q <= 7'd23;
				end
				7'd23:
					if (codec_done_q) begin
						clear_addr_q <= 1'sb0;
						slot_owner_q[3'd5] <= 3'd2;
						support_id_q <= 1;
						support_sample_done_q <= 1'b0;
						samp_start_q <= 1'b1;
						state_q <= 7'd24;
					end
				7'd24: begin
					if ((((!enc_early_mul_q && r2_valid_q) && mem_mul_ready) && !mul_busy) && !mul_outstanding_q) begin
						enc_early_mul_q <= 1'b1;
						slot_owner_q[3'd0] <= 3'd3;
						slot_owner_q[3'd3] <= 3'd3;
						mul_start_q <= 1'b1;
					end
					if (samp_done)
						support_sample_done_q <= 1'b1;
					if (support_sample_done_q || samp_done) begin
						support_replay_word_q <= SUPPORT_HALF_WORD;
						scatter_index_q <= 1'sb0;
						state_q <= 7'd26;
					end
					else
						state_q <= 7'd25;
				end
				7'd25:
					if (samp_done) begin
						support_sample_done_q <= 1'b1;
						support_replay_word_q <= SUPPORT_HALF_WORD;
						scatter_index_q <= 1'sb0;
						state_q <= 7'd26;
					end
				7'd26: state_q <= (DENSE_SUPPORT ? 7'd28 : 7'd27);
				7'd27:
					if (samp_idx_rvalid[0]) begin
						scatter_value_q <= samp_idx_rdata_flat[LOGN - 1:0];
						state_q <= 7'd28;
					end
				7'd28:
					if ((DENSE_SUPPORT ? dense_last : mem_seq_rvalid)) begin
						slot_valid_q[3'd5] <= 1'b1;
						slot_owner_q[3'd5] <= 3'd0;
						clear_addr_q <= 1'sb0;
						slot_owner_q[3'd1] <= 3'd2;
						support_id_q <= 2;
						support_sample_done_q <= 1'b0;
						samp_start_q <= 1'b1;
						state_q <= 7'd29;
					end
				7'd29: begin
					if (samp_done)
						support_sample_done_q <= 1'b1;
					if (support_sample_done_q || samp_done)
						state_q <= 7'd31;
					else
						state_q <= 7'd30;
				end
				7'd30:
					if (samp_done) begin
						support_sample_done_q <= 1'b1;
						state_q <= 7'd31;
					end
				7'd31:
					if (sp_done || rng_use_replay) begin
						scatter_index_q <= 1'sb0;
						if (direct_r1) begin
							slot_owner_q[3'd1] <= 3'd0;
							enc_mul_phase_q <= 1'b0;
							xor_addr_q <= 1'sb0;
							state_q <= 7'd36;
						end
						else
							state_q <= 7'd32;
					end
				7'd32: state_q <= (DENSE_SUPPORT ? 7'd34 : 7'd33);
				7'd33:
					if (samp_idx_rvalid[0]) begin
						scatter_value_q <= samp_idx_rdata_flat[LOGN - 1:0];
						state_q <= 7'd34;
					end
				7'd34:
					if ((DENSE_SUPPORT ? dense_last : mem_seq_rvalid)) begin
						slot_valid_q[3'd1] <= 1'b1;
						slot_owner_q[3'd1] <= 3'd0;
						enc_mul_phase_q <= 1'b0;
						xor_addr_q <= 1'sb0;
						if (product_valid_q || mul_done)
							state_q <= 7'd37;
						else
							state_q <= 7'd36;
					end
				7'd35:
					if (enc_mul_issue_ready) begin
						slot_owner_q[enc_mul_source] <= 3'd3;
						slot_owner_q[3'd3] <= 3'd3;
						mul_start_q <= 1'b1;
						state_q <= 7'd36;
					end
				7'd36:
					if (mul_done) begin
						slot_owner_q[enc_mul_source] <= 3'd0;
						slot_owner_q[3'd3] <= 3'd0;
						slot_valid_q[3'd3] <= 1'b1;
						product_valid_q <= 1'b1;
						if (!enc_mul_phase_q && u_stream_seen_q) begin
							slot_valid_q[3'd2] <= 1'b1;
							product_valid_q <= 1'b0;
							enc_early_mul_q <= 1'b0;
							enc_mul_phase_q <= 1'b1;
							slot_owner_q[3'd4] <= 3'd2;
							state_q <= 7'd40;
						end
						else if (fo_v_retire) begin
							slot_owner_q[3'd6] <= 3'd0;
							state_q <= 7'd48;
						end
						else begin
							xor_addr_q <= 1'sb0;
							if (!enc_mul_phase_q)
								state_q <= 7'd37;
							else
								state_q <= (FOLD_DENSE_ERROR ? 7'd45 : 7'd42);
						end
					end
					else if (pk_stream_write || fo_v_fire)
						xor_addr_q <= xor_addr_q + 1'b1;
				7'd37:
					if (enc_u_issue_ready) begin
						slot_owner_q[3'd1] <= 3'd2;
						slot_owner_q[3'd3] <= 3'd2;
						slot_owner_q[3'd2] <= 3'd2;
						state_q <= 7'd38;
					end
				7'd38: state_q <= 7'd39;
				7'd39:
					if (mem_seq_rvalid && result_ram_rvalid) begin
						if ((op_mode_q == 2'd2) && dec_reenc_q) begin
							if (!mem_compare_rvalid)
								$error("Missing original-u compare response");
							if (!FO_PIPELINE)
								fo_mismatch_q <= fo_mismatch_q | ((mem_seq_rdata ^ result_ram_rdata) != mem_compare_rdata);
						end
						if (xor_addr_q == 138) begin
							slot_valid_q[3'd2] <= 1'b1;
							slot_owner_q[3'd1] <= 3'd0;
							slot_owner_q[3'd3] <= 3'd0;
							slot_owner_q[3'd2] <= 3'd0;
							product_valid_q <= 1'b0;
							enc_early_mul_q <= 1'b0;
							enc_mul_phase_q <= 1'b1;
							slot_owner_q[3'd4] <= 3'd2;
							state_q <= 7'd40;
						end
						else
							xor_addr_q <= xor_addr_q + 1'b1;
					end
				7'd40: begin
					xor_addr_q <= 1'sb0;
					state_q <= 7'd41;
				end
				7'd41:
					if (mem_mul_ready) begin
						slot_owner_q[3'd4] <= 3'd0;
						state_q <= 7'd35;
					end
				7'd42:
					if (enc_pe_issue_ready) begin
						slot_owner_q[3'd5] <= 3'd2;
						slot_owner_q[3'd3] <= 3'd2;
						state_q <= 7'd43;
					end
				7'd43: state_q <= 7'd44;
				7'd44:
					if (mem_seq_rvalid && result_ram_rvalid) begin
						if (xor_addr_q == 138) begin
							slot_owner_q[3'd5] <= 3'd0;
							slot_owner_q[3'd3] <= 3'd0;
							xor_addr_q <= 1'sb0;
							state_q <= 7'd45;
						end
						else
							xor_addr_q <= xor_addr_q + 1'b1;
					end
				7'd45:
					if (enc_v_issue_ready) begin
						slot_owner_q[3'd6] <= 3'd2;
						slot_owner_q[3'd3] <= 3'd2;
						state_q <= 7'd46;
					end
				7'd46: state_q <= 7'd47;
				7'd47:
					if (vector_read_valid && result_ram_rvalid) begin
						if ((op_mode_q == 2'd2) && dec_reenc_q) begin
							if (!mem_compare_rvalid)
								$error("Missing original-v compare response");
							if (!FO_PIPELINE)
								fo_mismatch_q <= fo_mismatch_q | ((mem_seq_rdata ^ result_ram_rdata) != mem_compare_rdata);
						end
						if (xor_addr_q == 8'd137) begin
							slot_owner_q[3'd6] <= 3'd0;
							slot_owner_q[3'd3] <= 3'd0;
							if ((op_mode_q == 2'd2) && dec_reenc_q) begin
								if (!FO_PIPELINE)
									fo_mismatch_q <= fo_mismatch_q | ((mem_seq_rdata ^ result_ram_rdata) != mem_compare_rdata);
								state_q <= 7'd48;
							end
							else
								state_q <= 7'd17;
						end
						else begin
							xor_addr_q <= xor_addr_q + 1'b1;
							if (!vector_aux_pass && !fo_v_stream)
								state_q <= 7'd46;
						end
					end
				7'd48: begin
					k_dec_q <= (fo_mismatch_q || (fo_pending_q && |fo_bad_q) ? k_bar_q : k_theta_q[255:0]);
					state_q <= 7'd17;
				end
				7'd49:
					if (sp_sq_valid) begin
						case (hash_lane_q)
						    0: hash_ek_q[0+:64] <= sp_sq_data;
						    1: hash_ek_q[64+:64] <= sp_sq_data;
						    2: hash_ek_q[128+:64] <= sp_sq_data;
						    3: hash_ek_q[192+:64] <= sp_sq_data;
						    default: ;
						endcase
						if (hash_lane_q == 3) begin
							if (!HASH_MUL_OVERLAP) begin
								slot_owner_q[3'd4] <= 3'd0;
								xor_addr_q <= 1'sb0;
								if (EARLY_REJECT_HASH) begin
									dc_hj_codec_q <= 1'b1;
									dc_hj_done_q <= 1'b0;
									enc_msg_beat_q <= 1'sb0;
									hash_lane_q <= 1'sb0;
									hh_buf_valid_q <= 1'b0;
									hh_next_valid_q <= 1'b0;
									hh_read_pending_q <= 1'b0;
									hh_issue_count_q <= 1'sb0;
									hj_v_prev_q <= 1'sb0;
									sp_start_q <= 1'b1;
								end
								if (product_valid_q || mul_done) begin
									slot_owner_q[3'd2] <= 3'd0;
									state_q <= 7'd56;
								end
								else begin
									slot_owner_q[3'd2] <= 3'd3;
									state_q <= 7'd55;
								end
							end
							else begin
								enc_msg_beat_q <= 1'sb0;
								hash_lane_q <= 1'sb0;
								copy_req_q <= 1'sb0;
								copy_rsp_q <= 1'sb0;
								r2_valid_q <= 1'b0;
								product_valid_q <= 1'b0;
								sp_start_q <= 1'b1;
								samp_start_q <= 1'b1;
								state_q <= 7'd50;
							end
						end
						else
							hash_lane_q <= hash_lane_q + 1'b1;
					end
				7'd50:
					if (COPY_MUL_OVERLAP && rebuild_q)
						state_q <= 7'd65;
					else
						state_q <= 7'd54;
				7'd51:
					if (samp_done) begin
						y_rand_bytes_used_q <= samp_rand_bytes_used;
						copy_req_q <= 1'sb0;
						copy_rsp_q <= 1'sb0;
						state_q <= 7'd52;
					end
				7'd52: begin
					if (!DIRECT_INDEX && (copy_req_q < OMEGA))
						copy_req_q <= copy_req_q + 3'd4;
					r2_valid_q <= 1'b1;
					state_q <= 7'd53;
				end
				7'd53:
					if (sp_done && mem_mul_ready) begin
						product_valid_q <= 1'b0;
						state_q <= 7'd54;
					end
				7'd54:
					if (dc_mul_issue_ready) begin
						slot_owner_q[3'd2] <= 3'd3;
						mul_start_q <= 1'b1;
						if (HASH_MUL_OVERLAP) begin
							slot_owner_q[3'd2] <= 3'd6;
							slot_owner_q[3'd3] <= 3'd4;
							hj_early_done_q <= 1'b0;
							enc_msg_beat_q <= 1'sb0;
							hash_lane_q <= 1'sb0;
							hh_buf_valid_q <= 1'b0;
							hh_next_valid_q <= 1'b0;
							hh_read_pending_q <= 1'b0;
							hh_issue_count_q <= 1'sb0;
							hj_v_prev_q <= 1'sb0;
							sp_start_q <= 1'b1;
							state_q <= 7'd61;
						end
						else begin
							slot_owner_q[3'd2] <= 3'd6;
							slot_owner_q[3'd4] <= 3'd4;
							enc_msg_beat_q <= 1'sb0;
							hash_lane_q <= 1'sb0;
							hh_buf_valid_q <= 1'b0;
							hh_next_valid_q <= 1'b0;
							hh_read_pending_q <= 1'b0;
							hh_issue_count_q <= 1'sb0;
							sp_start_q <= 1'b1;
							state_q <= 7'd49;
						end
					end
				7'd55:
					if (mul_done) begin
						slot_owner_q[3'd2] <= 3'd0;
						if (HASH_MUL_OVERLAP)
							slot_owner_q[3'd3] <= 3'd0;
						product_valid_q <= 1'b1;
						xor_addr_q <= 1'sb0;
						state_q <= 7'd56;
					end
				7'd57: state_q <= 7'd58;
				7'd56, 7'd58:
					if (dec_residual_ready) begin
						slot_owner_q[3'd3] <= 3'd0;
						if (!DIRECT_RESIDUAL) begin
							slot_owner_q[3'd6] <= 3'd2;
							slot_valid_q[3'd6] <= 1'b1;
							product_valid_q <= 1'b0;
						end
						dec_codec_read_addr_q <= 1'sb0;
						dec_codec_word_addr_q <= 1'sb0;
						dec_codec_read_pending_q <= 1'b0;
						dec_codec_input_pending_q <= 1'b0;
						codec_done_q <= 1'b0;
						codec_start_q <= 1'b1;
						if (!HASH_MUL_OVERLAP && !EARLY_REJECT_HASH) begin
							dc_hj_codec_q <= 1'b1;
							dc_hj_done_q <= 1'b0;
							enc_msg_beat_q <= 1'sb0;
							hash_lane_q <= 1'sb0;
							hh_buf_valid_q <= 1'b0;
							hh_next_valid_q <= 1'b0;
							hh_read_pending_q <= 1'b0;
							hh_issue_count_q <= 1'sb0;
							hj_v_prev_q <= 1'sb0;
							sp_start_q <= 1'b1;
						end
						state_q <= 7'd59;
					end
					else if (dc_em_issue_ready) begin
						slot_owner_q[3'd3] <= 3'd2;
						slot_owner_q[3'd6] <= 3'd2;
						state_q <= 7'd57;
					end
					else if (((state_q == 7'd58) && vector_read_valid) && result_ram_rvalid) begin
						xor_addr_q <= xor_addr_q + 1'b1;
						if (!vector_aux_pass)
							state_q <= 7'd57;
					end
				7'd59: state_q <= 7'd60;
				7'd60:
					if (!dec_h_run_q && (codec_done || 1'd0)) begin
						if (DIRECT_RESIDUAL)
							product_valid_q <= 1'b0;
						if (dc_hj_codec_q) begin
							if (dc_hj_done_q || ((sp_sq_valid && sp_sq_ready) && (hash_lane_q == 3)))
								state_q <= 7'd62;
							else
								state_q <= 7'd61;
						end
						else begin
							enc_msg_beat_q <= 1'sb0;
							hash_lane_q <= 1'sb0;
							hh_buf_valid_q <= 1'b0;
							hh_next_valid_q <= 1'b0;
							hh_read_pending_q <= 1'b0;
							hh_issue_count_q <= 1'sb0;
							hj_v_prev_q <= 1'sb0;
							if (HASH_MUL_OVERLAP)
								state_q <= 7'd62;
							else begin
								sp_start_q <= 1'b1;
								state_q <= 7'd61;
							end
						end
					end
				7'd61:
					if (sp_sq_valid) begin
						case (hash_lane_q)
						    0: k_bar_q[0+:64] <= sp_sq_data;
						    1: k_bar_q[64+:64] <= sp_sq_data;
						    2: k_bar_q[128+:64] <= sp_sq_data;
						    3: k_bar_q[192+:64] <= sp_sq_data;
						    default: ;
						endcase
						if (hash_lane_q == 3) begin
							if (HASH_MUL_OVERLAP) begin
								hj_early_done_q <= 1'b1;
								xor_addr_q <= 1'sb0;
								if (product_valid_q || mul_done) begin
									slot_owner_q[3'd2] <= 3'd0;
									slot_owner_q[3'd3] <= 3'd0;
									state_q <= 7'd56;
								end
								else
									state_q <= 7'd55;
							end
							else
								state_q <= 7'd62;
						end
						else
							hash_lane_q <= hash_lane_q + 1'b1;
					end
				7'd62: begin
					dc_hj_codec_q <= 1'b0;
					enc_m_q <= dec_m_q;
					enc_salt_q <= ct_salt_q;
					dec_reenc_q <= 1'b1;
					enc_msg_beat_q <= 1'sb0;
					hash_lane_q <= 1'sb0;
					codec_addr_q <= 1'sb0;
					codec_done_q <= 1'b0;
					sp_start_q <= 1'b1;
					state_q <= 7'd19;
				end
				7'd17:
					if (release_result)
						state_q <= 7'd0;
				default: state_q <= 7'd0;
			endcase
		end
	always @(posedge clk)
		if (((rst_n && kg_x_stream) && kg_stream_run) && sponge_outstanding_q)
			;
	initial if (EARLY_R2_MUL && (((((!DIRECT_INDEX || (R2_CAPTURE_WORDS != 38)) || DEC_H_OVERLAP) || !DENSE_SUPPORT) || !PACK_RESULTS) || 1'd0))
		$fatal(1, "Early R2 multiply needs complete direct-index capture");
	always @(posedge clk)
		if (((rst_n && direct_r1) && !enc_mul_phase_q) && mul_preview_valid)
			;
	initial if (!HQC51_BASELINE || !DIRECT_INDEX)
		$fatal(1, "Parallel H needs the v5.1 direct-index flow");
	always @(posedge clk)
		if (rst_n && kg_h_sq_valid) begin
			if ((hash_lane_q[0] || kg_h_sq_two) || (hash_lane_q == 9'd276))
				;
		end
	always @(negedge clk)
		if (((rst_n && release_active_q) && release_due) && (state_q != 7'd0))
			;
	reg signed [31:0] mul_age_q;
	reg signed [31:0] mul_groups_q;
	reg signed [31:0] mul_first_q;
	reg signed [31:0] mul_finish_q;
	reg mul_calendar_active_q;
	reg mul_prior_idx_req_q;
	always @(posedge clk)
		if (!rst_n) begin
			mul_calendar_active_q <= 1'b0;
			mul_prior_idx_req_q <= 1'b0;
		end
		else begin : sv2v_autoblock_5
			reg signed [31:0] final_group_edge;
			reg signed [31:0] request_group;
			reg expected_preview;
			mul_prior_idx_req_q <= mul_idx_re;
			if (mul_start_q) begin
				mul_age_q <= 1;
				mul_groups_q <= (sv2v_cast_32_signed(sampler_weight) + 7) / 8;
				final_group_edge = 3 + (153 * (((sv2v_cast_32_signed(sampler_weight) + 7) / 8) - 1));
				mul_first_q <= final_group_edge + 15;
				mul_finish_q <= final_group_edge + 161;
				mul_calendar_active_q <= 1'b1;
			end
			else if (mul_calendar_active_q) begin
				request_group = -1;
				if (mul_age_q == 1)
					request_group = 0;
				else if (((mul_age_q >= 3) && (((mul_age_q - 3) % 153) == 0)) && ((((mul_age_q - 3) / 153) + 1) < mul_groups_q))
					request_group = ((mul_age_q - 3) / 153) + 1;
				expected_preview = (mul_age_q >= mul_first_q) && (mul_age_q < (mul_first_q + 139));
				mul_age_q <= mul_age_q + 1;
				if (mul_done) begin
					mul_calendar_active_q <= 1'b0;
					if ($test$plusargs("profile"))
						$display("HQC51 L8 CALENDAR groups=%0d first=%0d done=%0d", mul_groups_q, mul_first_q, mul_finish_q);
				end
			end
		end
	always @(posedge clk)
		if (rst_n) begin
			if ((COPY_MUL_OVERLAP && rebuild_read) && (rebuild_req_q == 0))
				;
			if (COPY_MUL_OVERLAP && rebuild_valid)
				;
			if ((HQC51_BASELINE && rng_use_replay) && ((state_q == 7'd26) || (state_q == 7'd28)))
				;
			if (rng_capture_done)
				;
			if (tap_prefill && rng_capture_done)
				;
			if (rng_mem_re)
				;
			if (rng_use_replay && (state_q == 7'd31))
				;
			if (fold_error && dense_support_valid)
				;
			if (dc_hj_codec_q) begin
				if (mem_seq_re)
					;
				if (mem_compare_re)
					;
				if (state_q == 7'd62)
					;
			end
			if (DIRECT_RESIDUAL && (state_q == 7'd60))
				;
			if (mem_owner == 3'd6)
				;
			if (vector_aux_pass)
				;
			if (sp_done)
				;
			if (samp_done)
				;
			if (mul_done)
				;
			if ((state_q == 7'd12) && !mul_issue_ready)
				;
			if ((state_q == 7'd14) && !xor_issue_ready)
				;
			if ((state_q == 7'd35) && !enc_mul_issue_ready)
				;
			if (pk_stream_run && u_stream_seen_q) begin
				if (pk_stream_write)
					;
				if (fo_u_stream)
					;
				if (mul_done)
					;
			end
			if (fo_v_retire) begin
				if (mul_done)
					;
			end
			if ((state_q == 7'd37) && !enc_u_issue_ready)
				;
			if ((state_q == 7'd42) && !enc_pe_issue_ready)
				;
			if ((state_q == 7'd45) && !enc_v_issue_ready)
				;
			if ((state_q == 7'd54) && !dc_mul_issue_ready)
				;
			if ((state_q == 7'd56) && !dc_em_issue_ready)
				;
			if ((sampler_type == 1'd1) && samp_done)
				;
			if (((((state_q == 7'd29) || (state_q == 7'd30)) && support_replay_word_q) && samp_rand_valid) && samp_rand_ready)
				;
			if (((((state_q == 7'd18) || (state_q == 7'd49)) && msg_valid) && msg_ready) && (enc_pipe_beat_q == 280))
				;
			if (((((hash_state == 7'd18) || (hash_state == 7'd49)) || (hash_state == 7'd61)) && mem_seq_rvalid) && 1'd0)
				;
			if (((codec_out_valid && codec_out_ready) && (codec_out_keep == 16'hffff)) && !((op_mode_q == 2'd2) && !dec_reenc_q))
				;
			if (enc_mul_phase_q && (state_q == 7'd35))
				;
			if (((hash_state == 7'd61) && msg_valid) && msg_ready) begin
				if (enc_pipe_beat_q == 282)
					;
				if (enc_pipe_beat_q == 558)
					;
				if (enc_pipe_beat_q == 559)
					;
				if (enc_pipe_beat_q == 560)
					;
			end
			if (busy)
				;
			if (((((op_mode_q == 2'd2) && dec_reenc_q) && ((state_q == 7'd39) || (state_q == 7'd47))) && mem_seq_rvalid) && result_ram_rvalid)
				;
			if ((state_q == 7'd0) && ct_valid)
				;
		end
	initial _sv2v_0 = 0;
endmodule
