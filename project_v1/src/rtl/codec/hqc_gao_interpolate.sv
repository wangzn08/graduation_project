// Offline Gao control: interpolation stage only, not a complete RS decoder.
// Four SDP coefficient banks, one synchronous constant ROM, four GF products.
module hqc_gao_interpolate #(
    parameter MATRIX_FILE="",
    parameter bit EXTERNAL_ARITH=0
) (
    input logic clk,rst_n,start,
    input logic [7:0] in_symbol,
    input logic in_valid,
    output wire in_ready,busy,done,
    input logic peek,
    input logic [3:0] peek_address,
    output logic peek_valid,
    output wire [31:0] peek_data,
    output wire [31:0] mul_a,mul_b,
    input wire [31:0] mul_product
);
    typedef enum logic [2:0] {IDLE,CLEAR,WAIT_SYMBOL,ISSUE,DRAIN,FINISHED} state_t;
    state_t state;
    (* rom_style="block" *) logic [31:0] matrix[0:551];
    logic [31:0] matrix_q;
    logic [3:0] group_q,clear_q,tag_q,write_address_q;
    logic [5:0] symbol_q;
    logic [7:0] input_q;
    logic pending_q,write_q,last_write_q;
    logic [31:0] write_data_q;
    wire [31:0] products;
    wire issue=state==ISSUE;
    wire read_enable=issue || (state==FINISHED && peek);
    wire [3:0] read_address=issue ? group_q : peek_address;
    wire [9:0] matrix_address=10'(12*int'(symbol_q)+int'(group_q));
    initial $readmemh(MATRIX_FILE,matrix);
    assign in_ready=state==WAIT_SYMBOL;
    assign busy=state!=IDLE && state!=FINISHED;
    assign done=state==FINISHED;
    assign mul_b=matrix_q;
    assign mul_a={4{input_q}};
    always_ff @(posedge clk) if(issue) matrix_q<=matrix[matrix_address];
    for(genvar b=0;b<4;b++) begin : g_bank
        (* ram_style="distributed" *) logic [7:0] memory[0:15];
        logic [7:0] read_q;
        wire we=state==CLEAR || write_q;
        wire [3:0] wa=state==CLEAR ? clear_q : write_address_q;
        wire [7:0] wd=state==CLEAR ? 8'd0 : write_data_q[8*b +:8];
        always_ff @(posedge clk) begin
            if(read_enable) read_q<=memory[read_address];
            if(we) memory[wa]<=wd;
        end
        assign peek_data[8*b +:8]=read_q;
        if(EXTERNAL_ARITH) begin : g_external
            assign products[8*b +:8]=mul_product[8*b +:8];
        end else begin : g_local
            gf256_mul u_mul(.a(input_q),.b(matrix_q[8*b +:8]),.p(products[8*b +:8]));
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; pending_q<=0; write_q<=0; last_write_q<=0; peek_valid<=0;
        end else begin
            pending_q<=issue;
            write_q<=pending_q;
            last_write_q<=pending_q && tag_q==11;
            peek_valid<=state==FINISHED && peek;
            if(issue) tag_q<=group_q;
            if(pending_q) begin
                write_address_q<=tag_q;
                write_data_q<=peek_data^products;
            end
            case(state)
                IDLE,FINISHED: if(start) begin
                    state<=CLEAR; clear_q<=0; symbol_q<=0;
                    pending_q<=0; write_q<=0; last_write_q<=0;
                end
                CLEAR: if(clear_q==15) state<=WAIT_SYMBOL; else clear_q<=clear_q+1'b1;
                WAIT_SYMBOL: if(in_valid) begin input_q<=in_symbol; group_q<=0; state<=ISSUE; end
                ISSUE: if(group_q==11) state<=DRAIN; else group_q<=group_q+1'b1;
                DRAIN: if(last_write_q) begin
                    if(symbol_q==45) state<=FINISHED;
                    else begin symbol_q<=symbol_q+1'b1; state<=WAIT_SYMBOL; end
                end
                default: state<=IDLE;
            endcase
        end
    end
endmodule
