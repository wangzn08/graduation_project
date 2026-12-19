// 作用：三档 KEM 共用的 SHAKE256 / SHA3-256 / SHA3-512，64 位小端流。
// 第三十三轮：一份轮函数逐拍执行 24 轮。last 拍仅含 size 个低字节（0 到 7），高位补零。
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
    hqc_keccak_round #(.FUSED_CHI(0),.PACKED_UPDATE(0)) core (
        .state_in(lanes), .round_index(round_no), .state_out(transformed),
        .permute(1'b1), .absorb_data(64'b0)
    );
    assign ready = phase==ABSORB;
    assign avail = phase==SQUEEZE;
    assign word = lanes[64*lane+:64];
    always @(posedge clk) begin
        if(!rst_n) phase <= IDLE;
        else if(start) begin
            phase <= ABSORB;
            lanes <= 0;
            lane <= 0;
            limit <= wide ? 8 : 16;
            pad <= shake ? 8'h1f : 8'h06;
            final_block <= 0;
        end else case(phase)
            ABSORB: if(valid) begin
                lanes[64*lane+:64] <= word ^ data ^ suffix ^
                    ((last && lane==limit) ? 64'h8000000000000000 : 0);
                if(last && lane!=limit) lanes[64*limit+63] <= ~lanes[64*limit+63];
                if(last || lane==limit) begin
                    phase <= ROUND;
                    round_no <= 0;
                    final_block <= last;
                end else lane <= lane+1'b1;
            end
            ROUND: begin
                lanes <= transformed;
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
