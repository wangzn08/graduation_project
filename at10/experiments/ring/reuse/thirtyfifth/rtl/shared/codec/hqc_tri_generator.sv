// 迭代 9：三档共用的 RS 编码生成多项式 ROM，按 v5.1 参考头文件生成。
// 第三十五轮 LUT 版。低六位索引 INIT，高两位选页，保持纯组合输出。
module hqc_tri_generator(input wire [1:0] mode, input wire [5:0] idx, output wire [7:0] coeff);
    localparam [511:0] PAGE_0 = {
        64'h000000003462ae14, 64'h000000002bdf91ff, 64'h0000000000b9a06c, 64'h00000000272cfbba,
        64'h0000000025b025d1, 64'h000000000cc65a50, 64'h0000000008868f69, 64'h000000002bcf4f32
    };
    localparam [511:0] PAGE_1 = {
        64'h00000000ae34fc16, 64'h000000002865a520, 64'h000000001885aba3, 64'h00000000ea9178cf,
        64'h0000000045a27de9, 64'h00000000aec484ca, 64'h00000000eec69518, 64'h00000000106ef334
    };
    localparam [511:0] PAGE_2 = {
        64'h0361cbaf8f961512, 64'h0227c335176cfce2, 64'h01dd52361cf7b67d, 64'h027ff92b5fab2868,
        64'h010db681f28237e2, 64'h0177eff20c760058, 64'h00a89e82b24dee07, 64'h012e154c496144f7
    };
    wire [7:0] bank[0:3];
    assign bank[3] = 0;
    for(genvar i=0; i<8; i=i+1) begin: lane
        LUT6 #(.INIT(PAGE_0[64*i+:64])) cell_0(
            .I0(idx[0]),.I1(idx[1]),.I2(idx[2]),.I3(idx[3]),
            .I4(idx[4]),.I5(idx[5]),.O(bank[0][i]));
        LUT6 #(.INIT(PAGE_1[64*i+:64])) cell_1(
            .I0(idx[0]),.I1(idx[1]),.I2(idx[2]),.I3(idx[3]),
            .I4(idx[4]),.I5(idx[5]),.O(bank[1][i]));
        LUT6 #(.INIT(PAGE_2[64*i+:64])) cell_2(
            .I0(idx[0]),.I1(idx[1]),.I2(idx[2]),.I3(idx[3]),
            .I4(idx[4]),.I5(idx[5]),.O(bank[2][i]));
    end
    assign coeff = bank[mode];
endmodule
