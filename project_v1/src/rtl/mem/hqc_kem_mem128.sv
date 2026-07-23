// Seven lifetime-managed 128-bit dense-vector slots and one four-view operand.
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
    input  logic [3:0] mul_re,
    input  wire [7:0] mul_addr [0:3],
    output wire [127:0] mul_rdata [0:3],
    output logic [3:0] mul_rvalid,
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
    logic seq_accept, result_accept, compare_accept, mul_accept;
    logic seq_cmd_we_q, seq_cmd_re_q, compare_cmd_re_q;
    logic [6:0] seq_cmd_slot_we_q;
    logic [2:0] seq_cmd_slot_q, compare_cmd_slot_q;
    logic [7:0] seq_cmd_addr_q, compare_cmd_addr_q;
    logic [127:0] seq_cmd_wdata_q;
    logic seq_rsp_valid, result_rsp_valid, compare_rsp_valid;
    logic [3:0] mul_rsp_valid;
    logic copy_active, copy_capture_valid, copy_write_valid;
    logic [7:0] copy_addr, copy_capture_addr, copy_write_addr, mul_addr0_q;
    logic [2:0] copy_slot, mul_slot_q;
    logic [127:0] copy_write_data;
    logic [127:0] image_rdata [0:2];
    logic image_rvalid [0:2];
    logic seq_allowed, result_allowed, compare_allowed, mul_allowed;

    assign seq_allowed = (owner == OWN_LOAD) || (owner == OWN_SEQ) || (owner == OWN_HASH);
    assign result_allowed = (owner == OWN_READ);
    assign compare_allowed = (owner == OWN_SEQ) || (owner == OWN_HASH);
    assign mul_allowed = (owner == OWN_MUL);
    assign seq_request = seq_we || seq_re;
    assign result_request = result_re;
    assign compare_request = compare_re;
    assign mul_request = |mul_re;
    assign seq_accept = seq_allowed && seq_re && !copy_active;
    assign result_accept = result_allowed && result_re;
    assign compare_accept = compare_allowed && compare_re &&
                            !(seq_re && seq_slot == compare_slot);
    assign mul_accept = mul_allowed && mul_ready && (|mul_re);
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
                if (copy_active && (copy_slot == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = copy_addr;
                end else if (mul_accept && mul_re[0] && (mul_slot == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = mul_addr[0];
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

    genvar i;
    generate
        for (i = 0; i < 3; i++) begin : g_mul_image
            hqc_vec128_bram u_image (
                .clk, .rst, .we(copy_write_valid), .waddr(copy_write_addr), .wdata(copy_write_data),
                .re(mul_accept && mul_re[i+1]), .raddr(mul_addr[i+1]),
                .rdata(image_rdata[i]), .rvalid(image_rvalid[i])
            );
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (rst) begin
            slot_loaded <= '0;
            seq_slot_q <= SLOT0;
            result_slot_q <= SLOT0;
            compare_slot_q <= SLOT0;
            mul_slot_q <= SLOT0;
            seq_rsp_valid <= 1'b0;
            result_rsp_valid <= 1'b0;
            compare_rsp_valid <= 1'b0;
            mul_rsp_valid <= '0;
            copy_active <= 1'b0;
            copy_capture_valid <= 1'b0;
            copy_write_valid <= 1'b0;
            copy_addr <= '0;
            copy_capture_addr <= '0;
            copy_write_addr <= '0;
            copy_slot <= SLOT0;
            copy_write_data <= '0;
            mul_addr0_q <= '0;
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
            mul_rsp_valid <= mul_accept ? mul_re : '0;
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
            if (mul_accept) mul_slot_q <= mul_slot;
            if (mul_accept && mul_re[0]) mul_addr0_q <= mul_addr[0];

            if (seq_allowed && mul_prepare && !copy_active) begin
                copy_active <= 1'b1;
                copy_addr <= '0;
                copy_slot <= mul_slot;
                mul_slot_q <= mul_slot;
                mul_ready <= 1'b0;
                copy_capture_valid <= 1'b0;
                copy_write_valid <= 1'b0;
            end

            // The slot RAM has a registered read.  Capture its response, then
            // drive the three images on the following edge.  `mul_ready` is
            // raised only on the edge that writes image address 138.
            copy_capture_valid <= copy_active;
            if (copy_active) begin
                copy_capture_addr <= copy_addr;
                if (copy_addr == WORDS-1) begin
                    copy_active <= 1'b0;
                end else begin
                    copy_addr <= copy_addr + 1'b1;
                end
            end

            copy_write_valid <= copy_capture_valid;
            if (copy_capture_valid) begin
                copy_write_addr <= copy_capture_addr;
                copy_write_data <= (copy_capture_addr == WORDS-1) ?
                                   {123'd0, slot_rdata[copy_slot][4:0]} :
                                   slot_rdata[copy_slot];
            end
            if (copy_write_valid && (copy_write_addr == WORDS-1)) begin
                copy_write_valid <= 1'b0;
                mul_ready <= 1'b1;
            end
        end
    end

    always_comb begin
        seq_rdata = slot_rdata[seq_slot_q];
        seq_rvalid = seq_rsp_valid;
        result_rdata = slot_rdata[result_slot_q];
        result_rvalid = result_rsp_valid;
        compare_rdata = slot_rdata[compare_slot_q];
        compare_rvalid = compare_rsp_valid;
        mul_rvalid = mul_rsp_valid;
    end

    assign mul_rdata[0] = (mul_addr0_q == WORDS-1) ?
                          {123'd0, slot_rdata[mul_slot_q][4:0]} :
                          slot_rdata[mul_slot_q];
    generate
        for (i = 0; i < 3; i++) begin : g_mul_read_data
            assign mul_rdata[i+1] = image_rdata[i];
        end
    endgenerate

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
