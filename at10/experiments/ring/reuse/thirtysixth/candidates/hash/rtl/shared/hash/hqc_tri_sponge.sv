// 第三十六轮。挤出阶段复用 χ 的速率区 LUT 读取下一字，首字直接送出。
// 作用：三档 KEM 共用的 SHAKE256 / SHA3-256 / SHA3-512，64 位小端流。
// 第三十三轮：一份轮函数逐拍执行 24 轮。last 拍仅含 size 个低字节（0 到 7），高位补零。
// 第三十四轮。逐通道使能。将吸收异或与轮置换输出放在同一 LUT，末端填充单独处理。
module hqc_tri_sponge (
    input wire clk, rst_n, start, shake, wide,
    input wire valid, last, input wire [2:0] size, input wire [63:0] data,
    output wire ready, avail, output wire [63:0] word, input wire take
);
    localparam IDLE=0, ABSORB=1, ROUND=2, SQUEEZE=3;
    reg [1:0] phase;
    reg [4:0] lane, limit, round_no;
    reg final_block;
    reg [7:0] pad;
    reg [1599:0] lanes;
    wire [1599:0] transformed;
    wire [63:0] suffix = last ? ({56'b0,pad} << {size,3'b0}) : 0;
    // 挤出时仅使用轮函数的吸收支路。输入异或零，transformed 的前 17 字即原状态。
    wire [63:0] injection = phase==SQUEEZE ? 64'd0 :
        data ^ suffix ^ ((last && lane==limit) ? 64'h8000000000000000 : 0);
    hqc_keccak_round #(.FUSED_CHI(0),.PACKED_UPDATE(1)) core (
        .state_in(lanes), .round_index(round_no), .state_out(transformed),
        .permute(phase==ROUND), .absorb_data(injection)
    );
    assign ready = phase==ABSORB;
    assign avail = phase==SQUEEZE;

    // 前一字握手时预读后继字。分组依次覆盖 1..4、5..8、9..12 和 13..16。
    // 读口与轮写回互斥。停顿时同时保持选择和数据，重新进入挤出时首字旁路。
    wire [255:0] fetch;
    reg [255:0] prefetched;
    reg [1:0] group_q;
    for(genvar g=0;g<4;g=g+1) begin: read_group
        wire [63:0] first = transformed[64*(4*g+1)+:64];
        wire [63:0] second = transformed[64*(4*g+2)+:64];
        wire [63:0] third = transformed[64*(4*g+3)+:64];
        wire [63:0] fourth = transformed[64*(4*g+4)+:64];
`ifdef SYNTHESIS
        for(genvar z=0;z<64;z=z+1) begin: read_bit
            wire lo, hi;
            MUXF7 low_pair (.I0(first[z]), .I1(second[z]), .S(lane[0]), .O(lo));
            MUXF7 high_pair(.I0(third[z]), .I1(fourth[z]), .S(lane[0]), .O(hi));
            MUXF8 pair_mux (.I0(lo), .I1(hi), .S(lane[1]), .O(fetch[64*g+z]));
        end
`else
        wire [255:0] choices = {fourth, third, second, first};
        assign fetch[64*g+:64] = choices[64*lane[1:0]+:64];
`endif
    end
    always @(posedge clk) if(avail && take) begin
        prefetched <= fetch;
        group_q <= lane[3:2];
    end
    assign word = lane==0 ? lanes[63:0] : prefetched[64*group_q+:64];
    for(genvar k=0;k<25;k=k+1) begin: write_lane
        always @(posedge clk) begin
            if(start) lanes[64*k+:64] <= 0;
            else if(phase==ROUND || (phase==ABSORB && valid && lane==k))
                lanes[64*k+:64] <= transformed[64*k+:64];
            else if((k==8 || k==16) && phase==ABSORB && valid && last && limit==k)
                lanes[64*k+63] <= ~lanes[64*k+63];
        end
    end
    always @(posedge clk) begin
        if(!rst_n) phase <= IDLE;
        else if(start) begin
            phase <= ABSORB;
            lane <= 0;
            limit <= wide ? 8 : 16;
            pad <= shake ? 8'h1f : 8'h06;
            final_block <= 0;
        end else case(phase)
            ABSORB: if(valid) begin
                if(last || lane==limit) begin
                    phase <= ROUND;
                    round_no <= 0;
                    final_block <= last;
                end else lane <= lane+1'b1;
            end
            ROUND: begin
                round_no <= round_no+1'b1;
                if(round_no==23) begin
                    lane <= 0;
                    phase <= final_block ? SQUEEZE : ABSORB;
                end
            end
            SQUEEZE: if(take) begin
                if(lane==limit) begin phase <= ROUND; round_no <= 0; end
                else lane <= lane+1'b1;
            end
            default: phase <= IDLE;
        endcase
    end
endmodule
