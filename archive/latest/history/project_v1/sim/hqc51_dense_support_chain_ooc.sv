module hqc51_dense_support_chain_ooc (
    input logic clk,rst_n,start,rand_valid,
    input logic [31:0] rand_word,
    output wire rand_ready,busy,word_valid,done,
    output wire [9:0] word_addr,
    output wire [31:0] word_data
);
    wire sample_busy,dense_busy,sample_done,core_ready,idx_valid;
    wire [14:0] idx_data;
    wire [1139:0] retained_slots;
    wire [75:0] retained_repairs;
    logic start_q,valid_q;
    logic [31:0] word_q;
    assign busy=sample_busy || dense_busy || start_q;
    assign rand_ready=rst_n && (!valid_q || core_ready);
    always_ff @(posedge clk) begin
        start_q<=rst_n && start && !busy;
        if (!rst_n) valid_q<=0;
        else if (rand_ready) valid_q<=rand_valid;
        if (rand_ready && rand_valid) word_q<=rand_word;
    end
`ifdef HQC_SUPPORT2_RETAIN_SLOTS
    localparam bit RETAINED=1;
`else
    localparam bit RETAINED=0;
    assign retained_slots='0;
    assign retained_repairs='0;
`endif
    hqc_support2_public_scan #(.STREAM_RETIRE(1),.SINGLE_PREFETCH(1)) u_sampler(
        .clk,.rst_n,.start(start_q),.rand_word(word_q),.rand_valid(valid_q),.rand_ready(core_ready),
        .busy(sample_busy),.done(sample_done),.idx_valid,.idx_addr(),.idx_data
`ifdef HQC_SUPPORT2_RETAIN_SLOTS
        ,.retained_slots,.retained_repairs
`endif
    );
    hqc51_dense_support_public #(.RETAINED(RETAINED)) u_dense(
        .clk,.rst_n,.start(RETAINED ? sample_done : start_q),
        .index_valid(idx_valid),.index_data(idx_data),.retained_slots,.retained_repairs,.index_ready(),
        .busy(dense_busy),.word_valid,.done,.word_addr,.word_data);
endmodule
