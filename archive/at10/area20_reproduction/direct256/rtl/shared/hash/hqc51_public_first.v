// 迭代：写种子前用一拍清空状态并置入 SHAKE 填充。
// 作用：复用同一套 Keccak 状态，先生成公有 h，再按 ready/valid 生成连续秘密 SHAKE 流。
// 迭代：20k LUT 实验串行执行两条流，省去 1600 位备用状态和 1088 位输出暂存。
module hqc51_public_first(
    input wire clk,rst_n,start,take, input wire [255:0] secret_seed,public_seed,
    output wire [4:0] read_lane, input wire [63:0] read_data,
    output reg [4:0] join_round, output wire join_step,join_load,join_clear,
    output wire [1:0] join_lane, output wire [63:0] join_seed,
    output wire valid, output reg h_we,h_done, output reg [7:0] h_addr,
    output reg [127:0] h_data
);
    localparam IDLE=0,LOAD=1,PERMUTE=2,SQUEEZE=3,INIT=4;
    reg [2:0] state;
    reg secret;
    reg [4:0] lane;
    reg [8:0] public_words;
    reg [63:0] low;
    assign read_lane=lane;
    assign join_load=state==LOAD;
    assign join_clear=state==INIT;
    assign join_lane=lane[1:0];
    assign join_step=state==PERMUTE;
    assign join_seed=secret ? secret_seed[64*lane[1:0]+:64] : public_seed[64*lane[1:0]+:64];
    assign valid=secret && state==SQUEEZE;
    always @(posedge clk) begin
        h_we<=0;
        h_done<=0;
        if(!rst_n || start) begin
            state<=rst_n && start ? INIT : IDLE;
            secret<=0; lane<=0; join_round<=0; public_words<=0;
        end else case(state)
            INIT: state<=LOAD;
            LOAD: if(lane==3) begin lane<=0; state<=PERMUTE; end
                  else lane<=lane+1'b1;
            PERMUTE: if(join_round==23) begin join_round<=0; state<=SQUEEZE; end
                     else join_round<=join_round+1'b1;
            SQUEEZE: if(!secret || take) begin
                if(lane==16) begin lane<=0; state<=PERMUTE; end
                else lane<=lane+1'b1;
                if(!secret) begin
                    public_words<=public_words+1'b1;
                    if(public_words==276) begin
                        h_we<=1; h_done<=1; h_addr<=138; h_data<={123'b0,read_data[4:0]};
                        secret<=1; lane<=0; state<=INIT;
                    end else if(public_words[0]) begin
                        h_we<=1; h_addr<=public_words[8:1]; h_data<={read_data,low};
                    end else low<=read_data;
                end
            end
            default: state<=IDLE;
        endcase
    end
endmodule
