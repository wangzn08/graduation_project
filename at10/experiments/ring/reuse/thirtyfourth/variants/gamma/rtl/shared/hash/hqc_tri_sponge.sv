// 三版。输出多路器只从速率区的十七个字中选择。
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
    hqc_keccak_round #(.FUSED_CHI(0),.PACKED_UPDATE(1)) core (
        .state_in(lanes), .round_index(round_no), .state_out(transformed),
        .permute(phase==ROUND), .absorb_data(data ^ suffix ^
            ((last && lane==limit) ? 64'h8000000000000000 : 0))
    );
    assign ready = phase==ABSORB;
    assign avail = phase==SQUEEZE;
    assign word = lane[4] ? lanes[1087:1024] : lanes[64*lane[3:0]+:64];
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
