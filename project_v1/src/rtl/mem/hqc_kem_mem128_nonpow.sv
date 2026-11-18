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
`ifdef HQC_MUL_LANES3
    localparam int LANES=3;
`else
    localparam int LANES=6;
`endif
    localparam int ROWS=(WORDS+LANES-1)/LANES;
    localparam int ROW_W=LANES==3 ? 9:8;
    function automatic logic [8:0] word_map(input logic [7:0] word_addr);
        case(word_addr)
            8'd0: word_map={6'(0/LANES),3'(0%LANES)};
            8'd1: word_map={6'(1/LANES),3'(1%LANES)};
            8'd2: word_map={6'(2/LANES),3'(2%LANES)};
            8'd3: word_map={6'(3/LANES),3'(3%LANES)};
            8'd4: word_map={6'(4/LANES),3'(4%LANES)};
            8'd5: word_map={6'(5/LANES),3'(5%LANES)};
            8'd6: word_map={6'(6/LANES),3'(6%LANES)};
            8'd7: word_map={6'(7/LANES),3'(7%LANES)};
            8'd8: word_map={6'(8/LANES),3'(8%LANES)};
            8'd9: word_map={6'(9/LANES),3'(9%LANES)};
            8'd10: word_map={6'(10/LANES),3'(10%LANES)};
            8'd11: word_map={6'(11/LANES),3'(11%LANES)};
            8'd12: word_map={6'(12/LANES),3'(12%LANES)};
            8'd13: word_map={6'(13/LANES),3'(13%LANES)};
            8'd14: word_map={6'(14/LANES),3'(14%LANES)};
            8'd15: word_map={6'(15/LANES),3'(15%LANES)};
            8'd16: word_map={6'(16/LANES),3'(16%LANES)};
            8'd17: word_map={6'(17/LANES),3'(17%LANES)};
            8'd18: word_map={6'(18/LANES),3'(18%LANES)};
            8'd19: word_map={6'(19/LANES),3'(19%LANES)};
            8'd20: word_map={6'(20/LANES),3'(20%LANES)};
            8'd21: word_map={6'(21/LANES),3'(21%LANES)};
            8'd22: word_map={6'(22/LANES),3'(22%LANES)};
            8'd23: word_map={6'(23/LANES),3'(23%LANES)};
            8'd24: word_map={6'(24/LANES),3'(24%LANES)};
            8'd25: word_map={6'(25/LANES),3'(25%LANES)};
            8'd26: word_map={6'(26/LANES),3'(26%LANES)};
            8'd27: word_map={6'(27/LANES),3'(27%LANES)};
            8'd28: word_map={6'(28/LANES),3'(28%LANES)};
            8'd29: word_map={6'(29/LANES),3'(29%LANES)};
            8'd30: word_map={6'(30/LANES),3'(30%LANES)};
            8'd31: word_map={6'(31/LANES),3'(31%LANES)};
            8'd32: word_map={6'(32/LANES),3'(32%LANES)};
            8'd33: word_map={6'(33/LANES),3'(33%LANES)};
            8'd34: word_map={6'(34/LANES),3'(34%LANES)};
            8'd35: word_map={6'(35/LANES),3'(35%LANES)};
            8'd36: word_map={6'(36/LANES),3'(36%LANES)};
            8'd37: word_map={6'(37/LANES),3'(37%LANES)};
            8'd38: word_map={6'(38/LANES),3'(38%LANES)};
            8'd39: word_map={6'(39/LANES),3'(39%LANES)};
            8'd40: word_map={6'(40/LANES),3'(40%LANES)};
            8'd41: word_map={6'(41/LANES),3'(41%LANES)};
            8'd42: word_map={6'(42/LANES),3'(42%LANES)};
            8'd43: word_map={6'(43/LANES),3'(43%LANES)};
            8'd44: word_map={6'(44/LANES),3'(44%LANES)};
            8'd45: word_map={6'(45/LANES),3'(45%LANES)};
            8'd46: word_map={6'(46/LANES),3'(46%LANES)};
            8'd47: word_map={6'(47/LANES),3'(47%LANES)};
            8'd48: word_map={6'(48/LANES),3'(48%LANES)};
            8'd49: word_map={6'(49/LANES),3'(49%LANES)};
            8'd50: word_map={6'(50/LANES),3'(50%LANES)};
            8'd51: word_map={6'(51/LANES),3'(51%LANES)};
            8'd52: word_map={6'(52/LANES),3'(52%LANES)};
            8'd53: word_map={6'(53/LANES),3'(53%LANES)};
            8'd54: word_map={6'(54/LANES),3'(54%LANES)};
            8'd55: word_map={6'(55/LANES),3'(55%LANES)};
            8'd56: word_map={6'(56/LANES),3'(56%LANES)};
            8'd57: word_map={6'(57/LANES),3'(57%LANES)};
            8'd58: word_map={6'(58/LANES),3'(58%LANES)};
            8'd59: word_map={6'(59/LANES),3'(59%LANES)};
            8'd60: word_map={6'(60/LANES),3'(60%LANES)};
            8'd61: word_map={6'(61/LANES),3'(61%LANES)};
            8'd62: word_map={6'(62/LANES),3'(62%LANES)};
            8'd63: word_map={6'(63/LANES),3'(63%LANES)};
            8'd64: word_map={6'(64/LANES),3'(64%LANES)};
            8'd65: word_map={6'(65/LANES),3'(65%LANES)};
            8'd66: word_map={6'(66/LANES),3'(66%LANES)};
            8'd67: word_map={6'(67/LANES),3'(67%LANES)};
            8'd68: word_map={6'(68/LANES),3'(68%LANES)};
            8'd69: word_map={6'(69/LANES),3'(69%LANES)};
            8'd70: word_map={6'(70/LANES),3'(70%LANES)};
            8'd71: word_map={6'(71/LANES),3'(71%LANES)};
            8'd72: word_map={6'(72/LANES),3'(72%LANES)};
            8'd73: word_map={6'(73/LANES),3'(73%LANES)};
            8'd74: word_map={6'(74/LANES),3'(74%LANES)};
            8'd75: word_map={6'(75/LANES),3'(75%LANES)};
            8'd76: word_map={6'(76/LANES),3'(76%LANES)};
            8'd77: word_map={6'(77/LANES),3'(77%LANES)};
            8'd78: word_map={6'(78/LANES),3'(78%LANES)};
            8'd79: word_map={6'(79/LANES),3'(79%LANES)};
            8'd80: word_map={6'(80/LANES),3'(80%LANES)};
            8'd81: word_map={6'(81/LANES),3'(81%LANES)};
            8'd82: word_map={6'(82/LANES),3'(82%LANES)};
            8'd83: word_map={6'(83/LANES),3'(83%LANES)};
            8'd84: word_map={6'(84/LANES),3'(84%LANES)};
            8'd85: word_map={6'(85/LANES),3'(85%LANES)};
            8'd86: word_map={6'(86/LANES),3'(86%LANES)};
            8'd87: word_map={6'(87/LANES),3'(87%LANES)};
            8'd88: word_map={6'(88/LANES),3'(88%LANES)};
            8'd89: word_map={6'(89/LANES),3'(89%LANES)};
            8'd90: word_map={6'(90/LANES),3'(90%LANES)};
            8'd91: word_map={6'(91/LANES),3'(91%LANES)};
            8'd92: word_map={6'(92/LANES),3'(92%LANES)};
            8'd93: word_map={6'(93/LANES),3'(93%LANES)};
            8'd94: word_map={6'(94/LANES),3'(94%LANES)};
            8'd95: word_map={6'(95/LANES),3'(95%LANES)};
            8'd96: word_map={6'(96/LANES),3'(96%LANES)};
            8'd97: word_map={6'(97/LANES),3'(97%LANES)};
            8'd98: word_map={6'(98/LANES),3'(98%LANES)};
            8'd99: word_map={6'(99/LANES),3'(99%LANES)};
            8'd100: word_map={6'(100/LANES),3'(100%LANES)};
            8'd101: word_map={6'(101/LANES),3'(101%LANES)};
            8'd102: word_map={6'(102/LANES),3'(102%LANES)};
            8'd103: word_map={6'(103/LANES),3'(103%LANES)};
            8'd104: word_map={6'(104/LANES),3'(104%LANES)};
            8'd105: word_map={6'(105/LANES),3'(105%LANES)};
            8'd106: word_map={6'(106/LANES),3'(106%LANES)};
            8'd107: word_map={6'(107/LANES),3'(107%LANES)};
            8'd108: word_map={6'(108/LANES),3'(108%LANES)};
            8'd109: word_map={6'(109/LANES),3'(109%LANES)};
            8'd110: word_map={6'(110/LANES),3'(110%LANES)};
            8'd111: word_map={6'(111/LANES),3'(111%LANES)};
            8'd112: word_map={6'(112/LANES),3'(112%LANES)};
            8'd113: word_map={6'(113/LANES),3'(113%LANES)};
            8'd114: word_map={6'(114/LANES),3'(114%LANES)};
            8'd115: word_map={6'(115/LANES),3'(115%LANES)};
            8'd116: word_map={6'(116/LANES),3'(116%LANES)};
            8'd117: word_map={6'(117/LANES),3'(117%LANES)};
            8'd118: word_map={6'(118/LANES),3'(118%LANES)};
            8'd119: word_map={6'(119/LANES),3'(119%LANES)};
            8'd120: word_map={6'(120/LANES),3'(120%LANES)};
            8'd121: word_map={6'(121/LANES),3'(121%LANES)};
            8'd122: word_map={6'(122/LANES),3'(122%LANES)};
            8'd123: word_map={6'(123/LANES),3'(123%LANES)};
            8'd124: word_map={6'(124/LANES),3'(124%LANES)};
            8'd125: word_map={6'(125/LANES),3'(125%LANES)};
            8'd126: word_map={6'(126/LANES),3'(126%LANES)};
            8'd127: word_map={6'(127/LANES),3'(127%LANES)};
            8'd128: word_map={6'(128/LANES),3'(128%LANES)};
            8'd129: word_map={6'(129/LANES),3'(129%LANES)};
            8'd130: word_map={6'(130/LANES),3'(130%LANES)};
            8'd131: word_map={6'(131/LANES),3'(131%LANES)};
            8'd132: word_map={6'(132/LANES),3'(132%LANES)};
            8'd133: word_map={6'(133/LANES),3'(133%LANES)};
            8'd134: word_map={6'(134/LANES),3'(134%LANES)};
            8'd135: word_map={6'(135/LANES),3'(135%LANES)};
            8'd136: word_map={6'(136/LANES),3'(136%LANES)};
            8'd137: word_map={6'(137/LANES),3'(137%LANES)};
            8'd138: word_map={6'(138/LANES),3'(138%LANES)};
            default: word_map=9'd0;
        endcase
    endfunction
    function automatic logic [2:0] word_bank(input logic [7:0] word_addr);
        logic [8:0] m; m=word_map(word_addr); return m[2:0];
    endfunction
    function automatic logic [5:0] word_row(input logic [7:0] word_addr);
        logic [8:0] m; m=word_map(word_addr); return m[8:3];
    endfunction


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
    function automatic logic [ROW_W-1:0] slot_base(input vec_slot_e slot);
        case(slot)
            SLOT0:slot_base=ROW_W'(0*ROWS);
            SLOT1:slot_base=ROW_W'(1*ROWS);
            SLOT2:slot_base=ROW_W'(2*ROWS);
            SLOT3:slot_base=ROW_W'(3*ROWS);
            SLOT4:slot_base=ROW_W'(4*ROWS);
            SLOT5:slot_base=ROW_W'(5*ROWS);
            default:slot_base=ROW_W'(6*ROWS);
        endcase
    endfunction

    wire [ROW_W-1:0] mul_phys_row [0:7];
    wire [ROW_W-1:0] mul_base = slot_base(mul_slot_q);
    wire [127:0] masked_wdata =
        (seq_addr == 8'd138 && seq_slot != SLOT2) ? {123'd0, seq_wdata[4:0]} : seq_wdata;
    for (genvar b = 0; b < 8; b++)
        assign mul_phys_row[b] = mul_base + ROW_W'(mul_bank_row[b]);
    // Host readback is handled by the separate packed result store.
    hqc_vec128_sdp_bridge u_vectors (
        .clk, .clk_fast, .rst, .rst_fast,
        .scalar_bank(word_bank(seq_addr)),
        .scalar_row(slot_base(seq_slot) + ROW_W'(word_row(seq_addr))),
        .scalar_we(seq_allowed && seq_we), .scalar_re(seq_accept),
        .scalar_wdata(masked_wdata), .scalar_data(store_scalar_rdata),
        .scalar_valid(store_scalar_rvalid),
        .aux_bank(word_bank(compare_addr)),
        .aux_row(slot_base(compare_slot) + ROW_W'(word_row(compare_addr))),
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
