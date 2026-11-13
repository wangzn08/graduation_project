module hqc_codec_fast #(
    parameter int RM_PEAK_LANES = 16,
    parameter bit RM_FOLD_FHT = 1,
    parameter bit RM_STREAM_PEAK = 0,
    parameter bit FUSED_DECODE = 0
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  logic         decode,
    input  logic [127:0] in_word,
    input  logic [15:0]  in_keep,
    input  logic         in_valid,
    input  logic         in_last,
    output logic         in_ready,
    output logic [127:0] out_word,
    output logic [15:0]  out_keep,
    output logic         out_valid,
    output logic         out_last,
    input  logic         out_ready,
    output logic         uncorrectable,
    output logic         busy,
    output logic         done
);
    typedef enum logic [4:0] {
        CODEC_IDLE,
        CODEC_ENC_RS_START,
        CODEC_ENC_RS_INPUT,
        CODEC_ENC_RS_CAPTURE,
        CODEC_ENC_RM_START,
        CODEC_ENC_RM_WAIT,
        CODEC_ENC_OUT0,
        CODEC_ENC_OUT1,
        CODEC_ENC_OUT2,
        CODEC_ENC_TAIL,
        CODEC_DEC_INPUT,
        CODEC_DEC_RM_WAIT,
        CODEC_DEC_RS_START,
        CODEC_DEC_RS_SEND,
        CODEC_DEC_RS_OUTPUT,
        CODEC_DONE,
        CODEC_DEC_LAUNCH
    } codec_state_e;

    codec_state_e state_q, state_d;
    logic [1:0] rs_word_q;
    logic [1:0] rm_word_q;
    logic [5:0] symbol_q;
    logic [127:0] rs_buffer_q [0:2];
    logic [127:0] rm_input_q [0:2];
    logic uncorrectable_q;

    logic rs_start;
    logic rs_decode;
    logic [127:0] rs_in_word;
    logic [15:0] rs_in_keep;
    logic rs_in_valid;
    logic rs_in_last;
    logic rs_in_ready;
    logic [127:0] rs_out_word;
    logic [15:0] rs_out_keep;
    logic rs_out_valid;
    logic rs_out_last;
    logic rs_out_ready;
    logic rs_uncorrectable;
    logic rs_busy;
    logic rs_done;

    logic rm_start;
    logic rm_decode;
    logic [7:0] rm_symbol_in;
    logic [127:0] rm_word_in [0:2];
    logic [127:0] rm_word_out [0:2];
    logic [7:0] rm_symbol_out;
    logic rm_busy;
    logic rm_done;

    hqc_rs_bram #(.SYMBOL_STREAM(FUSED_DECODE)) u_rs (
        .clk,
        .rst_n,
        .start(rs_start),
        .decode(rs_decode),
        .in_word(rs_in_word),
        .in_keep(rs_in_keep),
        .in_valid(rs_in_valid),
        .in_last(rs_in_last),
        .in_ready(rs_in_ready),
        .out_word(rs_out_word),
        .out_keep(rs_out_keep),
        .out_valid(rs_out_valid),
        .out_last(rs_out_last),
        .out_ready(rs_out_ready),
        .uncorrectable(rs_uncorrectable),
        .busy(rs_busy),
        .done(rs_done)
    );

    hqc_rm_fast #(.PEAK_LANES(RM_PEAK_LANES), .FOLD_FHT(RM_FOLD_FHT),
                  .STREAM_PEAK(RM_STREAM_PEAK)) u_rm (
        .clk,
        .rst_n,
        .start(rm_start),
        .decode(rm_decode),
        .symbol_in(rm_symbol_in),
        .rm_word_in(rm_word_in),
        .rm_word_out(rm_word_out),
        .symbol_out(rm_symbol_out),
        .busy(rm_busy),
        .done(rm_done)
    );

    always_comb begin
        rs_start = 1'b0;
        rs_decode = 1'b0;
        rs_in_word = 128'd0;
        rs_in_keep = 16'd0;
        rs_in_valid = 1'b0;
        rs_in_last = 1'b0;
        rs_out_ready = 1'b0;

        rm_start = 1'b0;
        rm_decode = 1'b0;
        rm_symbol_in = 8'd0;
        rm_word_in[0] = rm_input_q[0];
        rm_word_in[1] = rm_input_q[1];
        rm_word_in[2] = FUSED_DECODE ? rm_input_q[2] : in_word;

        in_ready = 1'b0;
        out_word = 128'd0;
        out_keep = 16'd0;
        out_valid = 1'b0;
        out_last = 1'b0;

        unique case (state_q)
            CODEC_ENC_RS_START: rs_start = 1'b1;
            CODEC_ENC_RS_INPUT: begin
                in_ready = rs_in_ready;
                rs_in_word = in_word;
                rs_in_keep = in_keep;
                rs_in_valid = in_valid;
                rs_in_last = in_last;
            end
            CODEC_ENC_RS_CAPTURE: rs_out_ready = 1'b1;
            CODEC_ENC_RM_START: begin
                rm_start = 1'b1;
                unique case (symbol_q[5:4])
                    2'd0: rm_symbol_in = rs_buffer_q[0][8*symbol_q[3:0] +: 8];
                    2'd1: rm_symbol_in = rs_buffer_q[1][8*symbol_q[3:0] +: 8];
                    default: rm_symbol_in = rs_buffer_q[2][8*symbol_q[3:0] +: 8];
                endcase
            end
            CODEC_ENC_OUT0, CODEC_ENC_OUT1, CODEC_ENC_OUT2: begin
                out_valid = 1'b1;
                out_keep = 16'hffff;
                unique case (state_q)
                    CODEC_ENC_OUT0: out_word = rm_word_out[0];
                    CODEC_ENC_OUT1: out_word = rm_word_out[1];
                    default: out_word = rm_word_out[2];
                endcase
            end
            CODEC_ENC_TAIL: begin
                out_word = 128'd0;
                out_keep = 16'h0001;
                out_valid = 1'b1;
                out_last = 1'b1;
            end
            CODEC_DEC_INPUT: begin
                in_ready = !FUSED_DECODE || rm_word_q < 3;
                rm_start = !FUSED_DECODE && in_valid && rm_word_q == 2;
                rm_decode = 1'b1;
            end
            CODEC_DEC_LAUNCH: begin
                rm_start = 1'b1;
                rm_decode = 1'b1;
            end
            CODEC_DEC_RM_WAIT: if (FUSED_DECODE) begin
                in_ready = symbol_q < 45 && rm_word_q < 3;
                rs_decode = 1'b1;
                rs_in_word[7:0] = rm_symbol_out;
                rs_in_keep = 16'h0001;
                rs_in_valid = rm_done;
                rs_in_last = symbol_q == 45;
            end
            CODEC_DEC_RS_START: begin
                rs_start = 1'b1;
                rs_decode = 1'b1;
            end
            CODEC_DEC_RS_SEND: begin
                rs_decode = 1'b1;
                rs_in_word = rs_buffer_q[rs_word_q];
                rs_in_keep = (rs_word_q == 2) ? 16'h3fff : 16'hffff;
                rs_in_valid = 1'b1;
                rs_in_last = (rs_word_q == 2);
            end
            CODEC_DEC_RS_OUTPUT: begin
                rs_decode = 1'b1;
                rs_out_ready = out_ready;
                out_word = rs_out_word;
                out_keep = rs_out_keep;
                out_valid = rs_out_valid;
                out_last = rs_out_last;
            end
            default: ;
        endcase
    end

    always_comb begin
        state_d = state_q;
        unique case (state_q)
            CODEC_IDLE: if (start)
                state_d = decode ? (FUSED_DECODE ? CODEC_DEC_RS_START : CODEC_DEC_INPUT) : CODEC_ENC_RS_START;
            CODEC_ENC_RS_START: state_d = CODEC_ENC_RS_INPUT;
            CODEC_ENC_RS_INPUT: if (in_valid && in_ready && in_last)
                state_d = CODEC_ENC_RS_CAPTURE;
            CODEC_ENC_RS_CAPTURE: if (rs_out_valid && rs_out_ready && rs_out_last)
                state_d = CODEC_ENC_RM_START;
            CODEC_ENC_RM_START: state_d = CODEC_ENC_RM_WAIT;
            CODEC_ENC_RM_WAIT: if (rm_done) state_d = CODEC_ENC_OUT0;
            CODEC_ENC_OUT0: if (out_valid && out_ready) state_d = CODEC_ENC_OUT1;
            CODEC_ENC_OUT1: if (out_valid && out_ready) state_d = CODEC_ENC_OUT2;
            CODEC_ENC_OUT2: if (out_valid && out_ready)
                state_d = (symbol_q == 45) ? CODEC_ENC_TAIL : CODEC_ENC_RM_START;
            CODEC_ENC_TAIL: if (out_valid && out_ready) state_d = CODEC_DONE;
            CODEC_DEC_INPUT: if (FUSED_DECODE && rm_word_q == 3)
                state_d = CODEC_DEC_LAUNCH;
            else if (in_valid && in_ready && rm_word_q == 2)
                state_d = FUSED_DECODE ? CODEC_DEC_LAUNCH : CODEC_DEC_RM_WAIT;
            CODEC_DEC_LAUNCH: state_d = CODEC_DEC_RM_WAIT;
            CODEC_DEC_RM_WAIT: if (rm_done)
                state_d = FUSED_DECODE ? ((symbol_q == 45) ? CODEC_DEC_RS_OUTPUT :
                          (rm_word_q == 3 ? CODEC_DEC_LAUNCH : CODEC_DEC_INPUT)) :
                          ((symbol_q == 45) ? CODEC_DEC_RS_START : CODEC_DEC_INPUT);
            CODEC_DEC_RS_START: state_d = FUSED_DECODE ? CODEC_DEC_INPUT : CODEC_DEC_RS_SEND;
            CODEC_DEC_RS_SEND: if (rs_in_valid && rs_in_ready && rs_in_last)
                state_d = CODEC_DEC_RS_OUTPUT;
            CODEC_DEC_RS_OUTPUT: if (out_valid && out_ready && out_last)
                state_d = CODEC_DONE;
            CODEC_DONE: state_d = CODEC_IDLE;
            default: state_d = CODEC_IDLE;
        endcase
    end

    assign busy = (state_q != CODEC_IDLE);
    assign done = (state_q == CODEC_DONE);
    assign uncorrectable = ((state_q == CODEC_DEC_RS_OUTPUT) ||
                            (state_q == CODEC_DONE)) ?
                           (uncorrectable_q | rs_uncorrectable) : 1'b0;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) state_q <= CODEC_IDLE;
        else state_q <= state_d;
    end

    always_ff @(posedge clk) begin
        if (state_q == CODEC_IDLE && start) begin
            rs_word_q <= '0;
            rm_word_q <= '0;
            symbol_q <= '0;
            uncorrectable_q <= 1'b0;
        end

        if (state_q == CODEC_ENC_RS_CAPTURE && rs_out_valid && rs_out_ready) begin
            rs_buffer_q[rs_word_q] <= rs_out_word;
            if (!rs_out_last) rs_word_q <= rs_word_q + 1'b1;
        end

        if (state_q == CODEC_ENC_OUT2 && out_valid && out_ready && symbol_q != 45)
            symbol_q <= symbol_q + 1'b1;

        if ((state_q == CODEC_DEC_INPUT || (FUSED_DECODE && state_q == CODEC_DEC_RM_WAIT)) && in_valid && in_ready) begin
            if (FUSED_DECODE) begin
                rm_input_q[rm_word_q] <= in_word;
                rm_word_q <= rm_word_q + 1'b1;
            end else if (rm_word_q == 2) rm_word_q <= '0;
            else begin
                rm_input_q[rm_word_q[0]] <= in_word;
                rm_word_q <= rm_word_q + 1'b1;
            end
        end
        if (FUSED_DECODE && state_q == CODEC_DEC_LAUNCH) rm_word_q <= '0;

        if (state_q == CODEC_DEC_RM_WAIT && rm_done) begin
            if (!FUSED_DECODE) unique case (symbol_q[5:4])
                2'd0: rs_buffer_q[0][8*symbol_q[3:0] +: 8] <= rm_symbol_out;
                2'd1: rs_buffer_q[1][8*symbol_q[3:0] +: 8] <= rm_symbol_out;
                default: rs_buffer_q[2][8*symbol_q[3:0] +: 8] <= rm_symbol_out;
            endcase
            if (symbol_q != 45) symbol_q <= symbol_q + 1'b1;
        end

        if (state_q == CODEC_DEC_RS_START) rs_word_q <= '0;
        else if (state_q == CODEC_DEC_RS_SEND && rs_in_valid && rs_in_ready && !rs_in_last)
            rs_word_q <= rs_word_q + 1'b1;

        if (state_q == CODEC_DEC_RS_OUTPUT && rs_out_valid)
            uncorrectable_q <= rs_uncorrectable;
    end
endmodule
