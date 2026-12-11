// hqc_vec128_interleaved8.v
// 作用：将向量字分布在八个存储体，服务标量和乘法并行访问。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 b7114f5。

module hqc_vec128_interleaved8 (
	clk,
	rst,
	scalar_slot,
	scalar_addr,
	scalar_we,
	scalar_re,
	scalar_wdata,
	scalar_rdata,
	scalar_rvalid,
	aux_slot,
	aux_addr,
	aux_re,
	aux_rdata,
	aux_rvalid,
	mul_slot,
	mul_re,
	mul_row,
	mul_rdata,
	mul_rvalid
);
	reg _sv2v_0;
	input wire clk;
	input wire rst;
	input wire [2:0] scalar_slot;
	input wire [7:0] scalar_addr;
	input wire scalar_we;
	input wire scalar_re;
	input wire [127:0] scalar_wdata;
	output reg [127:0] scalar_rdata;
	output reg scalar_rvalid;
	input wire [2:0] aux_slot;
	input wire [7:0] aux_addr;
	input wire aux_re;
	output reg [127:0] aux_rdata;
	output reg aux_rvalid;
	input wire [2:0] mul_slot;
	input wire [7:0] mul_re;
	input wire [47:0] mul_row;
	output wire [1023:0] mul_rdata;
	output reg [7:0] mul_rvalid;
	localparam signed [31:0] BANKS = 8;
	localparam signed [31:0] SLOT_ROWS = 18;
	localparam signed [31:0] PHYS_ROWS = 126;
	wire [2:0] scalar_bank;
	wire [2:0] aux_bank;
	wire [6:0] scalar_phys_row;
	wire [6:0] aux_phys_row;
	reg [6:0] mul_phys_row [0:7];
	reg [127:0] scalar_masked_wdata;
	reg [2:0] scalar_bank_q;
	reg [2:0] aux_bank_q;
	reg scalar_rvalid_q;
	reg aux_rvalid_q;
	wire [127:0] scalar_bank_rdata [0:7];
	wire [127:0] port_b_rdata [0:7];
	reg [7:0] port_b_re;
	reg [6:0] port_b_row [0:7];
	wire mul_active;
	function automatic [6:0] slot_base;
		input reg [2:0] slot;
		case (slot)
			3'd0: slot_base = 7'd0;
			3'd1: slot_base = 7'd18;
			3'd2: slot_base = 7'd36;
			3'd3: slot_base = 7'd54;
			3'd4: slot_base = 7'd72;
			3'd5: slot_base = 7'd90;
			default: slot_base = 7'd108;
		endcase
	endfunction
	assign scalar_bank = scalar_addr[2:0];
	assign aux_bank = aux_addr[2:0];
	assign scalar_phys_row = slot_base(scalar_slot) + {2'b00, scalar_addr[7:3]};
	assign aux_phys_row = slot_base(aux_slot) + {2'b00, aux_addr[7:3]};
	assign mul_active = |mul_re;
	always @(*) begin
		if (_sv2v_0)
			;
		scalar_masked_wdata = scalar_wdata;
		if ((scalar_addr == 8'd138) && (scalar_slot != 3'd2))
			scalar_masked_wdata[127:5] = 1'sb0;
		begin : sv2v_autoblock_1
			reg signed [31:0] bank;
			for (bank = 0; bank < BANKS; bank = bank + 1)
				begin
					mul_phys_row[bank] = slot_base(mul_slot) + mul_row[(7 - bank) * 6+:6];
					if (mul_active) begin
						port_b_re[bank] = mul_re[bank];
						port_b_row[bank] = mul_phys_row[bank];
					end
					else begin
						port_b_re[bank] = aux_re && (aux_bank == bank[2:0]);
						port_b_row[bank] = aux_phys_row;
					end
				end
		end
	end
	genvar _gv_bank_1;
	generate
		for (_gv_bank_1 = 0; _gv_bank_1 < BANKS; _gv_bank_1 = _gv_bank_1 + 1) begin : g_bank
			localparam bank = _gv_bank_1;
			wire [127:0] scalar_rdata_q;
			wire [127:0] port_b_rdata_q;
			assign scalar_bank_rdata[bank] = scalar_rdata_q;
			assign port_b_rdata[bank] = port_b_rdata_q;
			assign mul_rdata[(7 - bank) * 128+:128] = port_b_rdata[bank];
			xpm_memory_tdpram #(
				.ADDR_WIDTH_A(7),
				.ADDR_WIDTH_B(7),
				.AUTO_SLEEP_TIME(0),
				.BYTE_WRITE_WIDTH_A(128),
				.BYTE_WRITE_WIDTH_B(128),
				.CLOCKING_MODE("common_clock"),
				.ECC_MODE("no_ecc"),
				.MEMORY_INIT_FILE("none"),
				.MEMORY_INIT_PARAM("0"),
				.MEMORY_OPTIMIZATION("true"),
				.MEMORY_PRIMITIVE("block"),
				.MEMORY_SIZE(16128),
				.MESSAGE_CONTROL(0),
				.READ_DATA_WIDTH_A(128),
				.READ_DATA_WIDTH_B(128),
				.READ_LATENCY_A(1),
				.READ_LATENCY_B(1),
				.READ_RESET_VALUE_A("0"),
				.READ_RESET_VALUE_B("0"),
				.RST_MODE_A("SYNC"),
				.RST_MODE_B("SYNC"),
				.SIM_ASSERT_CHK(0),
				.USE_EMBEDDED_CONSTRAINT(0),
				.USE_MEM_INIT(0),
				.WAKEUP_TIME("disable_sleep"),
				.WRITE_DATA_WIDTH_A(128),
				.WRITE_DATA_WIDTH_B(128),
				.WRITE_MODE_A("read_first"),
				.WRITE_MODE_B("read_first")
			) u_mem(
				.clka(clk),
				.ena((scalar_we || scalar_re) && (scalar_bank == bank[2:0])),
				.wea(scalar_we && (scalar_bank == bank[2:0])),
				.addra(scalar_phys_row),
				.dina(scalar_masked_wdata),
				.injectsbiterra(1'b0),
				.injectdbiterra(1'b0),
				.regcea(1'b1),
				.rsta(1'b0),
				.douta(scalar_rdata_q),
				.sbiterra(),
				.dbiterra(),
				.clkb(clk),
				.enb(port_b_re[bank]),
				.web(1'b0),
				.addrb(port_b_row[bank]),
				.dinb(1'sb0),
				.injectsbiterrb(1'b0),
				.injectdbiterrb(1'b0),
				.regceb(1'b1),
				.rstb(1'b0),
				.doutb(port_b_rdata_q),
				.sbiterrb(),
				.dbiterrb(),
				.sleep(1'b0)
			);
		end
	endgenerate
	always @(posedge clk)
		if (rst) begin
			scalar_bank_q <= 1'sb0;
			aux_bank_q <= 1'sb0;
			scalar_rvalid_q <= 1'b0;
			aux_rvalid_q <= 1'b0;
			mul_rvalid <= 1'sb0;
		end
		else begin
			scalar_bank_q <= scalar_bank;
			aux_bank_q <= aux_bank;
			scalar_rvalid_q <= scalar_re;
			aux_rvalid_q <= aux_re && !mul_active;
			mul_rvalid <= mul_re;
		end
	always @(*) begin
		if (_sv2v_0)
			;
		scalar_rdata = scalar_bank_rdata[scalar_bank_q];
		scalar_rvalid = scalar_rvalid_q;
		aux_rdata = port_b_rdata[aux_bank_q];
		aux_rvalid = aux_rvalid_q;
	end
	always @(posedge clk)
		if (!rst) begin
			if (scalar_we || scalar_re)
				;
			if (aux_re)
				;
			begin : sv2v_autoblock_2
				reg signed [31:0] bank;
				for (bank = 0; bank < BANKS; bank = bank + 1)
					if (mul_re[bank])
						;
			end
		end
	initial _sv2v_0 = 0;
endmodule
