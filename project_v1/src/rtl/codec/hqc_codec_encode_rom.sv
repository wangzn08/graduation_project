// HQC-128 systematic RS(46,16), then three repeated RM(1,7) words per byte.
// Dedicated encoding path: no decoder FSM, FHT or decoder coefficient RAM.
module hqc_codec_encode_rom (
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
    localparam logic [7:0] GENERATOR[0:29]='{
        89,69,153,116,176,117,111,75,73,233,242,233,65,210,21,
        139,103,173,67,118,105,210,174,110,74,69,228,82,255,181};
    typedef enum logic [2:0] {IDLE,INPUT_WORD,PARITY,STREAM,TAIL,FINISH} state_t;
    state_t state;
    logic [127:0] message_q;
    logic [7:0] parity_q[0:29];
    logic [3:0] byte_q;
    logic [5:0] symbol_q;
    logic [1:0] repeat_q;
    logic [7:0] operand_q,boundary_q[0:2];
    logic [1:0] issue_group_q,tag_group_q;
    logic pending_q,issue_done_q,last_q;
    wire [7:0] product[0:7];
    wire [7:0] feedback=parity_q[28]^product[5];
    wire [7:0] operand=pending_q && tag_group_q==3 ?
        message_q[8*(15-int'(byte_q)) +:8]^feedback:operand_q;
    wire [7:0] encoded_symbol=symbol_q<30 ? parity_q[symbol_q] : message_q[8*(int'(symbol_q)-30) +:8];
    function automatic [7:0] gf_product(input logic [7:0] a,b);
        logic [7:0] value,x;
        value=0; x=a;
        for(int bitpos=0;bitpos<8;bitpos++) begin
            if(b[bitpos]) value^=x;
            x={x[6:0],1'b0}^(8'h1d & {8{x[7]}});
        end
        return value;
    endfunction
    for(genvar bank=0;bank<4;bank++) begin : g_rom
        (* rom_style="block" *) logic [7:0] table_q[0:2047];
        logic [7:0] first_q,second_q;
        initial for(int address=0;address<2048;address++) begin
            int coefficient;
            coefficient=(address%4)*8+2*bank+(address/1024);
            table_q[address]=coefficient<30 ? gf_product(8'(address/4),GENERATOR[coefficient]):8'd0;
        end
        always_ff @(posedge clk) if(state==PARITY && !issue_done_q) begin
            first_q<=table_q[{1'b0,operand,issue_group_q}];
            second_q<=table_q[{1'b1,operand,issue_group_q}];
        end
        assign product[2*bank]=first_q;
        assign product[2*bank+1]=second_q;
    end
    always_comb begin
        out_word=0;
        if(state==STREAM)
            for(int bit_id=0;bit_id<128;bit_id++)
                out_word[bit_id]=encoded_symbol[7] ^ ^(encoded_symbol[6:0]&7'(bit_id));
    end
    assign in_ready=state==INPUT_WORD;
    assign out_valid=state==STREAM || state==TAIL;
    assign out_keep=state==TAIL ? 16'h0001 : 16'hffff;
    assign out_last=state==TAIL;
    assign busy=state!=IDLE;
    assign done=state==FINISH;
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin state<=IDLE; pending_q<=0; issue_done_q<=0; last_q<=0; end
        else case(state)
            IDLE: if(start) begin
                byte_q<=0; symbol_q<=0; repeat_q<=0; pending_q<=0; issue_done_q<=0; last_q<=0; issue_group_q<=0;
                for(int i=0;i<30;i++) parity_q[i]<=0;
                state<=INPUT_WORD;
            end
            INPUT_WORD: if(in_valid) begin
                for(int i=0;i<16;i++) if(in_keep[i]) message_q[8*i +:8]<=in_word[8*i +:8];
                if(in_last) begin state<=PARITY; operand_q<=in_word[127:120]; end
            end
            PARITY: begin
                pending_q<=!issue_done_q;
                if(!issue_done_q) begin
                    tag_group_q<=issue_group_q;
                    last_q<=byte_q==15 && issue_group_q==3;
                    issue_group_q<=issue_group_q+1'b1;
                    if(issue_group_q==0) begin
                        operand_q<=operand;
                        for(int i=0;i<3;i++) boundary_q[i]<=parity_q[8*i+7];
                    end
                    if(issue_group_q==3) begin
                        if(byte_q==15) issue_done_q<=1;
                        else byte_q<=byte_q+1'b1;
                    end
                end
                if(pending_q) begin
                    for(int i=0;i<30;i++) if(tag_group_q==i/8) begin
                        if(i==0) parity_q[i]<=product[i%8];
                        else if(i%8==0) parity_q[i]<=boundary_q[i/8-1]^product[i%8];
                        else parity_q[i]<=parity_q[i-1]^product[i%8];
                    end
                    if(last_q) begin state<=STREAM; pending_q<=0; end
                end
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
