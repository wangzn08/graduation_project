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
`ifndef HQC_RANGE_DIRECT_PRODUCT
    logic [46:0] n_product_q, i_product_q;
    logic [6:0] index_first_q, index_second_q;
    wire [46:0] difference = n_product_q - i_product_q;
`endif
    logic [2:0] valid_q;
    assign out_valid = valid_q[2];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            valid_q <= '0;
        else
            valid_q <= {valid_q[1:0], in_valid};
    end

    // 17669 = 2^14 + 2^10 + 2^8 + 2^2 + 1. Retain all 47 bits
    // so the final subtraction includes the low-word borrow.
`ifdef HQC_RANGE_DIRECT_PRODUCT
`define HQC_RANGE_COMPRESSOR
`elsif HQC_RANGE_CSA
`define HQC_RANGE_COMPRESSOR
`endif
`ifdef HQC_RANGE_COMPRESSOR
    typedef struct packed {
        logic [46:0] sum;
        logic [46:0] carry;
    } csa_pair_t;
    function automatic csa_pair_t compress(
        input logic [46:0] a, b, c
    );
        return {a ^ b ^ c, ((a & b) | (a & c) | (b & c)) << 1};
    endfunction
`undef HQC_RANGE_COMPRESSOR
`endif

`ifdef HQC_RANGE_DIRECT_PRODUCT
    logic [31:0] random_q;
    logic [8:0] coefficient_lo_q;
    logic [6:0] index_q;
    wire [46:0] xr = {15'b0, random_q};
    wire [46:0] t [0:11];
    for (genvar i=0; i<9; i++)
        assign t[i] = coefficient_lo_q[i] ? xr << i : 47'd0;
    assign t[9] = xr << 10;
    assign t[10] = xr << 14;
    assign t[11] = {8'd0, index_q, 32'd0};

    // Keep the random input register separate from the multiplier.
    // The index correction is another carry-save term, not a post-adder.
    wire csa_pair_t a0 = compress(t[0], t[1], t[2]);
    wire csa_pair_t a1 = compress(t[3], t[4], t[5]);
    wire csa_pair_t a2 = compress(t[6], t[7], t[8]);
    wire csa_pair_t a3 = compress(t[9], t[10], t[11]);
    wire csa_pair_t b0 = compress(a0.sum, a1.sum, a2.sum);
    wire csa_pair_t b1 = compress(a3.sum, a0.carry, a1.carry);
    wire csa_pair_t c0 = compress(a2.carry, a3.carry, b0.sum);
    wire csa_pair_t c1 = compress(b0.carry, b1.sum, b1.carry);
    wire csa_pair_t d0 = compress(c0.sum, c0.carry, c1.sum);
    wire csa_pair_t e0 = compress(d0.sum, d0.carry, c1.carry);
    csa_pair_t product_pair_q;
    wire [46:0] full_product = product_pair_q.sum + product_pair_q.carry;

    always_ff @(posedge clk) begin
        if (in_valid) begin
            random_q <= random_word;
            // For 7-bit i, (17669-i) has fixed bits 14 and 10.
            coefficient_lo_q <= 9'h105 - {2'b0, index};
            index_q <= index;
        end
        if (valid_q[0]) product_pair_q <= e0;
        if (valid_q[1]) candidate <= full_product[46:32];
    end
`else

`ifdef HQC_RANGE_CSA
    wire [46:0] term [0:6];
    for (genvar i=0; i<7; i++)
        assign term[i] = index[i] ? x << i : 47'd0;

    // Independent level-one compressors; no carry propagation before
    // the first register. Stage two resolves one addition per product.
    wire csa_pair_t i0 = compress(term[0], term[1], term[2]);
    wire csa_pair_t i1 = compress(term[3], term[4], term[5]);
    wire csa_pair_t i2 = compress(i0.sum, i1.sum, term[6]);
    wire csa_pair_t i3 = compress(i0.carry, i1.carry, i2.carry);
    wire csa_pair_t i4 = compress(i2.sum, i3.sum, i3.carry);
    wire csa_pair_t n0 = compress(x << 14, x << 10, x << 8);
    wire csa_pair_t n1 = compress(x, x << 2, n0.sum);
    wire csa_pair_t n2 = compress(n0.carry, n1.sum, n1.carry);
    csa_pair_t n_pair_q, i_pair_q;
`else
    logic [46:0] n_low_q, n_high_q, i_low_q, i_high_q;
`endif
    always_ff @(posedge clk) begin
        if (in_valid) begin
`ifdef HQC_RANGE_CSA
            n_pair_q <= n2;
            i_pair_q <= i4;
`else
            n_high_q <= (x << 14) + (x << 10) + (x << 8);
            n_low_q <= (x << 2) + x;
            i_low_q <= (index[0] ? x : 47'b0) +
                       (index[1] ? x << 1 : 47'b0) +
                       (index[2] ? x << 2 : 47'b0) +
                       (index[3] ? x << 3 : 47'b0);
            i_high_q <= (index[4] ? x << 4 : 47'b0) +
                        (index[5] ? x << 5 : 47'b0) +
                        (index[6] ? x << 6 : 47'b0);
`endif
            index_first_q <= index;
        end
        if (valid_q[0]) begin
`ifdef HQC_RANGE_CSA
            n_product_q <= n_pair_q.sum + n_pair_q.carry;
            i_product_q <= i_pair_q.sum + i_pair_q.carry;
`else
            n_product_q <= n_high_q + n_low_q;
            i_product_q <= i_high_q + i_low_q;
`endif
            index_second_q <= index_first_q;
        end
        if (valid_q[1])
            candidate <= {8'b0, index_second_q} + difference[46:32];
    end
`endif
endmodule
