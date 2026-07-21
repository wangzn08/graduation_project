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
    input  hqc_kem_pkg::vec_slot_e mul_slot,
    input  logic mul_prepare,
    output logic mul_ready,
    input  logic [3:0] mul_re,
    input  logic [31:0] mul_addr_flat,
    output logic [511:0] mul_rdata_flat,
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
    logic [2:0] seq_slot_q, result_slot_q;
    logic seq_request, result_request, mul_request;
    logic copy_active, copy_valid;
    logic [7:0] copy_addr, copy_addr_q;
    logic [2:0] copy_slot, mul_slot_q;
    logic [127:0] copy_data_q;
    logic [127:0] image_rdata [0:2];
    logic image_rvalid [0:2];
    logic seq_allowed, result_allowed, mul_allowed;

    assign seq_allowed = (owner == OWN_LOAD) || (owner == OWN_SEQ) || (owner == OWN_HASH);
    assign result_allowed = (owner == OWN_READ);
    assign mul_allowed = (owner == OWN_MUL);
    assign seq_request = seq_we || seq_re;
    assign result_request = result_re;
    assign mul_request = |mul_re;
    assign owner_conflict = (seq_request && !seq_allowed) ||
                            (result_request && !result_allowed) ||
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
                slot_we = seq_allowed && seq_we && (seq_slot == vec_slot_e'(s));
                slot_waddr = seq_addr;
                slot_wdata = seq_wdata;
                slot_re = 1'b0;
                slot_raddr = '0;
                if (copy_active && (copy_slot == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = copy_addr;
                end else if (mul_allowed && mul_re[0] && (mul_slot_q == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = mul_addr_flat[7:0];
                end else if (result_allowed && result_re && (result_slot == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = result_addr;
                end else if (seq_allowed && seq_re && (seq_slot == vec_slot_e'(s))) begin
                    slot_re = 1'b1;
                    slot_raddr = seq_addr;
                end
            end
            hqc_vec128_bram u_vec (
                .clk, .rst, .we(slot_we), .waddr(slot_waddr), .wdata(slot_wdata),
                .re(slot_re), .raddr(slot_raddr), .rdata(slot_rdata[s]), .rvalid(slot_rvalid[s])
            );
        end
    endgenerate

    genvar i;
    generate
        for (i = 0; i < 3; i++) begin : g_mul_image
            hqc_vec128_bram u_image (
                .clk, .rst, .we(copy_valid), .waddr(copy_addr_q), .wdata(copy_data_q),
                .re(mul_allowed && mul_re[i+1]), .raddr(mul_addr_flat[(i+1)*8 +: 8]),
                .rdata(image_rdata[i]), .rvalid(image_rvalid[i])
            );
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (rst) begin
            slot_loaded <= '0;
            seq_slot_q <= SLOT0;
            result_slot_q <= SLOT0;
            mul_slot_q <= SLOT0;
            copy_active <= 1'b0;
            copy_valid <= 1'b0;
            copy_addr <= '0;
            copy_addr_q <= '0;
            copy_slot <= SLOT0;
            copy_data_q <= '0;
            mul_ready <= 1'b0;
        end else begin
            copy_valid <= 1'b0;
            if (seq_allowed && seq_we && (seq_addr < WORDS)) slot_loaded[seq_slot] <= 1'b1;
            if (seq_allowed && seq_re) seq_slot_q <= seq_slot;
            if (result_allowed && result_re) result_slot_q <= result_slot;

            if (seq_allowed && mul_prepare && !copy_active) begin
                copy_active <= 1'b1;
                copy_addr <= '0;
                copy_slot <= mul_slot;
                mul_slot_q <= mul_slot;
                mul_ready <= 1'b0;
            end
            if (copy_active) begin
                if (copy_addr != 0) begin
                    copy_valid <= 1'b1;
                    copy_addr_q <= copy_addr - 1'b1;
                    copy_data_q <= slot_rdata[copy_slot];
                end
                if (copy_addr == WORDS-1) begin
                    copy_active <= 1'b0;
                    mul_ready <= 1'b1;
                end else begin
                    copy_addr <= copy_addr + 1'b1;
                end
            end
        end
    end

    always_comb begin
        seq_rdata = slot_rdata[seq_slot_q];
        seq_rvalid = slot_rvalid[seq_slot_q];
        result_rdata = slot_rdata[result_slot_q];
        result_rvalid = slot_rvalid[result_slot_q];
        mul_rdata_flat[127:0] = slot_rdata[mul_slot_q];
        mul_rvalid[0] = slot_rvalid[mul_slot_q] && mul_allowed && mul_re[0];
        for (int j = 0; j < 3; j++) begin
            mul_rdata_flat[(j+1)*128 +: 128] = image_rdata[j];
            mul_rvalid[j+1] = image_rvalid[j];
        end
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (!rst) begin
            assert (!(seq_request && !seq_allowed)) else $error("hqc_kem_mem128 sequencer owner conflict");
            assert (!(result_request && !result_allowed)) else $error("hqc_kem_mem128 result owner conflict");
            assert (!(mul_request && !mul_allowed)) else $error("hqc_kem_mem128 multiplier owner conflict");
        end
    end
`endif
endmodule
