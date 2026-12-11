// prealign_bank.sv
// 作用：按每周期一个 128 位字写入预对齐版本，读端按地址低位选取相位。
// 迭代：乘法器存储对照实验；PHASES=1 为原始字，PHASES=4 带跨字进位。
module prealign_bank #(parameter PHASES=4, parameter PACKED=0)(
    input wire clk, we,
    input wire [6:0] wa, ra,
    input wire [127:0] word_in,
    input wire [2:0] previous_top,
    input wire [1:0] phase,
    output wire [127:0] word_out
);
    wire [130:0] joined = {word_in, previous_top};
    if (PACKED) begin : g_overlap
        (* ram_style="block" *) reg [130:0] mem [0:127];
        reg [130:0] q;
        reg [1:0] shift_q;
        always @(posedge clk) begin
            if (we) mem[wa] <= joined;
            q <= mem[ra];
            shift_q <= 2'd3 - phase;
        end
        assign word_out = q >> shift_q;
    end else begin : g_separate
        wire [127:0] outputs [PHASES];
        for(genvar r=0; r<PHASES; r++) begin : g_bank
            (* ram_style="block" *) reg [127:0] mem [0:127];
            reg [127:0] q;
            always @(posedge clk) begin
                if (we) mem[wa] <= joined[3-r+:128];
                q <= mem[ra];
            end
            assign outputs[r]=q;
        end
        reg [1:0] phase_q;
        always @(posedge clk) phase_q <= phase;
        if(PHASES==1) assign word_out=outputs[0];
        else assign word_out=outputs[phase_q];
    end
endmodule
