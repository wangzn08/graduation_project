// Register the source side so OOC timing sees the input arithmetic paths.
module hqc_support2_public_ooc #(parameter bit FAST_READ=0, STREAM_RETIRE=0, SINGLE_PREFETCH=0) (
    input logic clk,rst_n,start,rand_valid,
    input logic [31:0] rand_word,
    output wire rand_ready,busy,done,idx_valid,
    output wire [6:0] idx_addr,
    output wire [14:0] idx_data
);
    logic start_q, valid_q;
    logic [31:0] word_q;
    wire core_ready;
    assign rand_ready=rst_n && (!valid_q || core_ready);
    always_ff @(posedge clk) begin
        start_q<=rst_n && start;
        if (!rst_n) valid_q<=0;
        else if (rand_ready) valid_q<=rand_valid;
        if (rand_ready && rand_valid) word_q<=rand_word;
    end
    hqc_support2_public_scan #(.FAST_READ(FAST_READ),.STREAM_RETIRE(STREAM_RETIRE),
        .SINGLE_PREFETCH(SINGLE_PREFETCH)) dut(
        .clk,.rst_n,.start(start_q),.rand_word(word_q),.rand_valid(valid_q),
        .rand_ready(core_ready),.busy,.done,.idx_valid,.idx_addr,.idx_data);
endmodule
