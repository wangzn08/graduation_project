// 第十四轮：GF(256) 逆元表。零分母对应零修正。
// 第三十五轮 LUT 版。低六位索引 INIT，高两位选页，保持纯组合输出。
module hqc_rs_inverse(input wire [7:0] value,output wire [7:0] result);
    localparam [511:0] PAGE_0 = {
        64'h2114c5c8dc16f99c, 64'h59daa1be7dc9ebf8, 64'h3f79504bd6677548, 64'hf3341c1d979310e8,
        64'he82906e75fbc0754, 64'h1a4b28325e83c20c, 64'h39d4c207d2ac8278, 64'hfa3209b816b8e6d6
    };
    localparam [511:0] PAGE_1 = {
        64'hf56e2d2c28c94542, 64'h26010b9a781b52ca, 64'h33e3d1646ea167fe, 64'h27f7bd4b9b821867,
        64'h20c18816239bc493, 64'h09ae0b67a2f7335f, 64'ha946baef86c80d0e, 64'h502ffe9cd0c5edfd
    };
    localparam [511:0] PAGE_2 = {
        64'h730a7239fc71df59, 64'h84eafacb309b18a6, 64'h3deaa167118ed066, 64'hbcf44423b6955ff6,
        64'h3a4d1ab7fd3b4b46, 64'hff2d3156264996d6, 64'hc60cfd1d85a733f7, 64'h99bc205954085d25
    };
    localparam [511:0] PAGE_3 = {
        64'h1b808cdd7ff4e178, 64'h55313e5cacf9a470, 64'h0c1e8889a0cde34e, 64'ha70df40579213430,
        64'hb79553eab2a57197, 64'h97a856f61d16eae4, 64'h2063ce7c82ef969d, 64'h55439ccb9a3a178d
    };
    wire [7:0] bank[0:3];
    for(genvar i=0; i<8; i=i+1) begin: lane
        LUT6 #(.INIT(PAGE_0[64*i+:64])) cell_0(
            .I0(value[0]),.I1(value[1]),.I2(value[2]),.I3(value[3]),
            .I4(value[4]),.I5(value[5]),.O(bank[0][i]));
        LUT6 #(.INIT(PAGE_1[64*i+:64])) cell_1(
            .I0(value[0]),.I1(value[1]),.I2(value[2]),.I3(value[3]),
            .I4(value[4]),.I5(value[5]),.O(bank[1][i]));
        LUT6 #(.INIT(PAGE_2[64*i+:64])) cell_2(
            .I0(value[0]),.I1(value[1]),.I2(value[2]),.I3(value[3]),
            .I4(value[4]),.I5(value[5]),.O(bank[2][i]));
        LUT6 #(.INIT(PAGE_3[64*i+:64])) cell_3(
            .I0(value[0]),.I1(value[1]),.I2(value[2]),.I3(value[3]),
            .I4(value[4]),.I5(value[5]),.O(bank[3][i]));
    end
    assign result = bank[value[7:6]];
endmodule
