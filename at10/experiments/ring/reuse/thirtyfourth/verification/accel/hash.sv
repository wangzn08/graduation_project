// 第 34 轮。对一个组合轮的所有 1,670 个二值输入位比较全部 1,600 个输出。
// 封装和拒绝操作共用该模块。保留吸收选择及 32 个可能的轮号。
module compare_hash(input wire [1599:0] state, input wire [4:0] round_index,
                    input wire permute, input wire [63:0] data, output wire bad);
    wire [1599:0] a,b;
    hqc_keccak_round #(.FUSED_CHI(0),.PACKED_UPDATE(1)) original(state,round_index,a,permute,data);
    vector_round #(.FUSED_CHI(0),.PACKED_UPDATE(1)) fast(state,round_index,b,permute,data);
    assign bad=|(a^b);
endmodule
