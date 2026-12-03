// HQC-1 Support2, with public receive and descending retirement addresses.
// Candidate values drive equality and data only, never a storage address.
module hqc_support2_public_scan #(
    parameter int WEIGHT = 76,
    parameter bit FAST_READ = 0,
    parameter bit STREAM_RETIRE = 0,
    parameter bit SINGLE_PREFETCH = 0,
    parameter bit PREMAPPED = 0
) (
    input logic clk, rst_n, start,
    input logic [31:0] rand_word,
    input logic rand_valid,
    output wire rand_ready,
    output wire busy, done,
    output wire idx_valid,
    output wire [6:0] idx_addr,
    output wire [14:0] idx_data
`ifdef HQC_SUPPORT2_RETAIN_SLOTS
    ,output wire [15*WEIGHT-1:0] retained_slots
    ,output wire [WEIGHT-1:0] retained_repairs
`endif
);
    typedef enum logic [2:0] {IDLE, LOAD, READ_INDEX, SELECT_INDEX, COMMIT, FINISH} state_t;
    state_t state_q;
    localparam logic [6:0] LIMIT=7'(WEIGHT);
    logic [6:0] issued_q, stored_q, read_index_q;
    logic [14:0] raw_q[0:WEIGHT-1], head_q, selected_q;
    logic head_duplicate_q;
    logic [WEIGHT-1:0] duplicate_q;
    wire mapped_valid;
    wire [14:0] mapped_value;
    wire [6:0] next_index=read_index_q-1'b1;
    wire [6:0] following_index=read_index_q-7'd2;
    wire prefetch_enable=state_q==READ_INDEX ||
        (state_q==SELECT_INDEX && read_index_q!=0) ||
        (state_q==COMMIT && read_index_q>1);
    logic [6:0] prefetch_cursor_q;
    if (SINGLE_PREFETCH) begin : g_cursor
        always_ff @(posedge clk) begin
            if (!rst_n || (state_q==IDLE && start)) prefetch_cursor_q<=LIMIT-1'b1;
            else if (prefetch_enable && prefetch_cursor_q!=0) prefetch_cursor_q<=prefetch_cursor_q-1'b1;
        end
    end else begin : g_no_cursor
        assign prefetch_cursor_q=0;
    end
    assign rand_ready=state_q==LOAD && issued_q<LIMIT;
    assign busy=state_q!=IDLE;
    assign done=state_q==FINISH;
    assign idx_valid=state_q==COMMIT;
    assign idx_addr=read_index_q;
    assign idx_data=selected_q;

    if (PREMAPPED) begin : g_premapped
        assign mapped_valid=rand_ready && rand_valid;
        assign mapped_value=rand_word[14:0];
    end else begin : g_range
        hqc_fast_range_const u_range(.clk,.rst_n,.in_valid(rand_ready && rand_valid),
            .random_word(rand_word),.index(issued_q),.out_valid(mapped_valid),.candidate(mapped_value));
    end

    for (genvar g=0;g<WEIGHT;g++) begin : g_slot
        // Processed slots need not be masked: they are never read again.
`ifdef HQC_SUPPORT2_RETAIN_SLOTS
        assign retained_slots[15*g+:15]=raw_q[g];
`ifdef HQC_SUPPORT2_RETAIN_FLAGS
        assign retained_repairs[g]=duplicate_q[g];
`else
        assign retained_repairs[g]=0;
`endif
`endif
        always_ff @(posedge clk) begin
            if (state_q==LOAD && mapped_valid && stored_q==7'(g)) raw_q[g]<=mapped_value;
`ifdef HQC_SUPPORT2_RETAIN_SLOTS
`ifndef HQC_SUPPORT2_RETAIN_FLAGS
            else if (state_q==COMMIT && read_index_q==7'(g)) raw_q[g]<=selected_q;
`endif
`endif
            if (!rst_n || (state_q==IDLE && start)) duplicate_q[g]<=0;
`ifdef HQC_SUPPORT2_RETAIN_FLAGS
            else if (state_q==COMMIT && read_index_q>7'(g))
`else
            else if (state_q==COMMIT)
`endif
                duplicate_q[g]<=duplicate_q[g] || raw_q[g]==selected_q;
        end
    end
    if (SINGLE_PREFETCH) begin : g_single_port
        always_ff @(posedge clk) begin
            if (prefetch_enable) head_q<=raw_q[prefetch_cursor_q];
            if (state_q==SELECT_INDEX) selected_q<=head_q;
            if (state_q==COMMIT && read_index_q!=0)
                selected_q<=(duplicate_q[next_index] || head_q==selected_q) ? 15'(next_index) : head_q;
        end
`ifndef SYNTHESIS
        always @(posedge clk) if (rst_n && prefetch_enable)
            assert (prefetch_cursor_q==(state_q==READ_INDEX ? read_index_q :
                state_q==SELECT_INDEX ? next_index : following_index))
                else $fatal(1,"Support2 single prefetch cursor lost index ordering");
`endif
    end else begin : g_multiple_reads
        always_ff @(posedge clk) begin
            if (state_q==READ_INDEX) begin
                if (FAST_READ)
                    selected_q<=duplicate_q[read_index_q] ? 15'(read_index_q) : raw_q[read_index_q];
                else begin
                    head_q<=raw_q[read_index_q];
                    head_duplicate_q<=duplicate_q[read_index_q];
                end
            end
            if (state_q==SELECT_INDEX) begin
                selected_q<=head_duplicate_q ? 15'(read_index_q) : head_q;
                if (STREAM_RETIRE && read_index_q!=0) head_q<=raw_q[next_index];
            end
            if (STREAM_RETIRE && state_q==COMMIT && read_index_q!=0) begin
                // The current commit's equality has not reached duplicate_q yet.
                selected_q<=(duplicate_q[next_index] || head_q==selected_q) ? 15'(next_index) : head_q;
                if (read_index_q>1) head_q<=raw_q[following_index];
            end
        end
    end
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state_q<=IDLE; issued_q<=0; stored_q<=0; read_index_q<=0;
        end else begin
            case (state_q)
                IDLE: if (start) begin
                    issued_q<=0; stored_q<=0; read_index_q<=LIMIT-1'b1; state_q<=LOAD;
                end
                LOAD: begin
                    if (rand_ready && rand_valid) issued_q<=issued_q+1'b1;
                    if (mapped_valid) begin
                        stored_q<=stored_q+1'b1;
                        if (stored_q==LIMIT-1'b1) state_q<=READ_INDEX;
                    end
                end
                READ_INDEX: state_q<=FAST_READ ? COMMIT : SELECT_INDEX;
                SELECT_INDEX: state_q<=COMMIT;
                COMMIT: if (read_index_q==0) state_q<=FINISH;
                else begin read_index_q<=next_index; state_q<=STREAM_RETIRE ? COMMIT : READ_INDEX; end
                FINISH: state_q<=IDLE;
                default: state_q<=IDLE;
            endcase
        end
    end
`ifndef SYNTHESIS
    initial assert (!(FAST_READ && STREAM_RETIRE) && (!SINGLE_PREFETCH || STREAM_RETIRE) &&
                   WEIGHT>=1 && WEIGHT<=127)
        else $fatal(1,"Unsupported public Support2 configuration");
    always @(posedge clk) if (rst_n && idx_valid)
        assert (idx_data>=15'(idx_addr) && idx_data<15'd17669)
            else $fatal(1,"Support2 produced an out-of-range position");
`ifdef HQC_SUPPORT2_RETAIN_FLAGS
    always @(posedge clk) if (rst_n && idx_valid)
        assert (idx_data===(duplicate_q[idx_addr] ? 15'(idx_addr) : raw_q[idx_addr]))
            else $fatal(1,"Retained Support2 repair bit disagrees with commit");
`endif
`endif
endmodule
