// Seven lifetime-managed vectors and one interleaved circular operand cache.
module hqc_kem_mem128 (
    input  logic clk,
    input  logic rst,
    input  hqc_kem_pkg::mem_owner_e owner,
    input  hqc_kem_pkg::vec_slot_e seq_slot,
    input  logic [7:0] seq_addr,
    input  logic seq_we,
    input  logic seq_re,
    input  logic [127:0] seq_wdata,
    output logic [127:0] seq_rdata,
    output logic seq_rvalid,
    input  hqc_kem_pkg::vec_slot_e result_slot,
    input  logic [7:0] result_addr,
    input  logic result_re,
    output logic [127:0] result_rdata,
    output logic result_rvalid,
    input  hqc_kem_pkg::vec_slot_e compare_slot,
    input  logic [7:0] compare_addr,
    input  logic compare_re,
    output logic [127:0] compare_rdata,
    output logic compare_rvalid,
    input  hqc_kem_pkg::vec_slot_e mul_slot,
    input  logic mul_prepare,
    output logic mul_ready,
    input  logic [7:0] mul_bank_re,
    input  wire [5:0] mul_bank_row [0:7],
    output wire [127:0] mul_bank_rdata [0:7],
    output logic [7:0] mul_bank_rvalid,
    output logic owner_conflict,
    output logic [6:0] slot_loaded,
    input  logic key_stream_valid,
    output logic key_stream_ready,
    input  logic ct_stream_valid,
    output logic ct_stream_ready
);
    import hqc_kem_pkg::*;
    localparam int WORDS = VEC128_WORDS;
    logic [127:0] slot_rdata [0:6];
    logic slot_rvalid [0:6];
    logic [2:0] seq_slot_q, result_slot_q, compare_slot_q;
    logic seq_request, result_request, compare_request, mul_request;
    logic seq_accept, result_accept, compare_accept;
    logic seq_cmd_we_q, seq_cmd_re_q, compare_cmd_re_q;
    logic [6:0] seq_cmd_slot_we_q;
    logic [2:0] seq_cmd_slot_q, compare_cmd_slot_q;
    logic [7:0] seq_cmd_addr_q, compare_cmd_addr_q;
    logic [127:0] seq_cmd_wdata_q;
    logic seq_rsp_valid, result_rsp_valid, compare_rsp_valid;
    logic cache_prepare_start, cache_busy, cache_done;
    logic cache_src_re, cache_src_rvalid;
    logic [7:0] cache_src_addr;
    logic [127:0] cache_src_rdata;
    logic [2:0] cache_slot_q;
    logic [7:0] cache_bank_re;
    wire [127:0] cache_bank_rdata [0:7];
    logic [7:0] cache_bank_rvalid;
    logic seq_allowed, result_allowed, compare_allowed, mul_allowed;

    assign seq_allowed = (owner == OWN_LOAD) || (owner == OWN_SEQ) || (owner == OWN_HASH);
    assign result_allowed = (owner == OWN_READ);
    assign compare_allowed = (owner == OWN_SEQ) || (owner == OWN_HASH);
    assign mul_allowed = (owner == OWN_MUL);
    assign seq_request = seq_we || seq_re;
    assign result_request = result_re;
    assign compare_request = compare_re;
    assign mul_request = |mul_bank_re;
    assign seq_accept = seq_allowed && seq_re && !cache_busy;
    assign result_accept = result_allowed && result_re;
    assign compare_accept = compare_allowed && compare_re &&
                            !(seq_re && seq_slot == compare_slot);
    assign cache_prepare_start = seq_allowed && mul_prepare && !cache_busy;
    assign cache_bank_re = (mul_allowed && mul_ready) ? mul_bank_re : '0;
    assign owner_conflict = (seq_request && !seq_allowed) ||
                            (result_request && !result_allowed) ||
                            (compare_request && (!compare_allowed ||
                             (seq_re && seq_slot == compare_slot))) ||
                            (mul_request && !mul_allowed) ||
                            (mul_prepare && !seq_allowed);
    assign ct_stream_ready = (owner == OWN_LOAD);
    assign key_stream_ready = (owner == OWN_LOAD) && !ct_stream_valid;

    genvar s;
    generate
        for (s = 0; s < 7; s++) begin : g_slot
            logic slot_we, slot_re;
            logic [7:0] slot_waddr, slot_raddr;
            logic [127:0] slot_wdata;
            always_comb begin
                slot_we = seq_cmd_slot_we_q[s];
                slot_waddr = seq_cmd_addr_q;
                slot_wdata = seq_cmd_wdata_q;
                slot_re = 1'b0;
                slot_raddr = '0;
                if (cache_busy && cache_src_re &&
                    (cache_slot_q == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = cache_src_addr;
                end else if (result_accept && (result_slot == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = result_addr;
                end else if (compare_cmd_re_q && (compare_cmd_slot_q == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = compare_cmd_addr_q;
                end else if (seq_cmd_re_q && (seq_cmd_slot_q == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = seq_cmd_addr_q;
                end
            end
            hqc_vec128_bram #(.MASK_LAST(s != 2)) u_vec (
                .clk, .rst, .we(slot_we), .waddr(slot_waddr), .wdata(slot_wdata),
                .re(slot_re), .raddr(slot_raddr), .rdata(slot_rdata[s]), .rvalid(slot_rvalid[s])
            );
        end
    endgenerate

    assign cache_src_rvalid = slot_rvalid[cache_slot_q];
    assign cache_src_rdata = slot_rdata[cache_slot_q];

    hqc_mul_operand_banked8 u_mul_operand (
        .clk,
        .rst,
        .prepare_start(cache_prepare_start),
        .prepare_busy(cache_busy),
        .prepare_done(cache_done),
        .src_re(cache_src_re),
        .src_addr(cache_src_addr),
        .src_rdata(cache_src_rdata),
        .src_rvalid(cache_src_rvalid),
        .bank_re(cache_bank_re),
        .bank_row(mul_bank_row),
        .bank_rdata(cache_bank_rdata),
        .bank_rvalid(cache_bank_rvalid)
    );

    generate
        for (genvar bank = 0; bank < 8; bank++) begin : g_mul_bank_output
            assign mul_bank_rdata[bank] = cache_bank_rdata[bank];
        end
    endgenerate
    assign mul_bank_rvalid = cache_bank_rvalid;

    always_ff @(posedge clk) begin
        if (rst) begin
            slot_loaded <= '0;
            seq_slot_q <= SLOT0;
            result_slot_q <= SLOT0;
            compare_slot_q <= SLOT0;
            cache_slot_q <= SLOT0;
            seq_rsp_valid <= 1'b0;
            result_rsp_valid <= 1'b0;
            compare_rsp_valid <= 1'b0;
            mul_ready <= 1'b0;
            seq_cmd_we_q <= 1'b0;
            seq_cmd_re_q <= 1'b0;
            compare_cmd_re_q <= 1'b0;
            seq_cmd_slot_we_q <= '0;
            seq_cmd_slot_q <= SLOT0;
            compare_cmd_slot_q <= SLOT0;
            seq_cmd_addr_q <= '0;
            compare_cmd_addr_q <= '0;
            seq_cmd_wdata_q <= '0;
        end else begin
            seq_rsp_valid <= seq_cmd_re_q;
            result_rsp_valid <= result_accept;
            compare_rsp_valid <= compare_cmd_re_q;
            seq_cmd_we_q <= seq_allowed && seq_we;
            seq_cmd_re_q <= seq_accept;
            compare_cmd_re_q <= compare_accept;
            for (int slot = 0; slot < 7; slot++) begin
                seq_cmd_slot_we_q[slot] <= seq_allowed && seq_we &&
                                           (seq_slot == vec_slot_e'(slot));
            end
            if (seq_allowed && (seq_we || seq_re)) begin
                seq_cmd_slot_q <= seq_slot;
                seq_cmd_addr_q <= seq_addr;
                seq_cmd_wdata_q <= seq_wdata;
            end
            if (compare_accept) begin
                compare_cmd_slot_q <= compare_slot;
                compare_cmd_addr_q <= compare_addr;
            end
            if (seq_cmd_we_q && (seq_cmd_addr_q < WORDS)) slot_loaded[seq_cmd_slot_q] <= 1'b1;
            if (seq_cmd_re_q) seq_slot_q <= seq_cmd_slot_q;
            if (result_accept) result_slot_q <= result_slot;
            if (compare_cmd_re_q) compare_slot_q <= compare_cmd_slot_q;
            if (cache_prepare_start) begin
                cache_slot_q <= mul_slot;
                mul_ready <= 1'b0;
            end
            if (cache_done)
                mul_ready <= 1'b1;
        end
    end

    always_comb begin
        seq_rdata = slot_rdata[seq_slot_q];
        seq_rvalid = seq_rsp_valid;
        result_rdata = slot_rdata[result_slot_q];
        result_rvalid = result_rsp_valid;
        compare_rdata = slot_rdata[compare_slot_q];
        compare_rvalid = compare_rsp_valid;
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (!(seq_request && !seq_allowed)) else $error("hqc_kem_mem128 sequencer owner conflict");
            assert (!(result_request && !result_allowed)) else $error("hqc_kem_mem128 result owner conflict");
            assert (!(compare_request && !compare_allowed)) else $error("hqc_kem_mem128 compare owner conflict");
            assert (!(compare_request && seq_re && seq_slot == compare_slot))
                else $error("hqc_kem_mem128 compare/sequence same-slot collision");
            assert (!(mul_request && !mul_allowed)) else $error("hqc_kem_mem128 multiplier owner conflict");
            assert (!(mul_prepare && !seq_allowed)) else $error("hqc_kem_mem128 prepare owner conflict");
        end
    end
`endif
endmodule
