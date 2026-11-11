// HQC-128 comparison core: one sparse term per LANES-word source scan.
// Memory reads sampled at C0 are visible after C1 (direct) or C2
// (registered fast capture). In the latter mode a same-cycle write
// commits in phase 0, before the accumulator read in phase 1.
(* use_dsp = "no" *)
module hqc_mul_wide_linear #(parameter bit FAST_CAPTURE = 0, parameter int LANES = 8) (
    input  logic clk, rst_n, start,
    input  logic [6:0] weight,
    input  logic idx_we,
    input  logic [6:0] idx_addr,
    input  logic [14:0] idx_data,
    output logic [4:0] src_row,
    output logic [5:0] acc_row [0:LANES-1],
    input  wire [127:0] src_data [0:LANES-1], acc_data [0:LANES-1],
    output logic acc_we,
    output logic [5:0] write_row [0:LANES-1],
    output logic [127:0] write_data [0:LANES-1],
    output logic result_we, busy, done,
    output logic [7:0] result_addr,
    output logic [127:0] result_data
);
    localparam int LB = $clog2(LANES);
    localparam int GROUPS = (140 + LANES - 1) / LANES;
    localparam int CLEAR_ROWS = (288 + LANES - 1) / LANES;
    typedef enum logic [2:0] {IDLE, CLEAR, MAC, DRAIN, FOLD, FLUSH, FINISH} state_e;
    state_e state_q;
    (* ram_style = "distributed" *) logic [14:0] support [0:74];
    logic [6:0] term_q, last_term_q;
    logic [4:0] group_q;
    logic [5:0] clear_q;
    logic [7:0] fold_q;
    wire [14:0] index = support[term_q];
    wire [8:0] base = {1'b0,index[14:7]} + (9'(group_q) << LB);
    logic [127:0] carry_q;

    typedef struct packed {
        logic mac, fold;
        logic [8:0] base;
        logic [6:0] fine;
        logic first, tail;
        logic [7:0] addr;
    } request_t;
    request_t q0, q1, q2;
    wire request_t response = FAST_CAPTURE ? q2 : q1;
    wire issue_mac;
    wire [127:0] acc_value [0:LANES-1];
    for (genvar b=0; b<LANES; b++) begin : g_valid
        if (LANES == 16) begin : g_lazy
            logic [CLEAR_ROWS-1:0] valid_rows;
            logic v0, v1, v2;
            always_ff @(posedge clk) begin
                if (!rst_n || (start && state_q == IDLE)) valid_rows <= '0;
                else if (issue_mac) valid_rows[acc_row[b]] <= 1'b1;
                v0 <= valid_rows[acc_row[b]];
                v1 <= v0;
                v2 <= v1;
            end
            assign acc_value[b] = (FAST_CAPTURE ? v2 : v1) ? acc_data[b] : 128'd0;
        end else begin : g_eager
            assign acc_value[b] = acc_data[b];
        end
    end
    function automatic logic overlaps(input logic [8:0] a, b);
        return a <= b + 9'(LANES-1) && b <= a + 9'(LANES-1);
    endfunction
    // Only overlapping in-flight writes force a bubble. Adjacent bursts
    // within a term are disjoint by construction, including at bank carry.
    assign issue_mac = state_q == MAC &&
                     !(q0.mac && overlaps(base,q0.base)) &&
                     !(q1.mac && overlaps(base,q1.base));
    wire issue_fold = state_q == FOLD;
    wire [8:0] fold_hi0 = {1'b0,fold_q} + 9'd138;
    wire [8:0] fold_hi1 = fold_hi0 + 9'd1;
    wire [127:0] shifted [0:LANES-1];
    wire [127:0] source [0:LANES-1];
    wire [8:0] ret_hi0 = {1'b0,response.addr} + 9'd138;
    wire [8:0] ret_hi1 = ret_hi0 + 9'd1;
    wire [127:0] folded = acc_value[response.addr[LB-1:0]] ^
        {acc_value[ret_hi1[LB-1:0]][4:0],acc_value[ret_hi0[LB-1:0]][127:5]};

    for (genvar b=0; b<LANES; b++) begin : g_shift
        assign source[b] = response.tail && b >= (139 % LANES) ? 128'd0 : src_data[b];
        wire [127:0] prev_word;
        if (b == 0) assign prev_word = response.first ? 128'd0 : carry_q;
        else assign prev_word = source[b-1];
        wire [255:0] joined = {source[b],prev_word} << response.fine;
        assign shifted[b] = joined[255:128];
    end

    always_comb begin
        src_row = group_q;
        acc_we = rst_n && (state_q == CLEAR || response.mac);
        for (int b=0; b<LANES; b++) begin
            logic [LB-1:0] source_lane;
            source_lane = LB'(b) - response.base[LB-1:0];
            acc_row[b] = 6'(base >> LB) + 6'(LB'(b) < base[LB-1:0]);
            if (issue_fold) begin
                acc_row[b] = '0;
                if (LB'(b) == fold_q[LB-1:0]) acc_row[b] = 6'(fold_q >> LB);
                if (LB'(b) == fold_hi0[LB-1:0]) acc_row[b] = 6'(fold_hi0 >> LB);
                if (LB'(b) == fold_hi1[LB-1:0]) acc_row[b] = 6'(fold_hi1 >> LB);
            end
            write_row[b] = state_q == CLEAR ? clear_q :
                           6'(response.base >> LB) + 6'(LB'(b) < response.base[LB-1:0]);
            write_data[b] = state_q == CLEAR ? 128'd0 :
                            acc_value[b] ^ shifted[source_lane];
        end
        result_we = rst_n && response.fold;
        result_addr = response.addr;
        result_data = response.addr == 138 ? {123'd0,folded[4:0]} : folded;
        busy = state_q != IDLE && state_q != FINISH;
        done = state_q == FINISH;
    end

    always_ff @(posedge clk)
        if (idx_we && state_q == IDLE) support[idx_addr] <= idx_data;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state_q <= IDLE;
            q0 <= '0;
            q1 <= '0;
            q2 <= '0;
            group_q <= '0;
            term_q <= '0;
        end else begin
            q0 <= {issue_mac,issue_fold,base,index[6:0],
                   group_q == 0,group_q == GROUPS-1,fold_q};
            q1 <= q0;
            q2 <= q1;
            if (response.mac) carry_q <= source[LANES-1];
            case (state_q)
                IDLE: if (start) begin
                    clear_q <= 0;
                    term_q <= 0;
                    group_q <= 0;
                    last_term_q <= weight - 1'b1;
                    state_q <= LANES == 16 ? MAC : CLEAR;
                end
                CLEAR: if (clear_q == CLEAR_ROWS-1) state_q <= MAC;
                       else clear_q <= clear_q + 1'b1;
                MAC: if (issue_mac) begin
                    if (group_q == GROUPS-1) begin
                        group_q <= 0;
                        if (term_q == last_term_q) state_q <= DRAIN;
                        else term_q <= term_q + 1'b1;
                    end else group_q <= group_q + 1'b1;
                end
                DRAIN: if (!q0.mac && (FAST_CAPTURE || !q1.mac)) begin
                    fold_q <= 0;
                    state_q <= FOLD;
                end
                FOLD: if (fold_q == 138) state_q <= FLUSH;
                      else fold_q <= fold_q + 1'b1;
                FLUSH: if (response.fold && response.addr == 138) state_q <= FINISH;
                FINISH: state_q <= IDLE;
                default: state_q <= IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n && start)
        assert (state_q == IDLE && weight >= 1 && weight <= 75)
            else $fatal(1, "wide multiplier invalid start");
`endif
endmodule
