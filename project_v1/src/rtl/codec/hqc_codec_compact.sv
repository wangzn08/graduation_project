// Independent experimental codec. Dedicated encoder plus bounded WB decoder.
// Invalid-input payload behavior is deliberately NOT claimed C-equivalent.
module hqc_codec_compact #(
    parameter MATRIX_FILE="",METADATA_FILE="",POLYNOMIAL_FILE="",OUTPUT_METADATA_FILE="",
    parameter GAO_MATRIX_FILE="",GAO_MODULUS_FILE="",
    parameter bit PIPELINED_DIVISION=1
) (
    input logic clk,rst_n,start,decode,
    input logic [127:0] in_word,
    input logic [15:0] in_keep,
    input logic in_valid,in_last,
    output wire in_ready,
    output wire [127:0] out_word,
    output wire [15:0] out_keep,
    output wire out_valid,out_last,
    input logic out_ready,
    output wire uncorrectable,busy,done
);
    typedef enum logic [2:0] {IDLE,INPUT_WORD,LAUNCH,WAIT_RM,OUTPUT_WORD,FINISH} state_t;
    state_t state;
    logic decode_q;
    logic [1:0] word_count_q;
    logic [5:0] symbol_count_q;
    logic [127:0] staging_q[0:2];
    logic pending_q;
    logic [7:0] pending_symbol_q;
    wire encode_ready,encode_valid,encode_last,encode_busy,encode_done;
    wire [127:0] encode_word;
    wire [15:0] encode_keep;
    wire rm_busy,rm_done;
    wire [7:0] rm_symbol;
    wire [127:0] rm_encoded[0:2];
    wire rs_ready,rs_valid,rs_bad,rs_done,rs_busy;
    wire [127:0] rs_message;
    wire rm_result=state==WAIT_RM && rm_done;
    wire launch=state==LAUNCH && (!pending_q || rs_ready);
    wire collecting=(state==INPUT_WORD || (state==WAIT_RM && symbol_count_q<45)) && word_count_q<3;
    assign in_ready=decode_q ? collecting : encode_ready;
    assign out_word=decode_q ? rs_message : encode_word;
    assign out_keep=decode_q ? 16'hffff : encode_keep;
    assign out_valid=decode_q ? (state==OUTPUT_WORD && rs_valid) : encode_valid;
    assign out_last=decode_q ? out_valid : encode_last;
    assign busy=decode_q ? state!=IDLE : encode_busy;
    assign done=decode_q ? state==FINISH : encode_done;
    assign uncorrectable=decode_q && out_valid && rs_bad;
    hqc_codec_encode_only u_encoder(
        .clk,.rst_n,.start(start && !decode),.in_word,.in_keep,
        .in_valid(in_valid && !decode_q),.in_last,.in_ready(encode_ready),
        .out_word(encode_word),.out_keep(encode_keep),.out_valid(encode_valid),.out_last(encode_last),
        .out_ready(out_ready && !decode_q),.busy(encode_busy),.done(encode_done));
`ifdef HQC_RM_PAIRCARRY
    hqc_rm_paircarry #(.PEAK_LANES(32),.FOLD_FHT(0),.STREAM_PEAK(1)) u_rm(
`else
    hqc_rm_modular #(.PEAK_LANES(32),.FOLD_FHT(0),.STREAM_PEAK(1)) u_rm(
`endif
        .clk,.rst_n,.start(launch),.decode(1'b1),.symbol_in(8'd0),.rm_word_in(staging_q),
        .rm_word_out(rm_encoded),.symbol_out(rm_symbol),.busy(rm_busy),.done(rm_done));
`ifdef HQC_GAO_CONTROL
    hqc_rs_gao #(.MATRIX_FILE(GAO_MATRIX_FILE),.MODULUS_FILE(GAO_MODULUS_FILE),
        .OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE)) u_rs(
`else
    hqc_rs_online #(.MATRIX_FILE(MATRIX_FILE),.METADATA_FILE(METADATA_FILE),
        .POLYNOMIAL_FILE(POLYNOMIAL_FILE),.OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE),
        .PIPELINED_DIVISION(PIPELINED_DIVISION)) u_rs(
`endif
        .clk,.rst_n,.start(state==IDLE && start && decode),
        .in_symbol(pending_q ? pending_symbol_q : rm_symbol),.in_valid(pending_q || rm_result),
        .in_ready(rs_ready),.busy(rs_busy),.message(rs_message),.out_valid(rs_valid),
        .out_ready(out_ready && state==OUTPUT_WORD),.uncorrectable(rs_bad),.done(rs_done));
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin state<=IDLE; decode_q<=0; pending_q<=0; word_count_q<=0; symbol_count_q<=0; end
        else begin
            if(state==IDLE && start) begin
                decode_q<=decode; pending_q<=0; word_count_q<=0; symbol_count_q<=0;
                if(decode) state<=INPUT_WORD;
            end
            if(decode_q && in_valid && in_ready) begin staging_q[word_count_q]<=in_word; word_count_q<=word_count_q+1'b1; end
            if((pending_q || rm_result) && rs_ready) pending_q<=0;
            if(rm_result && (pending_q || !rs_ready)) begin pending_q<=1; pending_symbol_q<=rm_symbol; end
            case(state)
                INPUT_WORD: if(word_count_q==3 || (in_valid && in_ready && word_count_q==2)) state<=LAUNCH;
                LAUNCH: if(launch) begin word_count_q<=0; state<=WAIT_RM; end
                WAIT_RM: if(rm_done) begin
                    if(symbol_count_q==45) state<=OUTPUT_WORD;
                    else begin symbol_count_q<=symbol_count_q+1'b1; state<=word_count_q==3 ? LAUNCH : INPUT_WORD; end
                end
                OUTPUT_WORD: if(rs_valid && out_ready) state<=FINISH;
                FINISH: state<=IDLE;
                default: ;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && rm_result)
        assert(!pending_q || rs_ready) else $fatal(1,"RM result buffer overflow");
`endif
endmodule
