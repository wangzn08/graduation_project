// HQC-128 systematic RS(46,16), then three repeated RM(1,7) words per byte.
// Dedicated encoding path: no decoder FSM, FHT or decoder coefficient RAM.
module hqc_codec_encode_only #(
    parameter bit HQC51 = 0
) (
    input logic clk,rst_n,start,
    input logic [127:0] in_word,
    input logic [15:0] in_keep,
    input logic in_valid,in_last,
    output wire in_ready,
    output logic [127:0] out_word,
    output wire [15:0] out_keep,
    output wire out_valid,out_last,
    input logic out_ready,
    output wire busy,done
);
    localparam logic [7:0] GENERATOR_50[0:29]='{
        89,69,153,116,176,117,111,75,73,233,242,233,65,210,21,
        139,103,173,67,118,105,210,174,110,74,69,228,82,255,181};
    localparam logic [7:0] GENERATOR_51[0:29]='{
        74,81,224,114,221,115,110,88,91,151,139,151,84,184,21,
        242,97,199,87,113,104,184,197,111,89,81,156,71,128,217};
    localparam logic [7:0] REDUCTION=HQC51 ? 8'h1b : 8'h1d;
    // v5.1 complements the first three RM coordinate functions.
    localparam logic [6:0] RM_COORD_XOR=HQC51 ? 7'h07 : 7'h00;
    typedef enum logic [2:0] {IDLE,INPUT_WORD,PARITY,STREAM,TAIL,FINISH} state_t;
    state_t state;
    logic [127:0] message_q;
    logic [7:0] parity_q[0:29];
    logic [3:0] byte_q;
    logic [5:0] symbol_q;
    logic [1:0] repeat_q;
    wire [7:0] operand=message_q[8*(15-int'(byte_q)) +:8]^parity_q[29];
    wire [7:0] encoded_symbol=symbol_q<30 ? parity_q[symbol_q] : message_q[8*(int'(symbol_q)-30) +:8];
    wire [7:0] product[0:29];
    function automatic logic [7:0] mask(input logic [7:0] c,input int bit_id);
        logic [7:0] column;
        begin
            column=c;
            for(int i=0;i<8;i++) begin
                mask[i]=column[bit_id];
                column={column[6:0],1'b0}^(REDUCTION & {8{column[7]}});
            end
        end
    endfunction
    for(genvar c=0;c<30;c++) begin : g_constant
        for(genvar b=0;b<8;b++) begin : g_bit
            localparam logic [7:0] M=mask(HQC51 ? GENERATOR_51[c] : GENERATOR_50[c],b);
            assign product[c][b]=^(operand&M);
        end
    end
    always_comb begin
        out_word=0;
        if(state==STREAM)
            for(int bit_id=0;bit_id<128;bit_id++)
                out_word[bit_id]=encoded_symbol[7] ^ ^(encoded_symbol[6:0] & (7'(bit_id) ^ RM_COORD_XOR));
    end
    assign in_ready=state==INPUT_WORD;
    assign out_valid=state==STREAM || state==TAIL;
    assign out_keep=state==TAIL ? 16'h0001 : 16'hffff;
    assign out_last=state==TAIL;
    assign busy=state!=IDLE;
    assign done=state==FINISH;
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) state<=IDLE;
        else case(state)
            IDLE: if(start) begin
                byte_q<=0; symbol_q<=0; repeat_q<=0;
                for(int i=0;i<30;i++) parity_q[i]<=0;
                state<=INPUT_WORD;
            end
            INPUT_WORD: if(in_valid) begin
                for(int i=0;i<16;i++) if(in_keep[i]) message_q[8*i +:8]<=in_word[8*i +:8];
                if(in_last) state<=PARITY;
            end
            PARITY: begin
                parity_q[0]<=product[0];
                for(int i=1;i<30;i++) parity_q[i]<=parity_q[i-1]^product[i];
                if(byte_q==15) state<=STREAM; else byte_q<=byte_q+1'b1;
            end
            STREAM: if(out_ready) begin
                if(repeat_q==2) begin
                    repeat_q<=0;
                    if(symbol_q==45) state<=TAIL; else symbol_q<=symbol_q+1'b1;
                end else repeat_q<=repeat_q+1'b1;
            end
            TAIL: if(out_ready) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
endmodule
