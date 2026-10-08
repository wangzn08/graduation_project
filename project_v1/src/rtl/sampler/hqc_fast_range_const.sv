// Three-stage, II=1 implementation of the official HQC-128 range mapping.
(* use_dsp = "no" *)
module hqc_fast_range_const (
    input logic clk,
    input logic rst_n,
    input logic in_valid,
    input logic [31:0] random_word,
    input logic [6:0] index,
    output logic out_valid,
    output logic [14:0] candidate
);
    wire [46:0] x = {15'b0, random_word};
    logic [46:0] n_low_q, n_high_q, i_low_q, i_high_q;
    logic [46:0] n_product_q, i_product_q;
    logic [6:0] index_first_q, index_second_q;
    logic [2:0] valid_q;
    wire [46:0] difference = n_product_q - i_product_q;
    assign out_valid = valid_q[2];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            valid_q <= '0;
        else
            valid_q <= {valid_q[1:0], in_valid};
    end

    // 17669 = 2^14 + 2^10 + 2^8 + 2^2 + 1. The subtraction
    // retains the low 32 bits so the high-word borrow remains exact.
    always_ff @(posedge clk) begin
        if (in_valid) begin
            n_high_q <= (x << 14) + (x << 10) + (x << 8);
            n_low_q <= (x << 2) + x;
            i_low_q <= (index[0] ? x : 47'b0) +
                       (index[1] ? x << 1 : 47'b0) +
                       (index[2] ? x << 2 : 47'b0) +
                       (index[3] ? x << 3 : 47'b0);
            i_high_q <= (index[4] ? x << 4 : 47'b0) +
                        (index[5] ? x << 5 : 47'b0) +
                        (index[6] ? x << 6 : 47'b0);
            index_first_q <= index;
        end
        if (valid_q[0]) begin
            n_product_q <= n_high_q + n_low_q;
            i_product_q <= i_high_q + i_low_q;
            index_second_q <= index_first_q;
        end
        if (valid_q[1])
            candidate <= {8'b0, index_second_q} + difference[46:32];
    end
endmodule
