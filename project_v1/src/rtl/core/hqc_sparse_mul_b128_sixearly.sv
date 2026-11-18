// Actual 3/6-bank token rings with a narrow two-read index gather adapter.
(* use_dsp = "no" *)
module hqc_sparse_mul_b128_l8 #(
    parameter int N = 17669,
    parameter int B = 128,
    parameter int WORDS = 139,
    parameter int LOGN = 15,
    parameter int MAX_W = 75,
    parameter int BANKS = 8,
    parameter bit WINDOW_MODE = 0,
    parameter int READ_AHEAD = 0,
    parameter bit RESIDENT_PRODUCT = 0,
`ifdef HQC_BRAM_ACCUM
    parameter bit BRAM_ACCUM = 1,
`else
    parameter bit BRAM_ACCUM = 0,
`endif
`ifdef HQC_SHARED_FUNNEL
    parameter bit SHARED_FUNNEL = 1
`else
    parameter bit SHARED_FUNNEL = 0
`endif
) (
    input  logic clk,
    input wire clk_fast,rst_fast,
    input  logic rst_n,
    input  logic start,
    input  logic [6:0] weight,
    output logic idx_re,
    output logic [3:0] idx_group,
    input  wire [LOGN-1:0] idx_rdata [0:BANKS-1],
    input  logic [BANKS-1:0] idx_rvalid,
    output logic [BANKS-1:0] src_re,
    output wire [5:0] src_row [0:BANKS-1],
    input  wire [B-1:0] src_rdata [0:BANKS-1],
    input  logic [BANKS-1:0] src_rvalid,
    output logic result_we,
    output logic [7:0] result_waddr,
    output logic [B-1:0] result_wdata,
    input  logic product_re, product_we,
    input  logic [7:0] product_raddr, product_waddr,
    input  logic [B-1:0] product_wdata,
    output wire product_rvalid,
    output wire [B-1:0] product_rdata,
    output logic busy,
    output logic done
);
`ifdef HQC_MUL_LANES3
    localparam int LANES=3;
`else
    localparam int LANES=6;
`endif

    wire engine_req;
    wire [4:0] engine_group;
    logic [LOGN-1:0] index_q[0:LANES-1];
    logic [LANES-1:0] index_valid_q;
    wire [LANES-1:0] src_re_small;
    wire [5:0] row_small[0:LANES-1];
    wire [B-1:0] data_small[0:LANES-1];
    logic [2:0] offset_q;
    logic [3:0] aligned_q;
    typedef enum logic[1:0] {IDLE,WAIT_FIRST,ISSUE_SECOND,WAIT_SECOND} idx_state_t;
    idx_state_t idx_state;
    // Only index metadata crosses this gather mux, never polynomial words.
    wire [7:0] flat_base=8'(engine_group*LANES);
    assign idx_re=engine_req || idx_state==ISSUE_SECOND;
    assign idx_group=engine_req ? flat_base[6:3] : aligned_q+1'b1;
    assign src_re={{(8-LANES){1'b0}},src_re_small};
    for(genvar k=0;k<LANES;k++) begin
        assign src_row[k]=row_small[k];
        assign data_small[k]=src_rdata[k];
    end
    for(genvar k=LANES;k<8;k++) assign src_row[k]=0;
    always_ff @(posedge clk) begin
        if(!rst_n) begin
            idx_state<=IDLE;index_valid_q<=0;offset_q<=0;aligned_q<=0;
        end else begin
            index_valid_q<=0;
            case(idx_state)
                IDLE: if(engine_req) begin
                    offset_q<=flat_base[2:0];aligned_q<=flat_base[6:3];
                    idx_state<=WAIT_FIRST;
                end
                WAIT_FIRST: if(&idx_rvalid) begin
                    for(int k=0;k<LANES;k++)
                        if(int'(offset_q)+k<8) index_q[k]<=idx_rdata[3'(offset_q+3'(k))];
                    if(int'(offset_q)+LANES>8) idx_state<=ISSUE_SECOND;
                    else begin index_valid_q<='1;idx_state<=IDLE;end
                end
                ISSUE_SECOND: idx_state<=WAIT_SECOND;
                WAIT_SECOND: if(&idx_rvalid) begin
                    for(int k=0;k<LANES;k++)
                        if(int'(offset_q)+k>=8) index_q[k]<=idx_rdata[3'(offset_q+3'(k))];
                    index_valid_q<='1;idx_state<=IDLE;
                end
            endcase
        end
    end
    hqc_sparse_mul_b128_nonpow_engine #(
        .N(N),.B(B),.WORDS(WORDS),.LOGN(LOGN),.MAX_W(MAX_W),.BANKS(LANES),
        .WINDOW_MODE(WINDOW_MODE),.READ_AHEAD(READ_AHEAD),
        .RESIDENT_PRODUCT(RESIDENT_PRODUCT),.BRAM_ACCUM(BRAM_ACCUM),
        .SHARED_FUNNEL(SHARED_FUNNEL)
    ) u_np(
        .clk,.clk_fast,.rst_fast,.rst_n,.start,.weight,.idx_re(engine_req),.idx_group(engine_group),
        .idx_rdata(index_q),.idx_rvalid(index_valid_q),
        .src_re(src_re_small),.src_row(row_small),.src_rdata(data_small),
        .src_rvalid(src_rvalid[LANES-1:0]),
        .result_we,.result_waddr,.result_wdata,.product_re,.product_we,
        .product_raddr,.product_waddr,.product_wdata,.product_rvalid,
        .product_rdata,.busy,.done
    );
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && engine_req)
        assert(idx_state==IDLE) else $fatal(1,"index gather request overlap");
`endif
    initial if(BANKS!=8) $error("Non-power-of-two adapter keeps eight external channels");
endmodule

(* use_dsp = "no" *)
module hqc_sparse_mul_b128_nonpow_engine #(
    parameter int N = 17669,
    parameter int B = 128,
    parameter int WORDS = 139,
    parameter int LOGN = 15,
    parameter int MAX_W = 75,
    parameter int BANKS = 6,
    parameter bit WINDOW_MODE = 0,
    parameter int READ_AHEAD = 0,
    parameter bit RESIDENT_PRODUCT = 0,
`ifdef HQC_BRAM_ACCUM
    parameter bit BRAM_ACCUM = 1,
`else
    parameter bit BRAM_ACCUM = 0,
`endif
`ifdef HQC_SHARED_FUNNEL
    parameter bit SHARED_FUNNEL = 1
`else
    parameter bit SHARED_FUNNEL = 0
`endif
) (
    input  logic clk,
    input wire clk_fast,rst_fast,
    input  logic rst_n,
    input  logic start,
    input  logic [6:0] weight,
    output logic idx_re,
    output logic [4:0] idx_group,
    input  wire [LOGN-1:0] idx_rdata [0:BANKS-1],
    input  logic [BANKS-1:0] idx_rvalid,
    output logic [BANKS-1:0] src_re,
    output wire [5:0] src_row [0:BANKS-1],
    input  wire [B-1:0] src_rdata [0:BANKS-1],
    input  logic [BANKS-1:0] src_rvalid,
    output logic result_we,
    output logic [7:0] result_waddr,
    output logic [B-1:0] result_wdata,
    input  logic product_re, product_we,
    input  logic [7:0] product_raddr, product_waddr,
    input  logic [B-1:0] product_wdata,
    output wire product_rvalid,
    output wire [B-1:0] product_rdata,
    output logic busy,
    output logic done
);
    function automatic logic [8:0] word_map(input logic [7:0] word_addr);
        case(word_addr)
            8'd0: word_map={6'(0/BANKS),3'(0%BANKS)};
            8'd1: word_map={6'(1/BANKS),3'(1%BANKS)};
            8'd2: word_map={6'(2/BANKS),3'(2%BANKS)};
            8'd3: word_map={6'(3/BANKS),3'(3%BANKS)};
            8'd4: word_map={6'(4/BANKS),3'(4%BANKS)};
            8'd5: word_map={6'(5/BANKS),3'(5%BANKS)};
            8'd6: word_map={6'(6/BANKS),3'(6%BANKS)};
            8'd7: word_map={6'(7/BANKS),3'(7%BANKS)};
            8'd8: word_map={6'(8/BANKS),3'(8%BANKS)};
            8'd9: word_map={6'(9/BANKS),3'(9%BANKS)};
            8'd10: word_map={6'(10/BANKS),3'(10%BANKS)};
            8'd11: word_map={6'(11/BANKS),3'(11%BANKS)};
            8'd12: word_map={6'(12/BANKS),3'(12%BANKS)};
            8'd13: word_map={6'(13/BANKS),3'(13%BANKS)};
            8'd14: word_map={6'(14/BANKS),3'(14%BANKS)};
            8'd15: word_map={6'(15/BANKS),3'(15%BANKS)};
            8'd16: word_map={6'(16/BANKS),3'(16%BANKS)};
            8'd17: word_map={6'(17/BANKS),3'(17%BANKS)};
            8'd18: word_map={6'(18/BANKS),3'(18%BANKS)};
            8'd19: word_map={6'(19/BANKS),3'(19%BANKS)};
            8'd20: word_map={6'(20/BANKS),3'(20%BANKS)};
            8'd21: word_map={6'(21/BANKS),3'(21%BANKS)};
            8'd22: word_map={6'(22/BANKS),3'(22%BANKS)};
            8'd23: word_map={6'(23/BANKS),3'(23%BANKS)};
            8'd24: word_map={6'(24/BANKS),3'(24%BANKS)};
            8'd25: word_map={6'(25/BANKS),3'(25%BANKS)};
            8'd26: word_map={6'(26/BANKS),3'(26%BANKS)};
            8'd27: word_map={6'(27/BANKS),3'(27%BANKS)};
            8'd28: word_map={6'(28/BANKS),3'(28%BANKS)};
            8'd29: word_map={6'(29/BANKS),3'(29%BANKS)};
            8'd30: word_map={6'(30/BANKS),3'(30%BANKS)};
            8'd31: word_map={6'(31/BANKS),3'(31%BANKS)};
            8'd32: word_map={6'(32/BANKS),3'(32%BANKS)};
            8'd33: word_map={6'(33/BANKS),3'(33%BANKS)};
            8'd34: word_map={6'(34/BANKS),3'(34%BANKS)};
            8'd35: word_map={6'(35/BANKS),3'(35%BANKS)};
            8'd36: word_map={6'(36/BANKS),3'(36%BANKS)};
            8'd37: word_map={6'(37/BANKS),3'(37%BANKS)};
            8'd38: word_map={6'(38/BANKS),3'(38%BANKS)};
            8'd39: word_map={6'(39/BANKS),3'(39%BANKS)};
            8'd40: word_map={6'(40/BANKS),3'(40%BANKS)};
            8'd41: word_map={6'(41/BANKS),3'(41%BANKS)};
            8'd42: word_map={6'(42/BANKS),3'(42%BANKS)};
            8'd43: word_map={6'(43/BANKS),3'(43%BANKS)};
            8'd44: word_map={6'(44/BANKS),3'(44%BANKS)};
            8'd45: word_map={6'(45/BANKS),3'(45%BANKS)};
            8'd46: word_map={6'(46/BANKS),3'(46%BANKS)};
            8'd47: word_map={6'(47/BANKS),3'(47%BANKS)};
            8'd48: word_map={6'(48/BANKS),3'(48%BANKS)};
            8'd49: word_map={6'(49/BANKS),3'(49%BANKS)};
            8'd50: word_map={6'(50/BANKS),3'(50%BANKS)};
            8'd51: word_map={6'(51/BANKS),3'(51%BANKS)};
            8'd52: word_map={6'(52/BANKS),3'(52%BANKS)};
            8'd53: word_map={6'(53/BANKS),3'(53%BANKS)};
            8'd54: word_map={6'(54/BANKS),3'(54%BANKS)};
            8'd55: word_map={6'(55/BANKS),3'(55%BANKS)};
            8'd56: word_map={6'(56/BANKS),3'(56%BANKS)};
            8'd57: word_map={6'(57/BANKS),3'(57%BANKS)};
            8'd58: word_map={6'(58/BANKS),3'(58%BANKS)};
            8'd59: word_map={6'(59/BANKS),3'(59%BANKS)};
            8'd60: word_map={6'(60/BANKS),3'(60%BANKS)};
            8'd61: word_map={6'(61/BANKS),3'(61%BANKS)};
            8'd62: word_map={6'(62/BANKS),3'(62%BANKS)};
            8'd63: word_map={6'(63/BANKS),3'(63%BANKS)};
            8'd64: word_map={6'(64/BANKS),3'(64%BANKS)};
            8'd65: word_map={6'(65/BANKS),3'(65%BANKS)};
            8'd66: word_map={6'(66/BANKS),3'(66%BANKS)};
            8'd67: word_map={6'(67/BANKS),3'(67%BANKS)};
            8'd68: word_map={6'(68/BANKS),3'(68%BANKS)};
            8'd69: word_map={6'(69/BANKS),3'(69%BANKS)};
            8'd70: word_map={6'(70/BANKS),3'(70%BANKS)};
            8'd71: word_map={6'(71/BANKS),3'(71%BANKS)};
            8'd72: word_map={6'(72/BANKS),3'(72%BANKS)};
            8'd73: word_map={6'(73/BANKS),3'(73%BANKS)};
            8'd74: word_map={6'(74/BANKS),3'(74%BANKS)};
            8'd75: word_map={6'(75/BANKS),3'(75%BANKS)};
            8'd76: word_map={6'(76/BANKS),3'(76%BANKS)};
            8'd77: word_map={6'(77/BANKS),3'(77%BANKS)};
            8'd78: word_map={6'(78/BANKS),3'(78%BANKS)};
            8'd79: word_map={6'(79/BANKS),3'(79%BANKS)};
            8'd80: word_map={6'(80/BANKS),3'(80%BANKS)};
            8'd81: word_map={6'(81/BANKS),3'(81%BANKS)};
            8'd82: word_map={6'(82/BANKS),3'(82%BANKS)};
            8'd83: word_map={6'(83/BANKS),3'(83%BANKS)};
            8'd84: word_map={6'(84/BANKS),3'(84%BANKS)};
            8'd85: word_map={6'(85/BANKS),3'(85%BANKS)};
            8'd86: word_map={6'(86/BANKS),3'(86%BANKS)};
            8'd87: word_map={6'(87/BANKS),3'(87%BANKS)};
            8'd88: word_map={6'(88/BANKS),3'(88%BANKS)};
            8'd89: word_map={6'(89/BANKS),3'(89%BANKS)};
            8'd90: word_map={6'(90/BANKS),3'(90%BANKS)};
            8'd91: word_map={6'(91/BANKS),3'(91%BANKS)};
            8'd92: word_map={6'(92/BANKS),3'(92%BANKS)};
            8'd93: word_map={6'(93/BANKS),3'(93%BANKS)};
            8'd94: word_map={6'(94/BANKS),3'(94%BANKS)};
            8'd95: word_map={6'(95/BANKS),3'(95%BANKS)};
            8'd96: word_map={6'(96/BANKS),3'(96%BANKS)};
            8'd97: word_map={6'(97/BANKS),3'(97%BANKS)};
            8'd98: word_map={6'(98/BANKS),3'(98%BANKS)};
            8'd99: word_map={6'(99/BANKS),3'(99%BANKS)};
            8'd100: word_map={6'(100/BANKS),3'(100%BANKS)};
            8'd101: word_map={6'(101/BANKS),3'(101%BANKS)};
            8'd102: word_map={6'(102/BANKS),3'(102%BANKS)};
            8'd103: word_map={6'(103/BANKS),3'(103%BANKS)};
            8'd104: word_map={6'(104/BANKS),3'(104%BANKS)};
            8'd105: word_map={6'(105/BANKS),3'(105%BANKS)};
            8'd106: word_map={6'(106/BANKS),3'(106%BANKS)};
            8'd107: word_map={6'(107/BANKS),3'(107%BANKS)};
            8'd108: word_map={6'(108/BANKS),3'(108%BANKS)};
            8'd109: word_map={6'(109/BANKS),3'(109%BANKS)};
            8'd110: word_map={6'(110/BANKS),3'(110%BANKS)};
            8'd111: word_map={6'(111/BANKS),3'(111%BANKS)};
            8'd112: word_map={6'(112/BANKS),3'(112%BANKS)};
            8'd113: word_map={6'(113/BANKS),3'(113%BANKS)};
            8'd114: word_map={6'(114/BANKS),3'(114%BANKS)};
            8'd115: word_map={6'(115/BANKS),3'(115%BANKS)};
            8'd116: word_map={6'(116/BANKS),3'(116%BANKS)};
            8'd117: word_map={6'(117/BANKS),3'(117%BANKS)};
            8'd118: word_map={6'(118/BANKS),3'(118%BANKS)};
            8'd119: word_map={6'(119/BANKS),3'(119%BANKS)};
            8'd120: word_map={6'(120/BANKS),3'(120%BANKS)};
            8'd121: word_map={6'(121/BANKS),3'(121%BANKS)};
            8'd122: word_map={6'(122/BANKS),3'(122%BANKS)};
            8'd123: word_map={6'(123/BANKS),3'(123%BANKS)};
            8'd124: word_map={6'(124/BANKS),3'(124%BANKS)};
            8'd125: word_map={6'(125/BANKS),3'(125%BANKS)};
            8'd126: word_map={6'(126/BANKS),3'(126%BANKS)};
            8'd127: word_map={6'(127/BANKS),3'(127%BANKS)};
            8'd128: word_map={6'(128/BANKS),3'(128%BANKS)};
            8'd129: word_map={6'(129/BANKS),3'(129%BANKS)};
            8'd130: word_map={6'(130/BANKS),3'(130%BANKS)};
            8'd131: word_map={6'(131/BANKS),3'(131%BANKS)};
            8'd132: word_map={6'(132/BANKS),3'(132%BANKS)};
            8'd133: word_map={6'(133/BANKS),3'(133%BANKS)};
            8'd134: word_map={6'(134/BANKS),3'(134%BANKS)};
            8'd135: word_map={6'(135/BANKS),3'(135%BANKS)};
            8'd136: word_map={6'(136/BANKS),3'(136%BANKS)};
            8'd137: word_map={6'(137/BANKS),3'(137%BANKS)};
            8'd138: word_map={6'(138/BANKS),3'(138%BANKS)};
            default: word_map=9'd0;
        endcase
    endfunction
    function automatic logic [2:0] word_bank(input logic [7:0] word_addr);
        logic [8:0] m; m=word_map(word_addr); return m[2:0];
    endfunction
    function automatic logic [5:0] word_row(input logic [7:0] word_addr);
        logic [8:0] m; m=word_map(word_addr); return m[8:3];
    endfunction
    localparam logic [B-1:0] LAST_MASK = {{(B-5){1'b0}}, 5'b11111};
    localparam bit RETIRE_WINDOW = WINDOW_MODE && !BRAM_ACCUM;

    typedef enum logic [3:0] {
        ST_IDLE,
        ST_IDX_REQ,
        ST_IDX_WAIT,
        ST_RUN,
        ST_MERGE,
        ST_MERGE_DRAIN,
        ST_DONE
    } state_e;

    state_e state;
    logic [6:0] weight_q;
    logic [4:0] group_q;
    logic [4:0] group_count_q;
    logic [7:0] age_q;

    logic lane_active_q [0:BANKS-1];
    logic lane_injected_q [0:BANKS-1];
    logic [8:0] lane_base_q [0:BANKS-1];
    logic [6:0] lane_fine_q [0:BANKS-1];
    logic [2:0] lane_delay_q [0:BANKS-1];
    logic inject_fire [0:BANKS-1];

    logic prefetch_requested_q;
    logic prefetch_valid_q;
    logic [LOGN-1:0] prefetch_idx_q [0:BANKS-1];

    typedef struct packed {
        logic read;
        logic tail_read;
        logic synth;
        logic [2:0] hops;
        logic [7:0] source_word;
        logic [8:0] logical_word;
        logic [7:0] stream_count;
        logic [6:0] fine;
        logic [B-1:0] low_logical;
        logic [4:0] tail5;
        logic [4:0] previous_top5;
    } token_payload_t;

    logic payload_valid_q [0:BANKS-1];
    token_payload_t payload_q [0:BANKS-1];
    token_payload_t response_token [0:BANKS-1];
    logic response_valid [0:BANKS-1];

    logic selected_valid [0:BANKS-1];
    logic selected_read [0:BANKS-1];
    logic selected_synth [0:BANKS-1];
    logic selected_tail_read [0:BANKS-1];
    logic [2:0] selected_hops [0:BANKS-1];
    logic [7:0] selected_source_word [0:BANKS-1];
    logic [8:0] selected_logical_word [0:BANKS-1];
    logic [7:0] selected_stream_count [0:BANKS-1];
    logic [6:0] selected_fine [0:BANKS-1];
    logic [B-1:0] selected_low_logical [0:BANKS-1];
    logic [4:0] selected_tail5 [0:BANKS-1];
    logic [4:0] selected_previous_top5 [0:BANKS-1];
    logic request_collision;

    logic response_logical_valid [0:BANKS-1];
    logic [B-1:0] response_logical_data [0:BANKS-1];
    logic contribution_valid [0:BANKS-1];
    logic [7:0] contribution_addr [0:BANKS-1];
    logic [B-1:0] contribution_data [0:BANKS-1];
    logic [BANKS-1:0] contribution_valid_vec;
    logic [BANKS-1:0] partial_write_event;
    logic [10:0] contribution_count_q;
    logic [10:0] partial_write_count_q;
    logic [10:0] expected_contributions_q;
    logic [3:0] contribution_increment;
    logic [3:0] partial_write_increment;

    logic merge_re;
    logic [7:0] merge_issue_addr_q;
    logic [7:0] merge_response_addr_q;
    logic merge_response_valid;
    wire [B-1:0] merge_rdata [0:BANKS-1];
    logic [BANKS-1:0] merge_rvalid;
    logic [B-1:0] merged_data;
    localparam int RETIRE_DELAY = (BANKS==3 ? 10:16) + int'(READ_AHEAD);
    localparam int WINDOW_SLOTS = 16;
    localparam int WINDOW_ADDR_W = $clog2(WINDOW_SLOTS);
    logic [7:0] window_cycle_q;
    wire window_retire = RETIRE_WINDOW && state == ST_RUN &&
                         window_cycle_q >= RETIRE_DELAY &&
                         window_cycle_q < WORDS + RETIRE_DELAY;
    wire [7:0] window_retire_addr = window_cycle_q - RETIRE_DELAY;
    wire window_group_done = window_cycle_q >= WORDS + RETIRE_DELAY + 2;
    wire window_output_valid;
    wire [7:0] window_output_addr;
    wire [B-1:0] window_output_data;

    for (genvar b = 0; b < BANKS; b++) begin : g_response
        if (READ_AHEAD) begin : g_ahead
            // Issue metadata is ahead by the operand bridge delay. Response data
            // and the circular carry follow the delayed token.
            localparam int PREV = (b + BANKS - 1) % BANKS;
            token_payload_t meta_q [0:READ_AHEAD-1];
            logic [READ_AHEAD-1:0] valid_q;
            logic [B-1:0] low_q;
            logic [4:0] tail_q, top_q;
            always_ff @(posedge clk or negedge rst_n)
                if (!rst_n) valid_q <= '0;
                else begin
                    valid_q[0] <= payload_valid_q[b];
                    for (int d = 1; d < READ_AHEAD; d++)
                        valid_q[d] <= valid_q[d-1];
                end
            always_ff @(posedge clk) begin
                if (payload_valid_q[b]) meta_q[0] <= payload_q[b];
                for (int d = 1; d < READ_AHEAD; d++)
                    if (valid_q[d-1]) meta_q[d] <= meta_q[d-1];
                if (response_valid[PREV]) begin
                    if (response_token[PREV].tail_read && src_rvalid[PREV])
                        tail_q <= src_rdata[PREV][4:0];
                    else
                        tail_q <= response_token[PREV].tail5;
                    if (response_logical_valid[PREV]) begin
                        low_q <= response_logical_data[PREV];
                        top_q <= src_rdata[PREV][127:123];
                    end else begin
                        low_q <= response_token[PREV].low_logical;
                        top_q <= response_token[PREV].previous_top5;
                    end
                end
            end
            always_comb begin
                response_token[b] = meta_q[READ_AHEAD-1];
                response_token[b].low_logical = low_q;
                response_token[b].tail5 = tail_q;
                response_token[b].previous_top5 = top_q;
            end
            assign response_valid[b] = valid_q[READ_AHEAD-1];
        end else begin : g_direct
            assign response_token[b] = payload_q[b];
            assign response_valid[b] = payload_valid_q[b];
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            window_cycle_q <= '0;
        else if (state != ST_RUN || window_group_done)
            window_cycle_q <= '0;
        else
            window_cycle_q <= window_cycle_q + 1'b1;
    end

    function automatic logic [LOGN-1:0] circular_start(
        input logic [LOGN-1:0] index
    );
        if (index == 0)
            circular_start = '0;
        else
            circular_start = LOGN'(N) - index;
    endfunction

    function automatic logic [8:0] base_word(
        input logic [LOGN-1:0] index
    );
        logic [LOGN-1:0] start_bit;
        begin
            start_bit = circular_start(index);
            base_word = start_bit[LOGN-1:7];
        end
    endfunction

    function automatic logic [6:0] fine_shift(
        input logic [LOGN-1:0] index
    );
        logic [LOGN-1:0] start_bit;
        begin
            start_bit = circular_start(index);
            fine_shift = start_bit[6:0];
        end
    endfunction

    function automatic logic [2:0] injection_delay(
        input logic [LOGN-1:0] index,
        input integer lane
    );
        logic [8:0] base;
        logic [2:0] source_bank,lane_number;
        begin
            base = base_word(index);
            source_bank=word_bank(base[7:0]);
            lane_number=3'(lane);
            injection_delay = source_bank>=lane_number ? source_bank-lane_number :
                              source_bank+3'(BANKS)-lane_number;
        end
    endfunction

    function automatic logic [2:0] injecting_lane_for_phase(
        input logic [2:0] phase_number,input integer bank_number
    );
        case(phase_number)
            0: injecting_lane_for_phase=3'(bank_number);
            1: injecting_lane_for_phase=3'((bank_number+BANKS-1)%BANKS);
            2: injecting_lane_for_phase=3'((bank_number+BANKS-2)%BANKS);
            3: injecting_lane_for_phase=BANKS>3 ? 3'((bank_number+BANKS-3)%BANKS):3'd0;
            4: injecting_lane_for_phase=BANKS>4 ? 3'((bank_number+BANKS-4)%BANKS):3'd0;
            5: injecting_lane_for_phase=BANKS>5 ? 3'((bank_number+BANKS-5)%BANKS):3'd0;
            default: injecting_lane_for_phase=3'd0;
        endcase
    endfunction

    function automatic logic [3:0] active_lanes(
        input logic [6:0] total_weight,
        input logic [4:0] group_number
    );
        integer remaining;
        begin
            remaining = total_weight - group_number*BANKS;
            if (remaining >= BANKS)
                active_lanes = BANKS;
            else if (remaining > 0)
                active_lanes = remaining[3:0];
            else
                active_lanes = '0;
        end
    endfunction

    function automatic logic [10:0] contribution_total(
        input logic [3:0] lanes
    );
        contribution_total = (lanes << 7) + (lanes << 3) +
                             (lanes << 1) + lanes;
    endfunction

    function automatic logic [3:0] popcount8(input logic [7:0] value);
        logic [3:0] count;
        begin
            count = '0;
            for (int bit_idx = 0; bit_idx < 8; bit_idx++)
                count = count + value[bit_idx];
            popcount8 = count;
        end
    endfunction

    function automatic logic [B-1:0] funnel_shift(
        input logic [B-1:0] low_word,
        input logic [B-1:0] high_word,
        input logic [6:0] shift
    );
        logic [2*B-1:0] joined_words;
`ifdef HQC_NARROW_FUNNEL
        logic [B+31:0] coarse;
        logic [B+7:0] middle;
        logic [B+1:0] fine;
`endif
        begin
            joined_words = {high_word, low_word};
`ifdef HQC_NARROW_FUNNEL
            // Consume the largest offset first; only keep bits that a
            // remaining offset can still move into the B-bit result.
            case (shift[6:5])
                2'd0: coarse = joined_words[0 +: B+32];
                2'd1: coarse = joined_words[32 +: B+32];
                2'd2: coarse = joined_words[64 +: B+32];
                2'd3: coarse = joined_words[96 +: B+32];
                default: coarse = 'x;
            endcase
            case (shift[4:3])
                2'd0: middle = coarse[0 +: B+8];
                2'd1: middle = coarse[8 +: B+8];
                2'd2: middle = coarse[16 +: B+8];
                2'd3: middle = coarse[24 +: B+8];
                default: middle = 'x;
            endcase
            case (shift[2:1])
                2'd0: fine = middle[0 +: B+2];
                2'd1: fine = middle[2 +: B+2];
                2'd2: fine = middle[4 +: B+2];
                2'd3: fine = middle[6 +: B+2];
                default: fine = 'x;
            endcase
            funnel_shift = shift[0] ? fine[1 +: B] : fine[0 +: B];
`else
            funnel_shift = joined_words >> shift;
`endif
        end
    endfunction

    always_comb begin
        idx_re = 1'b0;
        idx_group = group_q;
        if (state == ST_IDX_REQ) begin
            idx_re = 1'b1;
        end else if (state == ST_RUN && !prefetch_requested_q &&
                     group_q + 1'b1 < group_count_q) begin
            idx_re = 1'b1;
            idx_group = group_q + 1'b1;
        end

        for (int bank = 0; bank < BANKS; bank++) begin
            selected_valid[bank] = 1'b0;
            selected_read[bank] = 1'b0;
            selected_synth[bank] = 1'b0;
            selected_tail_read[bank] = 1'b0;
            selected_hops[bank] = '0;
            selected_source_word[bank] = '0;
            selected_logical_word[bank] = '0;
            selected_stream_count[bank] = '0;
            selected_fine[bank] = '0;
            selected_low_logical[bank] = '0;
            selected_tail5[bank] = '0;
            selected_previous_top5[bank] = '0;
            response_logical_valid[bank] = 1'b0;
            response_logical_data[bank] = '0;
            src_re[bank] = 1'b0;
            contribution_valid[bank] = 1'b0;
            contribution_addr[bank] = '0;
            contribution_data[bank] = '0;
            contribution_valid_vec[bank] = 1'b0;
        end
        for (int lane = 0; lane < BANKS; lane++)
            inject_fire[lane] = 1'b0;

        request_collision = 1'b0;
        if (state == ST_RUN) begin
            // Convert each original-word response into a transient logical
            // word. The doubled stream is never written to memory.
            for (int bank = 0; bank < BANKS; bank++) begin
                logic direct_word, shifted_word, shifted_body, first_wrap, later_wrap;
                response_logical_valid[bank] = src_rvalid[bank] &&
                    response_valid[bank] && response_token[bank].read &&
                    !response_token[bank].tail_read;
                // Decode the wrap boundaries before the wide data paths.
                direct_word = response_logical_valid[bank] &&
                    response_token[bank].logical_word < 138;
                shifted_word = response_logical_valid[bank] &&
                    response_token[bank].logical_word >= 138;
                shifted_body = shifted_word && response_token[bank].logical_word < 276;
                first_wrap = shifted_word && response_token[bank].logical_word == 138;
                later_wrap = shifted_word && response_token[bank].logical_word > 138;
                response_logical_data[bank] = (src_rdata[bank] & {B{direct_word}}) |
                    {(src_rdata[bank][122:5] & {118{shifted_body}}),
                     (src_rdata[bank][4:0] & {5{shifted_word}}),
                     ((response_token[bank].tail5 & {5{first_wrap}}) |
                      (response_token[bank].previous_top5 & {5{later_wrap}}))};

                if (response_logical_valid[bank] &&
                    (response_token[bank].stream_count != 0)) begin
                    contribution_valid[bank] = 1'b1;
                    contribution_addr[bank] =
                        response_token[bank].stream_count - 1'b1;
                    if (!SHARED_FUNNEL) contribution_data[bank] = funnel_shift(
                        response_token[bank].low_logical,
                        response_logical_data[bank],
                        response_token[bank].fine
                    );
                end else if (response_valid[bank] &&
                             !response_token[bank].read &&
                             response_token[bank].synth) begin
                    contribution_valid[bank] =
                        response_token[bank].stream_count != 0;
                    contribution_addr[bank] =
                        response_token[bank].stream_count - 1'b1;
                    if (!SHARED_FUNNEL) contribution_data[bank] = funnel_shift(
                        response_token[bank].low_logical,
                        '0,
                        response_token[bank].fine
                    );
                end

                // Share the funnel across real and synthetic responses. Moving
                // the narrow branch decision before the shifter avoids two
                // independent seven-level 128-bit selection networks per bank.
                if (SHARED_FUNNEL && contribution_valid[bank])
                    contribution_data[bank] = funnel_shift(
                        response_token[bank].low_logical,
                        response_logical_data[bank],
                        response_token[bank].fine);

                if (contribution_addr[bank] == WORDS-1)
                    contribution_data[bank] =
                        contribution_data[bank] & LAST_MASK;
                contribution_valid_vec[bank] =
                    contribution_valid[bank];
            end

            if (WINDOW_MODE) begin
                // At age t, exactly lane (bank-t) modulo BANKS can inject here.
                // Wide payloads only come from the fixed predecessor; the
                // dynamic selector below carries index metadata, never data.
                for (int bank = 0; bank < BANKS; bank++) begin
                    int previous_bank;
                    int injecting_lane;
                    previous_bank = (bank + BANKS-1) % BANKS;
                    injecting_lane = int'(injecting_lane_for_phase(age_q[2:0],bank));
                    if (payload_valid_q[previous_bank] &&
                        ((payload_q[previous_bank].read &&
                          (READ_AHEAD || src_rvalid[previous_bank])) ||
                         (!payload_q[previous_bank].read && !payload_q[previous_bank].synth))) begin
                        if (!payload_q[previous_bank].read ||
                            payload_q[previous_bank].tail_read ||
                            payload_q[previous_bank].stream_count < WORDS) begin
                            selected_valid[bank] = 1'b1;
                            selected_source_word[bank] = payload_q[previous_bank].source_word;
                            selected_logical_word[bank] = payload_q[previous_bank].logical_word;
                            selected_stream_count[bank] = payload_q[previous_bank].stream_count;
                            selected_fine[bank] = payload_q[previous_bank].fine;
                            selected_low_logical[bank] = payload_q[previous_bank].low_logical;
                            selected_tail5[bank] = payload_q[previous_bank].tail5;
                            selected_previous_top5[bank] = payload_q[previous_bank].previous_top5;
                            if (!payload_q[previous_bank].read) begin
                                selected_read[bank] = payload_q[previous_bank].hops <= 1;
                                selected_hops[bank] = payload_q[previous_bank].hops > 1 ?
                                    payload_q[previous_bank].hops - 1'b1 : '0;
                            end else if (payload_q[previous_bank].tail_read) begin
                                selected_hops[bank] = 3'((BANKS-(WORDS%BANKS))%BANKS);
                                selected_source_word[bank] = '0;
                                selected_tail5[bank] = src_rdata[previous_bank][4:0];
                            end else begin
                                selected_stream_count[bank] = payload_q[previous_bank].stream_count + 1'b1;
                                selected_low_logical[bank] = response_logical_data[previous_bank];
                                selected_previous_top5[bank] = src_rdata[previous_bank][127:123];
                                selected_logical_word[bank] = payload_q[previous_bank].logical_word + 1'b1;
                                if (payload_q[previous_bank].logical_word == 137) begin
                                    selected_read[bank] = 1'b1;
                                    selected_tail_read[bank] = 1'b1;
                                    selected_source_word[bank] = 8'd138;
                                end else if (payload_q[previous_bank].logical_word < 276) begin
                                    selected_read[bank] = 1'b1;
                                    selected_source_word[bank] = payload_q[previous_bank].source_word + 1'b1;
                                end else begin
                                    selected_synth[bank] = 1'b1;
                                end
                            end
                        end
                    end
                    if (lane_active_q[injecting_lane] &&
                        !lane_injected_q[injecting_lane] &&
                        lane_delay_q[injecting_lane] == age_q[2:0] &&
                        word_bank(lane_base_q[injecting_lane][7:0]) == bank[2:0]) begin
                        if (selected_valid[bank]) begin
                            request_collision = 1'b1;
                        end else begin
                            selected_valid[bank] = 1'b1;
                            selected_read[bank] = 1'b1;
                            selected_tail_read[bank] = lane_base_q[injecting_lane] == 138;
                            selected_source_word[bank] = lane_base_q[injecting_lane][7:0];
                            selected_logical_word[bank] = lane_base_q[injecting_lane];
                            selected_stream_count[bank] = '0;
                            selected_fine[bank] = lane_fine_q[injecting_lane];
                            inject_fire[injecting_lane] = 1'b1;
                        end
                    end
                end
            end else begin
            // A memory response advances only to the fixed neighboring bank.
            for (int bank = 0; bank < BANKS; bank++) begin
                int target_bank;
                target_bank = (bank + 1) % BANKS;
                if (src_rvalid[bank] && payload_valid_q[bank] &&
                    payload_q[bank].read) begin
                    if (payload_q[bank].tail_read) begin
                        if (selected_valid[target_bank])
                            request_collision = 1'b1;
                        else begin
                            selected_valid[target_bank] = 1'b1;
                            selected_read[target_bank] = 1'b0;
                            selected_hops[target_bank] = 3'((BANKS-(WORDS%BANKS))%BANKS);
                            selected_source_word[target_bank] = '0;
                            selected_logical_word[target_bank] =
                                payload_q[bank].logical_word;
                            selected_stream_count[target_bank] =
                                payload_q[bank].stream_count;
                            selected_fine[target_bank] =
                                payload_q[bank].fine;
                            selected_low_logical[target_bank] =
                                payload_q[bank].low_logical;
                            selected_tail5[target_bank] =
                                src_rdata[bank][4:0];
                            selected_previous_top5[target_bank] =
                                payload_q[bank].previous_top5;
                        end
                    end else if (payload_q[bank].stream_count < WORDS) begin
                        if (selected_valid[target_bank])
                            request_collision = 1'b1;
                        else begin
                            selected_valid[target_bank] = 1'b1;
                            selected_stream_count[target_bank] =
                                payload_q[bank].stream_count + 1'b1;
                            selected_fine[target_bank] =
                                payload_q[bank].fine;
                            selected_low_logical[target_bank] =
                                response_logical_data[bank];
                            selected_tail5[target_bank] =
                                payload_q[bank].tail5;
                            selected_previous_top5[target_bank] =
                                src_rdata[bank][127:123];

                            if (payload_q[bank].logical_word < 137) begin
                                selected_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] =
                                    payload_q[bank].source_word + 1'b1;
                                selected_logical_word[target_bank] =
                                    payload_q[bank].logical_word + 1'b1;
                            end else if
                                (payload_q[bank].logical_word == 137) begin
                                selected_read[target_bank] = 1'b1;
                                selected_tail_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] = 8'd138;
                                selected_logical_word[target_bank] = 9'd138;
                            end else if
                                (payload_q[bank].logical_word < 276) begin
                                selected_read[target_bank] = 1'b1;
                                selected_source_word[target_bank] =
                                    payload_q[bank].source_word + 1'b1;
                                selected_logical_word[target_bank] =
                                    payload_q[bank].logical_word + 1'b1;
                            end else begin
                                selected_read[target_bank] = 1'b0;
                                selected_synth[target_bank] = 1'b1;
                                selected_logical_word[target_bank] = 9'd277;
                            end
                        end
                    end
                end
            end

            // The 138-to-0 wrap crosses banks 3 through 7 as no-read hops.
            for (int bank = 0; bank < BANKS; bank++) begin
                int target_bank;
                target_bank = (bank + 1) % BANKS;
                if (payload_valid_q[bank] && !payload_q[bank].read &&
                    !payload_q[bank].synth) begin
                    if (selected_valid[target_bank]) begin
                        request_collision = 1'b1;
                    end else begin
                        selected_valid[target_bank] = 1'b1;
                        selected_synth[target_bank] = 1'b0;
                        selected_source_word[target_bank] =
                            payload_q[bank].source_word;
                        selected_logical_word[target_bank] =
                            payload_q[bank].logical_word;
                        selected_stream_count[target_bank] =
                            payload_q[bank].stream_count;
                        selected_fine[target_bank] =
                            payload_q[bank].fine;
                        selected_low_logical[target_bank] =
                            payload_q[bank].low_logical;
                        selected_tail5[target_bank] =
                            payload_q[bank].tail5;
                        selected_previous_top5[target_bank] =
                            payload_q[bank].previous_top5;
                        if (payload_q[bank].hops > 1) begin
                            selected_read[target_bank] = 1'b0;
                            selected_hops[target_bank] =
                                payload_q[bank].hops - 1'b1;
                        end else begin
                            selected_read[target_bank] = 1'b1;
                            selected_hops[target_bank] = '0;
                        end
                    end
                end
            end

            // Injection selects only metadata; the bank data ports remain
            // fixed and never feed an arbitrary lane selector.
            for (int lane = 0; lane < BANKS; lane++) begin
                int target_bank;
                target_bank = word_bank(lane_base_q[lane][7:0]);
                if (lane_active_q[lane] && !lane_injected_q[lane] &&
                    lane_delay_q[lane] == age_q[2:0]) begin
                    if (selected_valid[target_bank]) begin
                        request_collision = 1'b1;
                    end else begin
                        selected_valid[target_bank] = 1'b1;
                        selected_read[target_bank] = 1'b1;
                        selected_tail_read[target_bank] =
                            lane_base_q[lane] == 138;
                        selected_source_word[target_bank] =
                            lane_base_q[lane][7:0];
                        selected_logical_word[target_bank] =
                            lane_base_q[lane];
                        selected_stream_count[target_bank] = '0;
                        selected_fine[target_bank] = lane_fine_q[lane];
                        selected_low_logical[target_bank] = '0;
                        selected_tail5[target_bank] = '0;
                        selected_previous_top5[target_bank] = '0;
                        inject_fire[lane] = 1'b1;
                    end
                end
            end

            end
            for (int bank = 0; bank < BANKS; bank++)
                src_re[bank] =
                    selected_valid[bank] && selected_read[bank];
        end

        contribution_increment = popcount8(contribution_valid_vec);
        partial_write_increment = popcount8(partial_write_event);
        busy = (state != ST_IDLE);
        done = (state == ST_DONE);
        merge_re = (state == ST_MERGE) &&
                   (merge_issue_addr_q < WORDS);

        merged_data = '0;
        for (int bank = 0; bank < BANKS; bank++)
            merged_data = merged_data ^ merge_rdata[bank];
    end

    generate
      if (!RETIRE_WINDOW) begin : g_full_partial
        assign product_rvalid = 1'b0;
        assign product_rdata = '0;
        assign window_output_valid = 1'b0;
        assign window_output_addr = '0;
        assign window_output_data = '0;
        for (genvar bank = 0; bank < BANKS; bank++) begin : g_partial_bank
            (* ram_style = "block" *)
            logic [B-1:0] mem [0:WORDS-1];
            logic [WORDS-1:0] valid_rows_q;
            logic stage_valid_q;
            logic [7:0] stage_addr_q;
            logic [B-1:0] stage_contribution_q;
            logic stage_base_valid_q;
            logic stage_forward_q;
            logic [B-1:0] stage_forward_data_q;
            logic [B-1:0] bank_raw_rdata_q;
            logic merge_rvalid_q;
            logic merge_row_valid_q;
            wire bank_read_en;
            wire [7:0] bank_read_addr;
            wire [B-1:0] stage_base_data;
            wire [B-1:0] stage_write_data;

            assign stage_base_data = stage_forward_q ?
                                     stage_forward_data_q :
                                     bank_raw_rdata_q;
            assign stage_write_data = stage_contribution_q ^
                                      (stage_base_valid_q ?
                                       stage_base_data : '0);
            assign bank_read_en = contribution_valid[bank] || merge_re;
            assign bank_read_addr = contribution_valid[bank] ?
                                    contribution_addr[bank] :
                                    merge_issue_addr_q;
            assign partial_write_event[bank] = stage_valid_q;
            assign merge_rdata[bank] = merge_row_valid_q ?
                                       bank_raw_rdata_q : '0;
            assign merge_rvalid[bank] = merge_rvalid_q;
            assign src_row[bank] = word_row(selected_source_word[bank]);

            if (BRAM_ACCUM) begin : g_bram_mem
`ifdef HQC_VIVADO
                // Use read-first BRAM and explicit RAW forwarding. Series-7
                // SDP block RAM does not support mixed-port write-first mode.
                xpm_memory_sdpram #(
                    .ADDR_WIDTH_A(8), .ADDR_WIDTH_B(8),
                    .BYTE_WRITE_WIDTH_A(B), .CLOCKING_MODE("common_clock"),
                    .ECC_MODE("no_ecc"), .MEMORY_INIT_FILE("none"),
                    .MEMORY_INIT_PARAM("0"), .MEMORY_PRIMITIVE("block"),
                    .MEMORY_SIZE(256*B), .READ_DATA_WIDTH_B(B),
                    .READ_LATENCY_B(1), .WRITE_DATA_WIDTH_A(B),
                    .WRITE_MODE_B("read_first"), .USE_MEM_INIT(0),
                    .SIM_ASSERT_CHK(1)
                ) u_mem (
                    .clka(clk), .clkb(clk), .ena(stage_valid_q),
                    .wea(stage_valid_q), .addra(stage_addr_q), .dina(stage_write_data),
                    .enb(bank_read_en), .addrb(bank_read_addr), .doutb(bank_raw_rdata_q),
                    .rstb(1'b0), .regceb(1'b1), .sleep(1'b0),
                    .injectsbiterra(1'b0), .injectdbiterra(1'b0),
                    .sbiterrb(), .dbiterrb()
                );
`else
                always_ff @(posedge clk) begin
                    if (stage_valid_q) mem[stage_addr_q] <= stage_write_data;
                    if (bank_read_en) bank_raw_rdata_q <= mem[bank_read_addr];
                end
`endif
            end else begin : g_read_first
                always_ff @(posedge clk) begin
                    if (stage_valid_q) mem[stage_addr_q] <= stage_write_data;
                    if (bank_read_en) bank_raw_rdata_q <= mem[bank_read_addr];
                end
            end

            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    valid_rows_q <= '0;
                    stage_valid_q <= 1'b0;
                    stage_addr_q <= '0;
                    stage_contribution_q <= '0;
                    stage_base_valid_q <= 1'b0;
                    stage_forward_q <= 1'b0;
                    stage_forward_data_q <= '0;
                    merge_rvalid_q <= 1'b0;
                    merge_row_valid_q <= 1'b0;
                end else begin
                    if (start)
                        valid_rows_q <= '0;

                    if (stage_valid_q)
                        valid_rows_q[stage_addr_q] <= 1'b1;

                    merge_rvalid_q <= merge_re;
                    if (merge_re)
                        merge_row_valid_q <=
                            valid_rows_q[merge_issue_addr_q];

                    stage_valid_q <= contribution_valid[bank];
                    if (contribution_valid[bank]) begin
                        stage_addr_q <= contribution_addr[bank];
                        stage_contribution_q <= contribution_data[bank];
                        stage_base_valid_q <=
                            valid_rows_q[contribution_addr[bank]] ||
                            (stage_valid_q &&
                             stage_addr_q == contribution_addr[bank]);
                        stage_forward_q <=
                            stage_valid_q &&
                            stage_addr_q == contribution_addr[bank];
                        stage_forward_data_q <= stage_write_data;
                    end
                end
            end
        end
      end else begin : g_window
        wire [B-1:0] retiring_data [0:BANKS-1];
        logic [WINDOW_ADDR_W-1:0] retire_slot_early_q;
        // Stable before the coincident core/MMCM edge, independent of clock
        // simulation delta ordering and with a real half-cycle setup budget.
        always_ff @(negedge clk)
            retire_slot_early_q<=WINDOW_ADDR_W'(window_retire_addr)+1'b1;
        logic [B-1:0] retiring_xor;
        (* ram_style = "block" *) logic [B-1:0] result_mem [0:WORDS-1];
        logic [B-1:0] result_raw_q;
        logic result_stage_valid_q;
        logic result_stage_first_q;
        logic [7:0] result_stage_addr_q;
        logic [B-1:0] result_stage_data_q;
        logic merge_valid_q;
        logic product_valid_q;
        wire consumer_re = RESIDENT_PRODUCT && product_re;
        wire consumer_we = RESIDENT_PRODUCT && product_we;
        assign product_rvalid = RESIDENT_PRODUCT && product_valid_q;
        assign product_rdata = RESIDENT_PRODUCT ? result_raw_q : '0;
        wire [B-1:0] result_write_data = result_stage_data_q ^
                               (result_stage_first_q ? '0 : result_raw_q);
        assign window_output_valid = result_stage_valid_q &&
                                      group_q + 1'b1 == group_count_q;
        assign window_output_addr = result_stage_addr_q;
        assign window_output_data = result_write_data;

        always_comb begin
            retiring_xor = '0;
            for (int bank = 0; bank < BANKS; bank++)
                retiring_xor = retiring_xor ^ retiring_data[bank];
        end

        // One global partial result. Consecutive retirements use distinct
        // addresses, so the synchronous RMW does not need a forwarding mux.
        always_ff @(posedge clk) begin
            if (result_stage_valid_q || consumer_we)
                result_mem[consumer_we ? product_waddr : result_stage_addr_q] <=
                    consumer_we ? product_wdata : result_write_data;
            if (window_retire || merge_re || consumer_re)
                result_raw_q <= result_mem[consumer_re ? product_raddr :
                    (window_retire ? window_retire_addr : merge_issue_addr_q)];
        end
        always_ff @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                result_stage_valid_q <= 1'b0;
                result_stage_first_q <= 1'b0;
                result_stage_addr_q <= '0;
                result_stage_data_q <= '0;
                merge_valid_q <= 1'b0;
                product_valid_q <= 1'b0;
            end else begin
                result_stage_valid_q <= window_retire;
                merge_valid_q <= merge_re;
                product_valid_q <= consumer_re;
                if (window_retire) begin
                    result_stage_first_q <= group_q == 0;
                    result_stage_addr_q <= window_retire_addr;
                    result_stage_data_q <= retiring_xor;
                end
            end
        end

`ifndef SYNTHESIS
        always @(posedge clk)
            if (rst_n && (consumer_re || consumer_we)) begin
                assert (!window_retire && !merge_re && !result_stage_valid_q)
                    else $fatal(1, "product RAM ownership overlap");
                assert ((!consumer_re || product_raddr < WORDS) &&
                        (!consumer_we || product_waddr < WORDS))
                    else $fatal(1, "product RAM consumer address out of range");
            end
`endif

        for (genvar bank = 0; bank < BANKS; bank++) begin : g_bank
            // One staged physical read, with a known-ahead retirement address.
            logic [WINDOW_SLOTS-1:0] valid_q;
            wire [WINDOW_ADDR_W-1:0] write_slot = contribution_addr[bank][WINDOW_ADDR_W-1:0];
            wire [WINDOW_ADDR_W-1:0] retire_slot = window_retire_addr[WINDOW_ADDR_W-1:0];
            hqc_retire_ram16_early #(.W(B)) u_retire(
                .clk,.clk_fast,.rst_fast,
                .we(contribution_valid[bank]),.base_valid(valid_q[write_slot]),
                .retire_valid(window_retire && valid_q[retire_slot]),
                .wa(write_slot),.ra_early(retire_slot_early_q),
                .contribution(contribution_data[bank]),.retired(retiring_data[bank])
            );
            assign partial_write_event[bank] = contribution_valid[bank];
            assign src_row[bank] = word_row(selected_source_word[bank]);
            assign merge_rdata[bank] = bank == 0 ? result_raw_q : '0;
            assign merge_rvalid[bank] = merge_valid_q;

            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    valid_q <= '0;
                else if (start || (state == ST_RUN && window_group_done))
                    valid_q <= '0;
                else begin
                    if (window_retire)
                        valid_q[retire_slot] <= 1'b0;
                    if (contribution_valid[bank])
                        valid_q[write_slot] <= 1'b1;
                end
            end
`ifndef SYNTHESIS
            logic [7:0] debug_addr [0:WINDOW_SLOTS-1];
            always_ff @(posedge clk) begin
                if (rst_n && contribution_valid[bank]) begin
                    assert (!valid_q[write_slot] ||
                            debug_addr[write_slot] == contribution_addr[bank])
                        else $fatal(1, "window overwrites live word bank=%0d", bank);
                    assert (window_cycle_q < RETIRE_DELAY ||
                            contribution_addr[bank] > window_retire_addr)
                        else $fatal(1, "late contribution bank=%0d word=%0d cycle=%0d",
                                    bank, contribution_addr[bank], window_cycle_q);
                    debug_addr[write_slot] <= contribution_addr[bank];
                end
                if (rst_n && window_retire && valid_q[retire_slot])
                    assert (debug_addr[retire_slot] == window_retire_addr)
                        else $fatal(1, "window retirement tag mismatch bank=%0d", bank);
                if (rst_n && state == ST_RUN && window_group_done)
                    assert (valid_q == 0)
                        else $fatal(1, "window did not drain bank=%0d", bank);
            end
`endif
        end
      end
    endgenerate

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            weight_q <= '0;
            group_q <= '0;
            group_count_q <= '0;
            age_q <= '0;
            prefetch_requested_q <= 1'b0;
            prefetch_valid_q <= 1'b0;
            contribution_count_q <= '0;
            partial_write_count_q <= '0;
            expected_contributions_q <= '0;
            merge_issue_addr_q <= '0;
            merge_response_addr_q <= '0;
            merge_response_valid <= 1'b0;
            result_we <= 1'b0;
            result_waddr <= '0;
            result_wdata <= '0;
            for (int lane = 0; lane < BANKS; lane++) begin
                lane_active_q[lane] <= 1'b0;
                lane_injected_q[lane] <= 1'b0;
                lane_base_q[lane] <= '0;
                lane_fine_q[lane] <= '0;
                lane_delay_q[lane] <= '0;
                prefetch_idx_q[lane] <= '0;
                payload_valid_q[lane] <= 1'b0;
                payload_q[lane] <= '0;
            end
        end else begin
            result_we <= 1'b0;
            if (RETIRE_WINDOW && window_output_valid) begin
                result_we <= 1'b1;
                result_waddr <= window_output_addr;
                result_wdata <= window_output_data;
            end
            merge_response_valid <= merge_re;
            if (merge_re) begin
                merge_response_addr_q <= merge_issue_addr_q;
                merge_issue_addr_q <= merge_issue_addr_q + 1'b1;
            end

            for (int bank = 0; bank < BANKS; bank++) begin
                payload_valid_q[bank] <= selected_valid[bank] &&
                                         (state == ST_RUN);
                if (selected_valid[bank] && state == ST_RUN) begin
                    payload_q[bank].read <= selected_read[bank];
                    payload_q[bank].tail_read <=
                        selected_tail_read[bank];
                    payload_q[bank].synth <= selected_synth[bank];
                    payload_q[bank].hops <= selected_hops[bank];
                    payload_q[bank].source_word <=
                        selected_source_word[bank];
                    payload_q[bank].logical_word <=
                        selected_logical_word[bank];
                    payload_q[bank].stream_count <=
                        selected_stream_count[bank];
                    payload_q[bank].fine <= selected_fine[bank];
                    if (!READ_AHEAD) begin
                        payload_q[bank].low_logical <= selected_low_logical[bank];
                        payload_q[bank].tail5 <= selected_tail5[bank];
                        payload_q[bank].previous_top5 <= selected_previous_top5[bank];
                    end
                end
            end

            case (state)
                ST_IDLE: begin
                    prefetch_requested_q <= 1'b0;
                    prefetch_valid_q <= 1'b0;
                    if (start) begin
                        weight_q <= weight;
                        group_q <= '0;
                        group_count_q <= (weight + BANKS-1) / BANKS;
                        state <= (weight == 0) ? ST_DONE : ST_IDX_REQ;
                    end
                end

                ST_IDX_REQ: state <= ST_IDX_WAIT;

                ST_IDX_WAIT: begin
                    if (&idx_rvalid) begin
                        for (int lane = 0; lane < BANKS; lane++) begin
                            lane_active_q[lane] <= (lane < weight_q);
                            lane_injected_q[lane] <= 1'b0;
                            lane_base_q[lane] <= base_word(idx_rdata[lane]);
                            lane_fine_q[lane] <= fine_shift(idx_rdata[lane]);
                            lane_delay_q[lane] <=
                                injection_delay(idx_rdata[lane], lane);
                        end
                        age_q <= '0;
                        contribution_count_q <= '0;
                        partial_write_count_q <= '0;
                        expected_contributions_q <=
                            contribution_total(active_lanes(weight_q, 0));
                        prefetch_requested_q <= 1'b0;
                        prefetch_valid_q <= 1'b0;
                        state <= ST_RUN;
                    end
                end

                ST_RUN: begin
                    if (age_q < BANKS-1) age_q <= age_q + 1'b1;
                    for (int lane = 0; lane < BANKS; lane++)
                        if (inject_fire[lane])
                            lane_injected_q[lane] <= 1'b1;

                    contribution_count_q <=
                        contribution_count_q + contribution_increment;
                    partial_write_count_q <=
                        partial_write_count_q + partial_write_increment;

                    if (idx_re) prefetch_requested_q <= 1'b1;
                    if (prefetch_requested_q && (&idx_rvalid)) begin
                        for (int lane = 0; lane < BANKS; lane++)
                            prefetch_idx_q[lane] <= idx_rdata[lane];
                        prefetch_valid_q <= 1'b1;
                    end

                    if (expected_contributions_q != 0 &&
                        (!RETIRE_WINDOW || window_group_done) &&
                        partial_write_count_q + partial_write_increment ==
                        expected_contributions_q) begin
                        if (group_q + 1'b1 < group_count_q) begin
                            for (int lane = 0; lane < BANKS; lane++) begin
                                lane_active_q[lane] <=
                                    group_q*BANKS + BANKS + lane < weight_q;
                                lane_injected_q[lane] <= 1'b0;
                                lane_base_q[lane] <=
                                    base_word(prefetch_idx_q[lane]);
                                lane_fine_q[lane] <=
                                    fine_shift(prefetch_idx_q[lane]);
                                lane_delay_q[lane] <=
                                    injection_delay(prefetch_idx_q[lane],
                                                    lane);
                            end
                            group_q <= group_q + 1'b1;
                            age_q <= '0;
                            contribution_count_q <= '0;
                            partial_write_count_q <= '0;
                            expected_contributions_q <= contribution_total(
                                active_lanes(weight_q, group_q + 1'b1));
                            prefetch_requested_q <= 1'b0;
                            prefetch_valid_q <= 1'b0;
                        end else begin
                            merge_issue_addr_q <= '0;
                            merge_response_valid <= 1'b0;
                            state <= RETIRE_WINDOW ? ST_MERGE_DRAIN : ST_MERGE;
                        end
                    end
                end

                ST_MERGE: begin
                    if (merge_response_valid && (&merge_rvalid)) begin
                        result_we <= 1'b1;
                        result_waddr <= merge_response_addr_q;
                        result_wdata <=
                            (merge_response_addr_q == WORDS-1) ?
                            (merged_data & LAST_MASK) : merged_data;
                        if (merge_response_addr_q == WORDS-1)
                            state <= ST_MERGE_DRAIN;
                    end
                end

                ST_MERGE_DRAIN: state <= ST_DONE;
                ST_DONE: state <= ST_IDLE;
                default: state <= ST_IDLE;
            endcase
        end
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (rst_n && state == ST_RUN) begin
            assert (!request_collision)
                else $fatal(1, "L8 cross-bank schedule generated a collision");
            for (int bank = 0; bank < BANKS; bank++) begin
                assert (!src_rvalid[bank] ||
                        (response_valid[bank] && response_token[bank].read))
                    else $fatal(1, "operand response without request metadata");
                if (READ_AHEAD && response_valid[bank] && response_token[bank].read)
                    assert (src_rvalid[bank])
                        else $fatal(1, "read-ahead operand response missed its slot");
                if (selected_valid[bank] && selected_read[bank]) begin
                    assert (selected_source_word[bank] < WORDS)
                        else $fatal(1, "original source word is out of range");
                    assert (word_bank(selected_source_word[bank]) ==
                            bank[2:0])
                        else $fatal(1, "request routed to a non-local bank");
                end
            end
        end
        if (rst_n && state == ST_RUN &&
            group_q + 1'b1 < group_count_q &&
            partial_write_count_q + partial_write_increment ==
            expected_contributions_q)
            assert (prefetch_valid_q)
                else $fatal(1, "next index group was not prefetched");
    end
`endif

    initial begin
        if (READ_AHEAD < 0 || READ_AHEAD > 2)
            $error("READ_AHEAD must be 0, 1 or 2");
        if (READ_AHEAD && !RETIRE_WINDOW)
            $error("READ_AHEAD requires the window accumulator");
        if (RESIDENT_PRODUCT && !RETIRE_WINDOW)
            $error("RESIDENT_PRODUCT requires the window accumulator");
        if (N != 17669 || B != 128 || WORDS != 139 || (BANKS != 3 && BANKS != 6))
            $error("hqc_sparse_mul_b128_l8 is specialized for HQC-128");
    end
endmodule
