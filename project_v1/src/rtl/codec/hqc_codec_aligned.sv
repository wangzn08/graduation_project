// Independent experiment: overlapped exact RM frames feeding the unchanged RS.
// Eight credits bound every launched-but-not-retired symbol, including in flight.
module hqc_codec_aligned #(
    parameter MATRIX_FILE="",METADATA_FILE="",POLYNOMIAL_FILE="",OUTPUT_METADATA_FILE="",
    parameter GAO_MATRIX_FILE="",GAO_MODULUS_FILE="",parameter bit PIPELINED_DIVISION=1,
    parameter bit DECODE_ONLY=0,
    parameter bit HQC51=0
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
    typedef enum logic [1:0] {IDLE,DECODE,OUTPUT_WORD,FINISH} state_t;
    state_t state;
    logic decode_selected_q;
    wire decode_q=DECODE_ONLY || decode_selected_q;
    logic [1:0] word_count_q;
    logic [5:0] launched_q,retired_q;
    logic [127:0] staging_q[0:1];
    (* ram_style="distributed" *) logic [7:0] symbol_fifo[0:7];
    logic [2:0] read_q,write_q;
    logic [3:0] occupancy_q;
    wire encode_ready,encode_valid,encode_last,encode_busy,encode_done;
    wire [127:0] encode_word;
    wire [15:0] encode_keep;
    wire rm_ready,rm_done;
    wire [7:0] rm_symbol;
    wire rs_ready,rs_valid,rs_bad,rs_done,rs_busy;
    wire [127:0] rs_message, native_message;
    wire [127:0] rm_frame[0:2];
    wire [127:0] incoming_rm;
    // New RM coordinate j is old coordinate j xor 7, a wire-only permutation.
    for(genvar b=0;b<128;b++) begin : g_rm_coordinate
        assign incoming_rm[b]=in_word[HQC51 ? (b ^ 7) : b];
    end
    assign rm_frame[0]=staging_q[0];
    assign rm_frame[1]=staging_q[1];
    assign rm_frame[2]=incoming_rm;
    // Substitution x -> x+1 maps polynomial-basis bytes in either direction.
    function automatic logic [7:0] change_basis(input logic [7:0] v);
        return {v[7], ^(v & 8'hc0), ^(v & 8'ha0), ^(v & 8'hf0),
                ^(v & 8'h88), ^(v & 8'hcc), ^(v & 8'haa), ^v};
    endfunction
    wire [7:0] symbol_to_rs=occupancy_q!=0 ? symbol_fifo[read_q]:rm_symbol;
    for(genvar b=0;b<16;b++) begin : g_rs_output_basis
        assign native_message[8*b +:8]=HQC51 ? change_basis(rs_message[8*b +:8]) : rs_message[8*b +:8];
    end
    wire launch=state==DECODE && (word_count_q==2 && in_valid && in_ready) && launched_q<46 && rm_ready && launched_q-retired_q<8;
    wire pop=state==DECODE && occupancy_q!=0 && rs_ready;
    wire direct=state==DECODE && occupancy_q==0 && rm_done && rs_ready;
    wire enqueue=rm_done && !direct;
    wire retire=pop || direct;
    assign in_ready=decode_q ? state==DECODE && launched_q<46 && (word_count_q<2 || (word_count_q==2 && rm_ready && launched_q-retired_q<8)):encode_ready;
    assign out_word=decode_q ? native_message:encode_word;
    assign out_keep=decode_q ? 16'hffff:encode_keep;
    assign out_valid=decode_q ? state==OUTPUT_WORD && rs_valid:encode_valid;
    assign out_last=decode_q ? out_valid:encode_last;
    assign busy=decode_q ? state!=IDLE:encode_busy;
    assign done=decode_q ? state==FINISH:encode_done;
    assign uncorrectable=decode_q && out_valid && rs_bad;
    if (!DECODE_ONLY) begin : g_encode
    hqc_codec_encode_only #(.HQC51(HQC51)) u_encoder(.clk,.rst_n,.start(start && !decode),.in_word,.in_keep,
        .in_valid(in_valid && !decode_q),.in_last,.in_ready(encode_ready),
        .out_word(encode_word),.out_keep(encode_keep),.out_valid(encode_valid),.out_last(encode_last),
        .out_ready(out_ready && !decode_q),.busy(encode_busy),.done(encode_done));
    end else begin : g_decode_only
        assign {encode_ready,encode_valid,encode_last,encode_busy,encode_done}=0;
        assign encode_word=0;
        assign encode_keep=0;
    end
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
`ifdef HQC_DECODE_LOCAL_PREFIX
    localparam bit USE_SHARED_PREFIX=0;
`elsif HQC_DECODE_ROOT_GRID
    localparam bit USE_SHARED_PREFIX=0;
`else
`ifdef HQC_KEM_QUALIFIED_DECODER
    localparam bit USE_SHARED_PREFIX=1;
`ifndef SYNTHESIS
    initial $display("QUALIFIED KEM DECODER ACTIVE");
`endif
`else
    localparam bit USE_SHARED_PREFIX=DECODE_ONLY;
`endif
`endif
    wire [31:0] shared_prefix_address;
    wire [63:0] shared_prefix_coefficient;
    wire shared_prefix_enable,shared_prefix_real;
    hqc_rm_stream8_table #(.SHARE_PREFIX_ROM(USE_SHARED_PREFIX)) u_rm(
        .shared_prefix_address,.shared_prefix_enable,.shared_prefix_real,.shared_prefix_coefficient,
`else
    hqc_rm_stream8_table u_rm(
`endif
        .clk,.rst_n,.init(state==IDLE && start && decode),.start(launch),.rm_word_in(rm_frame),
        .ready(rm_ready),.symbol_out(rm_symbol),.done(rm_done));
    hqc_rs_aligned #(.MATRIX_FILE(MATRIX_FILE),.METADATA_FILE(METADATA_FILE),
        .POLYNOMIAL_FILE(POLYNOMIAL_FILE),.OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE),
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
        .SHARE_PREFIX_ROM(USE_SHARED_PREFIX),
`endif
        .PIPELINED_DIVISION(PIPELINED_DIVISION)) u_rs(
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
        .shared_prefix_address,.shared_prefix_enable,.shared_prefix_real,.shared_prefix_coefficient,
`endif
        .clk,.rst_n,.start(state==IDLE && start && decode),
        .in_symbol(HQC51 ? change_basis(symbol_to_rs) : symbol_to_rs),.in_valid(state==DECODE && (occupancy_q!=0 || rm_done)),
        .in_ready(rs_ready),.busy(rs_busy),.message(rs_message),.out_valid(rs_valid),
        .out_ready(out_ready && state==OUTPUT_WORD),.uncorrectable(rs_bad),.done(rs_done));
    always_ff @(posedge clk) begin
        if(state==DECODE && in_valid && in_ready && word_count_q<2) staging_q[word_count_q]<=incoming_rm;
        if(enqueue && state==DECODE) symbol_fifo[write_q]<=rm_symbol;
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin state<=IDLE; decode_selected_q<=0; word_count_q<=0; launched_q<=0; retired_q<=0; read_q<=0; write_q<=0; occupancy_q<=0; end
        else begin
            if(state==DECODE) begin
                if(in_valid && in_ready) word_count_q<=word_count_q+1'b1;
                if(launch) begin word_count_q<=0; launched_q<=launched_q+1'b1; end
                if(enqueue) write_q<=write_q+1'b1;
                if(pop) read_q<=read_q+1'b1;
                if(retire) retired_q<=retired_q+1'b1;
                case({enqueue,pop})
                    2'b10: occupancy_q<=occupancy_q+1'b1;
                    2'b01: occupancy_q<=occupancy_q-1'b1;
                    default: ;
                endcase
                if(retire && retired_q==45) state<=OUTPUT_WORD;
            end
            case(state)
                IDLE: if(start) begin
                    decode_selected_q<=decode; word_count_q<=0; launched_q<=0; retired_q<=0;
                    read_q<=0; write_q<=0; occupancy_q<=0;
                    if(decode) state<=DECODE;
                end
                OUTPUT_WORD: if(rs_valid && out_ready) state<=FINISH;
                FINISH: state<=IDLE;
                default: ;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && state==DECODE) begin
        assert(launched_q-retired_q<=8 && occupancy_q<=8) else $fatal(1,"RM credit overflow");
        if(rm_done) assert(occupancy_q<8 || pop) else $fatal(1,"RM FIFO overflow");
    end
`endif
endmodule
