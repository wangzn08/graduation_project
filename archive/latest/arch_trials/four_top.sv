// hqc_sparse_mul_b128_l8.v
// 作用：按稀疏索引循环移位并异或累加稠密多项式，采用八路 128 位数据通路。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 9c063ac。

(* use_dsp = "no" *) module hqc_sparse_mul_b128_l8 (
	clk,
	rst_n,
	start,
	weight,
	idx_re,
	idx_group,
	idx_rdata,
	idx_rvalid,
	src_re,
	src_row,
	src_rdata,
	src_rvalid,
	result_we,
	result_waddr,
	result_wdata,
	result_preview_valid,
	result_preview_addr,
	stream_result,
	product_re,
	product_we,
	product_raddr,
	product_waddr,
	product_wdata,
	product_rvalid,
	product_rdata,
	busy,
	done
);
	reg _sv2v_0;
	parameter signed [31:0] N = 17669;
	parameter signed [31:0] B = 128;
	parameter signed [31:0] WORDS = 139;
	parameter signed [31:0] LOGN = 15;
	parameter signed [31:0] MAX_W = 75;
	parameter signed [31:0] BANKS = 8;
	parameter [0:0] WINDOW_MODE = 0;
	parameter signed [31:0] READ_AHEAD = 0;
	parameter [0:0] RESIDENT_PRODUCT = 0;
	parameter [0:0] STREAM_RESULT_PORT = 0;
	parameter [0:0] BRAM_ACCUM = 0;
	parameter [0:0] SHARED_FUNNEL = 1;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [6:0] weight;
	output wire idx_re;
	output wire [3:0] idx_group;
	input wire [(BANKS * LOGN) - 1:0] idx_rdata;
	input wire [BANKS - 1:0] idx_rvalid;
	output wire [BANKS - 1:0] src_re;
	output wire [(BANKS * 6) - 1:0] src_row;
	input wire [(BANKS * B) - 1:0] src_rdata;
	input wire [BANKS - 1:0] src_rvalid;
	output wire result_we;
	output wire [7:0] result_waddr;
	output wire [B - 1:0] result_wdata;
	output wire result_preview_valid;
	output wire [7:0] result_preview_addr;
	input wire stream_result;
	input wire product_re;
	input wire product_we;
	input wire [7:0] product_raddr;
	input wire [7:0] product_waddr;
	input wire [B - 1:0] product_wdata;
	output wire product_rvalid;
	output wire [B - 1:0] product_rdata;
	output wire busy;
	output wire done;
	// four_interface.svh
// 作用：将四个逻辑 bank 的访问分配给现有八个物理 bank，按索引组半部取数。
// 迭代：四路单时钟 KEM 实验，接口声明从正式乘法器生成。
    wire [4:0] group4;
    wire [3:0] re4,valid4,iv4;
    wire [5:0] row4[4];
    wire [127:0] data4[4];
    wire [14:0] index4[4];
    reg half_q;
    always @(posedge clk) if(idx_re) half_q<=group4[0];
    assign idx_group=group4[4:1];
    for(genvar k=0;k<4;k++) begin
        assign index4[k]=half_q ? idx_rdata[(3-k)*15+:15] : idx_rdata[(7-k)*15+:15];
        assign iv4[k]=half_q ? idx_rvalid[k+4]:idx_rvalid[k];
        assign src_re[k]=re4[k] && !row4[k][0];
        assign src_re[k+4]=re4[k] && row4[k][0];
        assign src_row[(7-k)*6+:6]={1'b0,row4[k][5:1]};
        assign src_row[(3-k)*6+:6]={1'b0,row4[k][5:1]};
        assign valid4[k]=src_rvalid[k] || src_rvalid[k+4];
        assign data4[k]=src_rvalid[k] ? src_rdata[(7-k)*128+:128] : src_rdata[(3-k)*128+:128];
    end
    hqc_sparse_mul_b128_l4_engine #(.N(N),.B(B),.WORDS(WORDS),.LOGN(LOGN),.MAX_W(MAX_W),
        .WINDOW_MODE(WINDOW_MODE),.READ_AHEAD(READ_AHEAD),.RESIDENT_PRODUCT(RESIDENT_PRODUCT),
        .SHARED_FUNNEL(1)) u_l4(
        .clk,.clk_fast(1'b0),.rst_fast(1'b0),.rst_n,.start,.weight,.idx_re,.idx_group(group4),
        .idx_rdata(index4),.idx_rvalid(iv4),.src_re(re4),.src_row(row4),.src_rdata(data4),
        .src_rvalid(valid4),.result_we,.result_waddr,.result_wdata,.product_re,.product_we,
        .product_raddr,.product_waddr,.product_wdata,.product_rvalid,.product_rdata,
        .preview(result_preview_valid),.preview_addr(result_preview_addr),.stream_result,.busy,.done);
endmodule
