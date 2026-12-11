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
