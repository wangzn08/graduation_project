// Capture a fixed number of raw SHAKE words; use caller-owned vector RAM.
// RAM requests must be accepted in order and every read must return once.
module hqc_rand_replay128 #(
    parameter int RAW_WORDS = 113,
    parameter int BYPASS_WORDS = 0,
    localparam int ROWS = (RAW_WORDS+1)/2,
    localparam int RCW = $clog2(ROWS+1)
) (
    input logic clk, rst_n, capture_start,
    input logic bypass_prefix,
    input logic [63:0] capture_data,
    input logic capture_valid,
    output wire capture_ready,
    output logic capture_done,
    input logic replay_enable,
    output wire [63:0] replay_data,
    output wire replay_valid,
    input logic replay_ready,
    input logic mem_issue_ready,
    output wire mem_we, mem_re,
    output wire [RCW-1:0] mem_addr,
    output wire [127:0] mem_wdata,
    input logic mem_rvalid,
    input logic [127:0] mem_rdata
);
    localparam int WCW = $clog2(RAW_WORDS+1);
    logic capturing_q, captured_q, pending_q, buffered_q;
    logic [WCW-1:0] fill_q, use_q;
    logic bypass_q;
    logic [RCW-1:0] issue_q;
    logic [63:0] first_q;
    logic [127:0] response_q;
    wire last_capture = fill_q == WCW'(RAW_WORDS-1);
    wire last_replay = use_q == WCW'(RAW_WORDS-1);
    wire replay_fire = replay_valid && replay_ready;
    wire free_response = replay_fire && (use_q[0] || last_replay);

    assign capture_ready = capturing_q;
    wire capture_fire = capture_valid && capture_ready;
    wire store_word = BYPASS_WORDS == 0 || !bypass_q || fill_q >= WCW'(BYPASS_WORDS);
    assign mem_we = capture_fire && store_word && (fill_q[0] || last_capture);
    assign mem_wdata = fill_q[0] ? {capture_data, first_q} : {64'd0, capture_data};
    // Issue from registered occupancy; downstream ready only retires data.
    assign mem_re = captured_q && replay_enable && mem_issue_ready &&
                    !pending_q && !buffered_q && issue_q < RCW'(ROWS);
    assign mem_addr = mem_we ? RCW'(fill_q >> 1) : issue_q;
    assign replay_valid = replay_enable && buffered_q;
    assign replay_data = use_q[0] ? response_q[127:64] : response_q[63:0];

    always_ff @(posedge clk) begin
        if (capture_fire && !fill_q[0] && !last_capture) first_q <= capture_data;
        if (pending_q && mem_rvalid) response_q <= mem_rdata;
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            capturing_q <= 0;
            captured_q <= 0;
            pending_q <= 0;
            buffered_q <= 0;
            fill_q <= 0;
            bypass_q <= 0;
            use_q <= 0;
            issue_q <= 0;
            capture_done <= 0;
        end else begin
            capture_done <= 0;
            if (capture_start) begin
                capturing_q <= 1;
                captured_q <= 0;
                pending_q <= 0;
                buffered_q <= 0;
                fill_q <= 0;
                bypass_q <= BYPASS_WORDS != 0 && bypass_prefix;
                use_q <= (BYPASS_WORDS != 0 && bypass_prefix) ? WCW'(BYPASS_WORDS) : '0;
                issue_q <= (BYPASS_WORDS != 0 && bypass_prefix) ? RCW'(BYPASS_WORDS/2) : '0;
            end else begin
                if (capture_fire) begin
                    fill_q <= fill_q + 1'b1;
                    if (last_capture) begin
                        capturing_q <= 0;
                        captured_q <= 1;
                        capture_done <= 1;
                    end
                end
                if (mem_re) begin
                    issue_q <= issue_q + 1'b1;
                    pending_q <= 1;
                end
                if (pending_q && mem_rvalid) begin
                    pending_q <= 0;
                    buffered_q <= 1;
                end
                if (replay_fire) begin
                    use_q <= use_q + 1'b1;
                    if (free_response) buffered_q <= 0;
                    if (last_replay) captured_q <= 0;
                end
            end
        end
    end

`ifndef SYNTHESIS
    initial assert (BYPASS_WORDS >= 0 && BYPASS_WORDS < RAW_WORDS && BYPASS_WORDS % 2 == 0)
        else $fatal(1,"Replay bypass must end at a full-row boundary");
    always @(posedge clk) if (rst_n) begin
        assert (!(mem_we && mem_re)) else $fatal(1,"Replay RAM port ownership");
        if (capture_start)
            assert (!capturing_q && !captured_q && !pending_q)
                else $fatal(1,"Replay capture started before previous stream drained");
    end
`endif
endmodule
