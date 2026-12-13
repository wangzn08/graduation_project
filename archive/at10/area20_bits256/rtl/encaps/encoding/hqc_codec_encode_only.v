// 迭代：HQC v5.1 编码预读 RS 域乘系数与 RM 码字，两级均映射到同步块 ROM。
// hqc_codec_encode_only.v
// 作用：把输入消息经 RS 外码和 RM 内码编码为密文计算所需的码字。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 ca1f5f6。

module hqc_codec_encode_only (
	clk,
	rst_n,
	start,
	in_word,
	in_keep,
	in_valid,
	in_last,
	in_ready,
	out_word,
	out_keep,
	out_valid,
	out_last,
	out_ready,
	busy,
	done
);
	
	parameter [0:0] HQC51 = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [127:0] in_word;
	input wire [15:0] in_keep;
	input wire in_valid;
	input wire in_last;
	output wire in_ready;
	output reg [127:0] out_word;
	output wire [15:0] out_keep;
	output wire out_valid;
	output wire out_last;
	input wire out_ready;
	output wire busy;
	output wire done;
	reg [2:0] state;
    reg [127:0] message_q;
    reg [7:0] parity_q [0:29];
    reg [3:0] byte_q;
    reg [5:0] symbol_q;
    reg [1:0] repeat_q;
    (* rom_style="block" *) reg [239:0] multiples [0:255];
    (* rom_style="block" *) reg [127:0] code [0:255];
    initial begin
        $readmemh("../rtl/data/rs51_products.mem", multiples);
        $readmemh("../rtl/data/rm51_code.mem", code);
    end
    // 第一个地址直接取输入高字节，后续用下一拍的反馈值预取 30 个域乘积。
    reg [239:0] products;
    wire [7:0] product [0:29];
    genvar i;
    generate for(i=0; i<30; i=i+1) begin : g_products
        assign product[i]=products[8*i+:8];
    end endgenerate
    wire [7:0] first_byte=in_keep[15] ? in_word[127:120] : message_q[127:120];
    wire [3:0] next_byte=4'd14-byte_q;
    wire [7:0] feedback=message_q[8*next_byte+:8] ^ parity_q[28] ^ product[29];
    wire [7:0] address=state==1 ? first_byte : feedback;
    // 最后一次 RS 更新与首个 RM 码字同拍。每三次成功传输再预取下一个码字。
    wire [5:0] next_symbol=symbol_q+1'b1;
    wire [7:0] symbol=next_symbol<30 ? parity_q[next_symbol] :
                      next_symbol<46 ? message_q[8*(next_symbol-30)+:8] : 8'd0;
    wire [7:0] rm_address=state==2 ? product[0] : symbol;
    always @(posedge clk) begin
        if((state==1 && in_valid && in_last) || state==2)
            products<=multiples[address];
        if((state==2 && byte_q==15) || (state==3 && out_ready && repeat_q==2))
            out_word<=code[rm_address];
    end
    // synthesis translate_off
    initial if(!HQC51) $fatal(1,"This BRAM encoder uses HQC v5.1 tables");
    // synthesis translate_on
    assign in_ready = state == 3'd1;
	assign out_valid = (state == 3'd3) || (state == 3'd4);
	assign out_keep = (state == 3'd4 ? 16'h0001 : 16'hffff);
	assign out_last = state == 3'd4;
	assign busy = state != 3'd0;
	assign done = state == 3'd5;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			state <= 3'd0;
		else
			case (state)
				3'd0:
					if (start) begin
						byte_q <= 0;
						symbol_q <= 0;
						repeat_q <= 0;
						begin : sv2v_autoblock_3
							reg signed [31:0] i;
							for (i = 0; i < 30; i = i + 1)
								parity_q[i] <= 0;
						end
						state <= 3'd1;
					end
				3'd1:
					if (in_valid) begin
						begin : sv2v_autoblock_4
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								if (in_keep[i])
									message_q[8 * i+:8] <= in_word[8 * i+:8];
						end
						if (in_last)
							state <= 3'd2;
					end
				3'd2: begin
					parity_q[0] <= product[0];
					begin : sv2v_autoblock_5
						reg signed [31:0] i;
						for (i = 1; i < 30; i = i + 1)
							parity_q[i] <= parity_q[i - 1] ^ product[i];
					end
					if (byte_q == 15)
						state <= 3'd3;
					else
						byte_q <= byte_q + 1'b1;
				end
				3'd3:
					if (out_ready) begin
						if (repeat_q == 2) begin
							repeat_q <= 0;
							if (symbol_q == 45)
								state <= 3'd4;
							else
								symbol_q <= symbol_q + 1'b1;
						end
						else
							repeat_q <= repeat_q + 1'b1;
					end
				3'd4:
					if (out_ready)
						state <= 3'd5;
				3'd5: state <= 3'd0;
				default: state <= 3'd0;
			endcase
	
endmodule
