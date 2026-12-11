// 作用：在独立布线中纳入共享向量 RAM 已有的主时钟输出寄存器，测量其到快时钟输入的路径。
// 迭代：仅作边界时序检查；实际 KEM 由 hqc_vec128_sdp_bridge 的 mul_data 寄存器驱动。
module hqc_ring512_boundary(
    input wire clk,clk_fast,rst_n,start,input wire [6:0] weight,
    output wire idx_re,output wire [3:0] idx_group,input wire [119:0] idx_rdata,
    input wire [7:0] idx_rvalid,output wire [7:0] src_re,output wire [47:0] src_row,
    input wire [1023:0] src_rdata,input wire [7:0] src_rvalid,
    output wire result_we,output wire [7:0] result_waddr,output wire [127:0] result_wdata,
    output wire result_preview_valid,output wire [7:0] result_preview_addr,
    input wire stream_result,product_re,product_we,input wire [7:0] product_raddr,product_waddr,
    input wire [127:0] product_wdata,output wire product_rvalid,output wire [127:0] product_rdata,
    output wire busy,done
);
    reg [1023:0] launched;
    for(genvar b=0;b<8;b++) begin : g_launch
        always @(posedge clk) if(src_rvalid[b])
            launched[(7-b)*128+:128]<=src_rdata[(7-b)*128+:128];
    end
    hqc_mul_wide #(.FOLD512(2)) u_mul(.src_rdata(launched),.*);
endmodule
