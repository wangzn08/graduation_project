// Seven lifetime-managed vectors in one canonical low-bit-interleaved store.
module hqc_kem_mem128 #(parameter bit IMMUTABLE_V_DUAL_READ = 0) (
    input  logic clk,
    input  logic rst,
`ifdef HQC_SDP_VECTORS
    input  logic clk_fast, rst_fast,
`endif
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

    logic seq_request, result_request, compare_request, mul_request;
    logic seq_allowed, result_allowed, compare_allowed, mul_allowed;
    logic seq_accept, result_accept, compare_accept;

    logic seq_cmd_we_q, seq_cmd_re_q;
    vec_slot_e seq_cmd_slot_q;
    logic [7:0] seq_cmd_addr_q;
    logic [127:0] seq_cmd_wdata_q;

    logic compare_cmd_re_q;
    vec_slot_e compare_cmd_slot_q;
    logic [7:0] compare_cmd_addr_q;

    logic aux_re;
    vec_slot_e aux_slot;
    logic [7:0] aux_addr;
    logic [127:0] store_scalar_rdata;
    logic store_scalar_rvalid;
    logic [127:0] store_aux_rdata;
    logic store_aux_rvalid;
    logic aux_result_q;

    vec_slot_e mul_slot_q;
    logic [7:0] store_mul_re;

    assign seq_allowed = (owner == OWN_LOAD) || (owner == OWN_SEQ) ||
                         (owner == OWN_HASH) || (owner == OWN_SEQ_MUL) ||
                         ((owner == OWN_HASH_MUL) && !seq_we);
    assign result_allowed = (owner == OWN_READ);
    assign compare_allowed = (owner == OWN_SEQ) || (owner == OWN_HASH);
    assign mul_allowed = (owner == OWN_MUL) || (owner == OWN_HASH_MUL) ||
                         (owner == OWN_SEQ_MUL);

    assign seq_request = seq_we || seq_re;
    assign result_request = result_re;
    assign compare_request = compare_re;
    assign mul_request = |mul_bank_re;

    assign seq_accept = seq_allowed && seq_re;
    assign result_accept = result_allowed && result_re;
    wire immutable_v_read = IMMUTABLE_V_DUAL_READ && owner == OWN_HASH &&
                            !seq_we && seq_slot == SLOT3 && compare_slot == SLOT3;
    wire compare_collision = (seq_slot == compare_slot) &&
                             ((seq_re && !immutable_v_read) ||
                              (IMMUTABLE_V_DUAL_READ && owner == OWN_HASH && seq_we));
    assign compare_accept = compare_allowed && compare_re && !compare_collision;

    assign aux_re = result_accept || compare_cmd_re_q;
    assign aux_slot = result_accept ? result_slot : compare_cmd_slot_q;
    assign aux_addr = result_accept ? result_addr : compare_cmd_addr_q;
    assign store_mul_re = (mul_allowed && mul_ready) ? mul_bank_re : '0;

    assign owner_conflict = (seq_request && !seq_allowed) ||
                            (result_request && !result_allowed) ||
                            (compare_request && (!compare_allowed || compare_collision)) ||
                            (mul_request && !mul_allowed) ||
                            (mul_prepare && (!seq_allowed || owner == OWN_HASH_MUL ||
                                             owner == OWN_SEQ_MUL));

    assign ct_stream_ready = (owner == OWN_LOAD);
    assign key_stream_ready = (owner == OWN_LOAD) && !ct_stream_valid;

`ifdef HQC_SDP_VECTORS
`ifdef HQC_VECTOR_PAGE_LAYOUT
    function automatic logic [6:0] physical_row(input vec_slot_e slot,
                                                input logic [5:0] row);
        // Seven 16-row pages and one page interleaving the two tail
        // rows from each slot. The bank index remains the low word bits.
        return row[4] ? {3'd7, slot, row[0]} : {slot, row[3:0]};
    endfunction
`else
    function automatic logic [6:0] slot_base(input vec_slot_e slot);
        case (slot)
            SLOT0: slot_base = 7'd0;
            SLOT1: slot_base = 7'd18;
            SLOT2: slot_base = 7'd36;
            SLOT3: slot_base = 7'd54;
            SLOT4: slot_base = 7'd72;
            SLOT5: slot_base = 7'd90;
            default: slot_base = 7'd108;
        endcase
    endfunction
`endif

    wire [6:0] mul_phys_row [0:7];
`ifndef HQC_VECTOR_PAGE_LAYOUT
    wire [6:0] mul_base = slot_base(mul_slot_q);
`endif
    wire mask_last = seq_addr == 8'd138 && seq_slot != SLOT2;
`ifndef HQC_VECTOR_TAIL_PIPE
    wire [127:0] masked_wdata = mask_last ? {123'd0, seq_wdata[4:0]} : seq_wdata;
`endif
    for (genvar b = 0; b < 8; b++)
`ifdef HQC_VECTOR_PAGE_LAYOUT
        assign mul_phys_row[b] = physical_row(mul_slot_q, mul_bank_row[b]);
    wire [6:0] scalar_phys_row = physical_row(seq_slot, {1'b0, seq_addr[7:3]});
    wire [6:0] compare_phys_row = physical_row(compare_slot, {1'b0, compare_addr[7:3]});
`else
        assign mul_phys_row[b] = mul_base + {1'b0, mul_bank_row[b]};
    wire [6:0] scalar_phys_row = slot_base(seq_slot) + {2'b0, seq_addr[7:3]};
    wire [6:0] compare_phys_row = slot_base(compare_slot) + {2'b0, compare_addr[7:3]};
`endif
    // Host readback is handled by the separate packed result store.
    hqc_vec128_sdp_bridge u_vectors (
        .clk, .clk_fast, .rst, .rst_fast,
        .scalar_bank(seq_addr[2:0]),
        .scalar_row(scalar_phys_row),
        .scalar_we(seq_allowed && seq_we), .scalar_re(seq_accept),
`ifdef HQC_VECTOR_TAIL_PIPE
        .scalar_wdata(seq_wdata), .scalar_tail(mask_last),
`else
        .scalar_wdata(masked_wdata),
`endif
        .scalar_data(store_scalar_rdata),
        .scalar_valid(store_scalar_rvalid),
        .aux_bank(compare_addr[2:0]),
        .aux_row(compare_phys_row),
        .aux_re(compare_accept), .aux_data(store_aux_rdata), .aux_valid(store_aux_rvalid),
        .mul_re(store_mul_re), .mul_row(mul_phys_row),
        .mul_data(mul_bank_rdata), .mul_valid(mul_bank_rvalid)
    );
`else
    hqc_vec128_interleaved8 u_vectors (
        .clk,
        .rst,
        .scalar_slot(seq_cmd_slot_q),
        .scalar_addr(seq_cmd_addr_q),
        .scalar_we(seq_cmd_we_q),
        .scalar_re(seq_cmd_re_q),
        .scalar_wdata(seq_cmd_wdata_q),
        .scalar_rdata(store_scalar_rdata),
        .scalar_rvalid(store_scalar_rvalid),
        .aux_slot,
        .aux_addr,
        .aux_re,
        .aux_rdata(store_aux_rdata),
        .aux_rvalid(store_aux_rvalid),
        .mul_slot(mul_slot_q),
        .mul_re(store_mul_re),
        .mul_row(mul_bank_row),
        .mul_rdata(mul_bank_rdata),
        .mul_rvalid(mul_bank_rvalid)
    );
`endif

    always_ff @(posedge clk) begin
        if (rst) begin
            slot_loaded <= '0;
            seq_cmd_we_q <= 1'b0;
            seq_cmd_re_q <= 1'b0;
            seq_cmd_slot_q <= SLOT0;
            seq_cmd_addr_q <= '0;
            seq_cmd_wdata_q <= '0;
            compare_cmd_re_q <= 1'b0;
            compare_cmd_slot_q <= SLOT0;
            compare_cmd_addr_q <= '0;
            aux_result_q <= 1'b0;
            mul_slot_q <= SLOT0;
            mul_ready <= 1'b0;
        end else begin
            seq_cmd_we_q <= seq_allowed && seq_we;
            seq_cmd_re_q <= seq_accept;
            compare_cmd_re_q <= compare_accept;
            aux_result_q <= result_accept;

            if (seq_allowed && (seq_we || seq_re)) begin
                seq_cmd_slot_q <= seq_slot;
                seq_cmd_addr_q <= seq_addr;
                seq_cmd_wdata_q <= seq_wdata;
            end

            if (compare_accept) begin
                compare_cmd_slot_q <= compare_slot;
                compare_cmd_addr_q <= compare_addr;
            end

            if (seq_cmd_we_q && (seq_cmd_addr_q < WORDS))
                slot_loaded[seq_cmd_slot_q] <= 1'b1;

            if (seq_allowed && mul_prepare && owner != OWN_HASH_MUL && owner != OWN_SEQ_MUL) begin
                mul_slot_q <= mul_slot;
                mul_ready <= slot_loaded[mul_slot];
            end
        end
    end

    always_comb begin
        seq_rdata = store_scalar_rdata;
        seq_rvalid = store_scalar_rvalid;
        result_rdata = store_aux_rdata;
        result_rvalid = store_aux_rvalid && aux_result_q;
        compare_rdata = store_aux_rdata;
        compare_rvalid = store_aux_rvalid && !aux_result_q;
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (!rst) begin
`ifdef HQC_SDP_VECTORS
            assert (!result_re) else $fatal(1, "SDP requires packed host readback");
`ifdef HQC_VECTOR_PAGE_LAYOUT
            assert ((!seq_accept && !(seq_we && seq_allowed)) ||
                    (seq_slot <= SLOT6 && seq_addr < WORDS))
                else $fatal(1, "Scalar page request out of range");
            assert (!compare_accept || (compare_slot <= SLOT6 && compare_addr < WORDS))
                else $fatal(1, "Aux page request out of range");
            for (int b = 0; b < 8; b++)
                assert (!store_mul_re[b] || (mul_slot_q <= SLOT6 && mul_bank_row[b] < 18))
                    else $fatal(1, "Multiply page request out of range");
`endif
`endif
            if (owner == OWN_SEQ_MUL) begin
                assert (!mul_prepare && !compare_re && !result_re)
                    else $error("Concurrent scalar/multiply changed B-port ownership");
                assert (!seq_request || seq_slot != mul_slot_q)
                    else $error("Concurrent scalar access touched the multiply operand");
                assert (!(seq_cmd_we_q && seq_cmd_slot_q == mul_slot_q))
                    else $error("Pending scalar write touched the multiply operand");
            end
            assert (!(seq_request && !seq_allowed))
                else $error("hqc_kem_mem128 sequencer owner conflict");
            assert (!(result_request && !result_allowed))
                else $error("hqc_kem_mem128 result owner conflict");
            assert (!(compare_request && !compare_allowed))
                else $error("hqc_kem_mem128 compare owner conflict");
            assert (!(compare_request && compare_collision))
                else $error("hqc_kem_mem128 compare/sequence same-slot collision");
            assert (!(mul_request && !mul_allowed))
                else $error("hqc_kem_mem128 multiplier owner conflict");
            assert (!(mul_prepare && !seq_allowed))
                else $error("hqc_kem_mem128 prepare owner conflict");
            if (mul_allowed && mul_request)
                assert (mul_ready)
                    else $error("hqc_kem_mem128 multiplier used an unloaded slot");
        end
    end
`endif
endmodule
