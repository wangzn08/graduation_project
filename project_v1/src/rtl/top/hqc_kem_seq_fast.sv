module hqc_kem_seq_fast import hqc_kem_pkg::*; #(
    parameter int N = 17669,
    parameter int LOGN = 15,
    parameter int OMEGA = 66
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  logic [255:0] seed,
    output logic [255:0] seed_ek,
    output logic [255:0] seed_dk,
    input  logic [9:0]   rd_addr,
    output logic [63:0]  rd_data,
    output logic         rd_valid,
    output logic         busy,
    output logic         done
);
    localparam int WORDS = VEC128_WORDS;

    typedef enum logic [4:0] {
        ST_IDLE,
        ST_HI_RUN,
        ST_Y_SAMPLE,
        ST_Y_COPY,
        ST_X_SAMPLE,
        ST_X_STOP,
        ST_H_RUN,
        ST_PREP_CLEAR,
        ST_PREP_WAIT,
        ST_SCAT_IDX_REQ,
        ST_SCAT_IDX_WAIT,
        ST_SCAT_MEM_WAIT,
        ST_MUL_ISSUE,
        ST_MUL_RUN,
        ST_XOR_ISSUE,
        ST_XOR_READ,
        ST_XOR_WRITE,
        ST_DONE
    } state_e;

    state_e state_q;
    logic [2:0] pc_q;
    fast_desc_t active_desc;

    function automatic fast_desc_t keygen_desc(input logic [2:0] pc);
        fast_desc_t d;
        begin
            d = '0;
            d.dst = SLOT0;
            d.src0 = SLOT0;
            d.src1 = SLOT0;
            d.hash_domain = H_I;
            d.sampler_type = S_SUPPORT1;
            case (pc)
                3'd0: begin
                    d.op = OP_HASH;
                    d.hash_domain = H_I;
                    d.length = 16'd33;
                    d.weight = 7'd0;
                end
                3'd1: begin
                    d.op = OP_SAMPLE;
                    d.hash_domain = X_SHAKE;
                    d.length = 16'd33;
                    d.weight = OMEGA[6:0];
                end
                3'd2: begin
                    d.op = OP_SAMPLE;
                    d.hash_domain = X_SHAKE;
                    d.length = 16'd0;
                    d.weight = OMEGA[6:0];
                end
                3'd3: begin
                    d.op = OP_HASH;
                    d.dst = SLOT0;
                    d.hash_domain = X_SHAKE;
                    d.length = 16'd33;
                    d.weight = 7'd0;
                end
                3'd4: begin
                    d.op = OP_MUL;
                    d.dst = SLOT3;
                    d.src1 = SLOT0;
                    d.weight = OMEGA[6:0];
                end
                3'd5: begin
                    d.op = OP_VXOR;
                    d.dst = SLOT2;
                    d.src0 = SLOT1;
                    d.src1 = SLOT3;
                    d.length = WORDS;
                end
                default: d.op = OP_HALT;
            endcase
            keygen_desc = d;
        end
    endfunction

    always_comb active_desc = keygen_desc(pc_q);

    logic msg_start_q;
    logic [255:0] msg_scalar;
    logic [7:0] msg_suffix;
    logic [63:0] msg_data;
    logic [7:0] msg_keep;
    logic msg_valid, msg_last, msg_ready;

    assign msg_scalar = (pc_q == 3'd0) ? seed :
                        (pc_q == 3'd1) ? seed_dk : seed_ek;
    assign msg_suffix = (pc_q == 3'd0) ? 8'h02 : 8'h01;

    hqc_hash_msg_stream u_msg (
        .clk, .rst_n, .start(msg_start_q), .desc(active_desc),
        .scalar_data(msg_scalar), .suffix(msg_suffix), .msg_data, .msg_keep,
        .msg_valid, .msg_last, .msg_ready, .busy(), .done()
    );

    logic sp_start_q;
    logic [15:0] sp_sq_len;
    logic [63:0] sp_sq_data;
    logic sp_sq_valid, sp_sq_ready, sp_busy, sp_done;
    logic sp_sq_continuous, sp_sq_stop;

    always_comb begin
        case (pc_q)
            3'd0: sp_sq_len = 16'd64;
            3'd1: sp_sq_len = 16'd0;
            default: sp_sq_len = 16'd2209;
        endcase
    end

    assign sp_sq_continuous = (pc_q == 3'd1);
    assign sp_sq_stop = (state_q == ST_X_STOP) && sp_busy;

    hqc_sponge_fast u_sponge (
        .clk, .rst_n, .start(sp_start_q), .domain(active_desc.hash_domain),
        .msg_len_bytes(active_desc.length), .sq_len_bytes(sp_sq_len),
        .sq_continuous(sp_sq_continuous), .sq_stop(sp_sq_stop),
        .msg_data, .msg_keep, .msg_valid, .msg_last, .msg_ready,
        .sq_data(sp_sq_data), .sq_valid(sp_sq_valid), .sq_ready(sp_sq_ready),
        .busy(sp_busy), .done(sp_done)
    );

    logic samp_start_q;
    logic [63:0] samp_rand_data;
    logic samp_rand_valid, samp_rand_ready;
    logic [3:0] samp_idx_re;
    logic [27:0] samp_idx_raddr_flat;
    logic [4*LOGN-1:0] samp_idx_rdata_flat;
    logic [3:0] samp_idx_rvalid;
    logic [15:0] samp_rand_bytes_used;
    logic samp_busy, samp_done;

    hqc_sampler_fast #(.N(N), .LOGN(LOGN), .MAX_W(75)) u_sampler (
        .clk, .rst_n, .start(samp_start_q), .stype(S_SUPPORT1),
        .weight(7'(OMEGA)), .rand_data(samp_rand_data),
        .rand_valid(samp_rand_valid), .rand_last(1'b0), .rand_ready(samp_rand_ready),
        .idx_re(samp_idx_re), .idx_raddr_flat(samp_idx_raddr_flat),
        .idx_rdata_flat(samp_idx_rdata_flat), .idx_rvalid(samp_idx_rvalid),
        .rand_bytes_used(samp_rand_bytes_used), .busy(samp_busy), .done(samp_done)
    );

    logic [63:0] previous_raw_q;
    logic [2:0] y_byte_offset_q;
    logic [15:0] y_rand_bytes_used_q;
    logic [15:0] x_rand_bytes_used_q;
    logic y_tail_replayed_q;

    function automatic logic [63:0] align_random_word(
        input logic [63:0] previous_word,
        input logic [63:0] current_word,
        input logic [2:0] offset
    );
        case (offset)
            3'd0: align_random_word = current_word;
            3'd1: align_random_word = (previous_word >> 8)  | (current_word << 56);
            3'd2: align_random_word = (previous_word >> 16) | (current_word << 48);
            3'd3: align_random_word = (previous_word >> 24) | (current_word << 40);
            3'd4: align_random_word = (previous_word >> 32) | (current_word << 32);
            3'd5: align_random_word = (previous_word >> 40) | (current_word << 24);
            3'd6: align_random_word = (previous_word >> 48) | (current_word << 16);
            default: align_random_word = (previous_word >> 56) | (current_word << 8);
        endcase
    endfunction

    always_comb begin
        samp_rand_data = sp_sq_data;
        samp_rand_valid = 1'b0;
        sp_sq_ready = 1'b0;
        case (state_q)
            ST_HI_RUN, ST_H_RUN: sp_sq_ready = 1'b1;
            ST_Y_SAMPLE: begin
                samp_rand_data = sp_sq_data;
                samp_rand_valid = sp_sq_valid;
                sp_sq_ready = samp_rand_ready;
            end
            ST_X_SAMPLE: begin
                samp_rand_data = align_random_word(previous_raw_q, sp_sq_data,
                                                   y_byte_offset_q);
                samp_rand_valid = sp_sq_valid;
                sp_sq_ready = samp_rand_ready;
            end
            default: ;
        endcase
    end

    logic y_idx_we [0:3];
    logic [6:0] y_idx_waddr [0:3];
    logic [LOGN-1:0] y_idx_wdata [0:3];
    logic mul_idx_re [0:3];
    logic [6:0] mul_idx_addr [0:3];
    wire [LOGN-1:0] y_idx_rdata [0:3];
    logic y_idx_rvalid [0:3];

    generate
        for (genvar yi = 0; yi < 4; yi++) begin : g_y_idx
            hqc_sampler_idx_ram #(.DATA_W(LOGN)) u_y_idx (
                .clk, .we(y_idx_we[yi]), .waddr(y_idx_waddr[yi]),
                .wdata(y_idx_wdata[yi]),
                .re(mul_idx_re[yi]), .raddr(mul_idx_addr[yi]),
                .rdata(y_idx_rdata[yi])
            );
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) y_idx_rvalid[yi] <= 1'b0;
                else y_idx_rvalid[yi] <= mul_idx_re[yi];
            end
        end
    endgenerate

    logic [6:0] copy_req_q, copy_rsp_q;
    always_comb begin
        for (int lane = 0; lane < 4; lane++) begin
            y_idx_we[lane] = (state_q == ST_Y_COPY) && samp_idx_rvalid[lane];
            y_idx_waddr[lane] = copy_rsp_q + lane;
            y_idx_wdata[lane] = samp_idx_rdata_flat[lane*LOGN +: LOGN];
        end
    end

    mem_owner_e mem_owner;
    vec_slot_e mem_seq_slot, mem_result_slot, mem_mul_slot;
    logic [7:0] mem_seq_addr, mem_result_addr;
    logic mem_seq_we, mem_seq_re, mem_result_re, mem_mul_prepare, mem_mul_ready;
    logic [127:0] mem_seq_wdata, mem_seq_rdata, mem_result_rdata;
    logic mem_seq_rvalid, mem_result_rvalid;
    logic [3:0] mem_mul_re, mem_mul_rvalid;
    logic [7:0] mem_mul_addr [0:3];
    wire [127:0] mem_mul_rdata [0:3];
    logic mem_owner_conflict;
    logic [6:0] mem_slot_loaded;

    hqc_kem_mem128 u_mem (
        .clk, .rst(!rst_n), .owner(mem_owner),
        .seq_slot(mem_seq_slot), .seq_addr(mem_seq_addr), .seq_we(mem_seq_we),
        .seq_re(mem_seq_re), .seq_wdata(mem_seq_wdata), .seq_rdata(mem_seq_rdata),
        .seq_rvalid(mem_seq_rvalid), .result_slot(mem_result_slot),
        .result_addr(mem_result_addr), .result_re(mem_result_re),
        .result_rdata(mem_result_rdata), .result_rvalid(mem_result_rvalid),
        .mul_slot(mem_mul_slot), .mul_prepare(mem_mul_prepare), .mul_ready(mem_mul_ready),
        .mul_re(mem_mul_re), .mul_addr(mem_mul_addr), .mul_rdata(mem_mul_rdata),
        .mul_rvalid(mem_mul_rvalid), .owner_conflict(mem_owner_conflict),
        .slot_loaded(mem_slot_loaded), .key_stream_valid(1'b0), .key_stream_ready(),
        .ct_stream_valid(1'b0), .ct_stream_ready()
    );

    logic mul_start_q, mul_busy, mul_done;
    logic mul_src_re [0:3];
    logic [7:0] mul_src_addr [0:3];
    logic mul_src_rvalid [0:3];
    logic mul_acc_re, mul_acc_we;
    logic [7:0] mul_acc_raddr, mul_acc_waddr;
    logic [127:0] mul_acc_wdata, mul_acc_rdata;
    logic mul_acc_rvalid;

    hqc_sparse_mul_b128_l4 #(.N(N), .B(128), .WORDS(WORDS), .LOGN(LOGN),
                              .MAX_W(75), .INDEX_LANES(4)) u_mul (
        .clk, .rst_n, .start(mul_start_q), .weight(7'(OMEGA)),
        .idx_re(mul_idx_re), .idx_addr(mul_idx_addr),
        .idx_rdata(y_idx_rdata), .idx_rvalid(y_idx_rvalid),
        .src_re(mul_src_re), .src_addr(mul_src_addr),
        .src_rdata(mem_mul_rdata), .src_rvalid(mul_src_rvalid),
        .acc_re(mul_acc_re), .acc_we(mul_acc_we), .acc_raddr(mul_acc_raddr),
        .acc_waddr(mul_acc_waddr), .acc_wdata(mul_acc_wdata),
        .acc_rdata(mul_acc_rdata), .acc_rvalid(mul_acc_rvalid),
        .busy(mul_busy), .done(mul_done)
    );

    logic xor_result_re;
    logic [7:0] xor_result_addr;
    logic [7:0] xor_addr_q;
    logic [127:0] result_ram_rdata;
    logic result_ram_rvalid;

    hqc_vec128_bram u_mul_result (
        .clk, .rst(!rst_n), .we(mul_acc_we), .waddr(mul_acc_waddr),
        .wdata(mul_acc_wdata), .re(mul_acc_re || xor_result_re),
        .raddr(mul_acc_re ? mul_acc_raddr : xor_result_addr),
        .rdata(result_ram_rdata), .rvalid(result_ram_rvalid)
    );
    assign mul_acc_rdata = result_ram_rdata;
    assign mul_acc_rvalid = result_ram_rvalid;

    logic [8:0] hi_lane_q;
    logic [7:0] clear_addr_q;
    logic [6:0] scatter_index_q;
    logic [LOGN-1:0] scatter_value_q;
    logic [127:0] scatter_mask;
    logic [8:0] hash_lane_q;
    logic [63:0] hash_low_q;
    logic rd_half_q;

    always_comb begin
        scatter_mask = '0;
        scatter_mask[scatter_value_q[6:0]] = 1'b1;
    end

    always_comb begin
        samp_idx_re = '0;
        samp_idx_raddr_flat = '0;
        if (state_q == ST_Y_COPY && copy_req_q < OMEGA) begin
            for (int lane = 0; lane < 4; lane++) begin
                if (copy_req_q + lane < OMEGA) begin
                    samp_idx_re[lane] = 1'b1;
                    samp_idx_raddr_flat[lane*7 +: 7] = copy_req_q + lane;
                end
            end
        end else if (state_q == ST_SCAT_IDX_REQ) begin
            samp_idx_re[0] = 1'b1;
            samp_idx_raddr_flat[6:0] = scatter_index_q;
        end
    end

    always_comb begin
        mem_owner = OWN_SEQ;
        if (state_q == ST_IDLE || state_q == ST_DONE)
            mem_owner = OWN_READ;
        else if (state_q == ST_H_RUN)
            mem_owner = OWN_HASH;
        else if (state_q == ST_MUL_RUN)
            mem_owner = OWN_MUL;

        mem_seq_slot = SLOT0;
        mem_seq_addr = '0;
        mem_seq_we = 1'b0;
        mem_seq_re = 1'b0;
        mem_seq_wdata = '0;
        mem_result_slot = SLOT2;
        mem_result_addr = '0;
        mem_result_re = 1'b0;
        mem_mul_slot = SLOT0;
        mem_mul_prepare = 1'b0;

        if (state_q == ST_H_RUN && sp_sq_valid && sp_sq_ready) begin
            mem_seq_slot = SLOT0;
            if (hash_lane_q[0]) begin
                mem_seq_we = 1'b1;
                mem_seq_addr = hash_lane_q[8:1];
                mem_seq_wdata = {sp_sq_data, hash_low_q};
            end else if (hash_lane_q == 9'd276) begin
                mem_seq_we = 1'b1;
                mem_seq_addr = 8'd138;
                mem_seq_wdata = {123'd0, sp_sq_data[4:0]};
                mem_mul_prepare = 1'b1;
            end
        end else if (state_q == ST_PREP_CLEAR) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = clear_addr_q;
            mem_seq_we = 1'b1;
            mem_seq_wdata = '0;
        end else if (state_q == ST_SCAT_IDX_WAIT && samp_idx_rvalid[0]) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = samp_idx_rdata_flat[LOGN-1:7];
            mem_seq_re = 1'b1;
        end else if (state_q == ST_SCAT_MEM_WAIT && mem_seq_rvalid) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = scatter_value_q[LOGN-1:7];
            mem_seq_we = 1'b1;
            mem_seq_wdata = mem_seq_rdata | scatter_mask;
        end else if (state_q == ST_XOR_READ) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = xor_addr_q;
            mem_seq_re = 1'b1;
        end else if (state_q == ST_XOR_WRITE && xor_addr_q < WORDS-1) begin
            mem_seq_slot = SLOT1;
            mem_seq_addr = xor_addr_q + 1'b1;
            mem_seq_re = 1'b1;
        end
    end

    always_comb begin
        for (int lane = 0; lane < 4; lane++) begin
            mem_mul_re[lane] = mul_src_re[lane];
            mem_mul_addr[lane] = mul_src_addr[lane];
            mul_src_rvalid[lane] = mem_mul_rvalid[lane];
        end
        xor_result_re = (state_q == ST_XOR_READ) ||
                        ((state_q == ST_XOR_WRITE) && (xor_addr_q < WORDS-1));
        xor_result_addr = (state_q == ST_XOR_WRITE) ?
                          xor_addr_q + 1'b1 : xor_addr_q;
    end

    logic s_ram_we, s_ram_re;
    logic [7:0] s_ram_waddr;
    logic [127:0] s_ram_wdata, s_ram_rdata;
    logic s_ram_rvalid;

    assign s_ram_we = (state_q == ST_XOR_WRITE) &&
                      mem_seq_rvalid && result_ram_rvalid;
    assign s_ram_waddr = xor_addr_q;
    assign s_ram_wdata = mem_seq_rdata ^ result_ram_rdata;
    assign s_ram_re = (state_q == ST_IDLE) || (state_q == ST_DONE);

    hqc_vec128_bram u_s_result (
        .clk, .rst(!rst_n), .we(s_ram_we), .waddr(s_ram_waddr), .wdata(s_ram_wdata),
        .re(s_ram_re), .raddr(rd_addr[8:1]), .rdata(s_ram_rdata), .rvalid(s_ram_rvalid)
    );

    assign busy = (state_q != ST_IDLE) && (state_q != ST_DONE);
    assign done = (state_q == ST_DONE);
    assign rd_valid = s_ram_rvalid;
    assign rd_data = rd_half_q ? s_ram_rdata[127:64] : s_ram_rdata[63:0];

    logic sponge_outstanding_q, sampler_outstanding_q, mul_outstanding_q;
    mem_owner_e slot_owner_q [0:6];
    logic [6:0] slot_valid_q;
    logic product_valid_q;

    wire mul_issue_ready = (state_q == ST_MUL_ISSUE) &&
                           slot_valid_q[SLOT0] && slot_valid_q[SLOT1] &&
                           (slot_owner_q[SLOT0] == OWN_IDLE) &&
                           (slot_owner_q[SLOT1] == OWN_IDLE) &&
                           (slot_owner_q[SLOT3] == OWN_IDLE) &&
                           mem_mul_ready && !product_valid_q &&
                           !mul_outstanding_q && !mul_busy;
    wire xor_issue_ready = (state_q == ST_XOR_ISSUE) &&
                           product_valid_q && slot_valid_q[SLOT3] &&
                           slot_valid_q[SLOT1] &&
                           (slot_owner_q[SLOT1] == OWN_IDLE) &&
                           (slot_owner_q[SLOT3] == OWN_IDLE) &&
                           (slot_owner_q[SLOT2] == OWN_IDLE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q <= ST_IDLE;
            pc_q <= '0;
            seed_ek <= '0;
            seed_dk <= '0;
            msg_start_q <= 1'b0;
            sp_start_q <= 1'b0;
            samp_start_q <= 1'b0;
            mul_start_q <= 1'b0;
            previous_raw_q <= '0;
            y_byte_offset_q <= '0;
            y_rand_bytes_used_q <= '0;
            x_rand_bytes_used_q <= '0;
            y_tail_replayed_q <= 1'b0;
            copy_req_q <= '0;
            copy_rsp_q <= '0;
            hi_lane_q <= '0;
            hash_lane_q <= '0;
            hash_low_q <= '0;
            clear_addr_q <= '0;
            scatter_index_q <= '0;
            scatter_value_q <= '0;
            xor_addr_q <= '0;
            rd_half_q <= 1'b0;
            sponge_outstanding_q <= 1'b0;
            sampler_outstanding_q <= 1'b0;
            mul_outstanding_q <= 1'b0;
            slot_valid_q <= '0;
            product_valid_q <= 1'b0;
            for (int slot = 0; slot < 7; slot++)
                slot_owner_q[slot] <= OWN_IDLE;
        end else begin
            msg_start_q <= 1'b0;
            sp_start_q <= 1'b0;
            samp_start_q <= 1'b0;
            mul_start_q <= 1'b0;
            if (s_ram_re)
                rd_half_q <= rd_addr[0];

            if (sp_start_q) sponge_outstanding_q <= 1'b1;
            else if (sp_done) sponge_outstanding_q <= 1'b0;
            if (samp_start_q) sampler_outstanding_q <= 1'b1;
            else if (samp_done) sampler_outstanding_q <= 1'b0;
            if (mul_start_q) mul_outstanding_q <= 1'b1;
            else if (mul_done) mul_outstanding_q <= 1'b0;
            if (state_q == ST_Y_SAMPLE && sp_sq_valid && sp_sq_ready)
                previous_raw_q <= sp_sq_data;
            if (state_q == ST_X_SAMPLE && sp_sq_valid && sp_sq_ready) begin
                previous_raw_q <= sp_sq_data;
                if (y_byte_offset_q != 0)
                    y_tail_replayed_q <= 1'b1;
            end

            case (state_q)
                ST_IDLE: if (start) begin
                    pc_q <= 3'd0;
                    hi_lane_q <= '0;
                    y_tail_replayed_q <= 1'b0;
                    slot_valid_q <= '0;
                    product_valid_q <= 1'b0;
                    for (int slot = 0; slot < 7; slot++)
                        slot_owner_q[slot] <= OWN_IDLE;
                    msg_start_q <= 1'b1;
                    sp_start_q <= 1'b1;
                    state_q <= ST_HI_RUN;
                end

                ST_HI_RUN: if (sp_sq_valid && sp_sq_ready) begin
                    if (hi_lane_q < 4)
                        seed_dk[64*hi_lane_q +: 64] <= sp_sq_data;
                    else
                        seed_ek[64*(hi_lane_q-4) +: 64] <= sp_sq_data;
                    if (hi_lane_q == 7) begin
                        pc_q <= 3'd1;
                        msg_start_q <= 1'b1;
                        sp_start_q <= 1'b1;
                        samp_start_q <= 1'b1;
                        state_q <= ST_Y_SAMPLE;
                    end else begin
                        hi_lane_q <= hi_lane_q + 1'b1;
                    end
                end

                ST_Y_SAMPLE: if (samp_done) begin
                    y_rand_bytes_used_q <= samp_rand_bytes_used;
                    y_byte_offset_q <= samp_rand_bytes_used[2:0];
                    copy_req_q <= '0;
                    copy_rsp_q <= '0;
                    state_q <= ST_Y_COPY;
                end

                ST_Y_COPY: begin
                    if (copy_req_q < OMEGA)
                        copy_req_q <= copy_req_q + 3'd4;
                    if (samp_idx_rvalid != 0) begin
                        if (copy_rsp_q + 3'd4 >= OMEGA) begin
                            pc_q <= 3'd2;
                            samp_start_q <= 1'b1;
                            state_q <= ST_X_SAMPLE;
                        end else begin
                            copy_rsp_q <= copy_rsp_q + 3'd4;
                        end
                    end
                end

                ST_X_SAMPLE: if (samp_done) begin
                    x_rand_bytes_used_q <= samp_rand_bytes_used;
                    state_q <= ST_X_STOP;
                end

                ST_X_STOP: if (sp_done) begin
                    pc_q <= 3'd3;
                    hash_lane_q <= '0;
                    msg_start_q <= 1'b1;
                    sp_start_q <= 1'b1;
                    slot_owner_q[SLOT0] <= OWN_HASH;
                    state_q <= ST_H_RUN;
                end

                ST_H_RUN: if (sp_sq_valid && sp_sq_ready) begin
                    if (!hash_lane_q[0] && hash_lane_q != 9'd276)
                        hash_low_q <= sp_sq_data;
                    if (hash_lane_q == 9'd276) begin
                        slot_valid_q[SLOT0] <= 1'b1;
                        slot_owner_q[SLOT0] <= OWN_SEQ;
                        clear_addr_q <= '0;
                        slot_owner_q[SLOT1] <= OWN_SEQ;
                        state_q <= ST_PREP_CLEAR;
                    end else begin
                        hash_lane_q <= hash_lane_q + 1'b1;
                    end
                end

                ST_PREP_CLEAR: begin
                    if (clear_addr_q == WORDS-1) begin
                        if (mem_mul_ready) begin
                            slot_owner_q[SLOT0] <= OWN_IDLE;
                            scatter_index_q <= '0;
                            state_q <= ST_SCAT_IDX_REQ;
                        end else begin
                            state_q <= ST_PREP_WAIT;
                        end
                    end else begin
                        clear_addr_q <= clear_addr_q + 1'b1;
                    end
                end

                ST_PREP_WAIT: if (mem_mul_ready) begin
                    slot_owner_q[SLOT0] <= OWN_IDLE;
                    scatter_index_q <= '0;
                    state_q <= ST_SCAT_IDX_REQ;
                end

                ST_SCAT_IDX_REQ: state_q <= ST_SCAT_IDX_WAIT;

                ST_SCAT_IDX_WAIT: if (samp_idx_rvalid[0]) begin
                    scatter_value_q <= samp_idx_rdata_flat[LOGN-1:0];
                    state_q <= ST_SCAT_MEM_WAIT;
                end

                ST_SCAT_MEM_WAIT: if (mem_seq_rvalid) begin
                    if (scatter_index_q == OMEGA-1) begin
                        slot_valid_q[SLOT1] <= 1'b1;
                        slot_owner_q[SLOT1] <= OWN_IDLE;
                        pc_q <= 3'd4;
                        state_q <= ST_MUL_ISSUE;
                    end else begin
                        scatter_index_q <= scatter_index_q + 1'b1;
                        state_q <= ST_SCAT_IDX_REQ;
                    end
                end

                ST_MUL_ISSUE: if (mul_issue_ready) begin
                    slot_owner_q[SLOT0] <= OWN_MUL;
                    slot_owner_q[SLOT3] <= OWN_MUL;
                    mul_start_q <= 1'b1;
                    state_q <= ST_MUL_RUN;
                end

                ST_MUL_RUN: if (mul_done) begin
                    slot_owner_q[SLOT0] <= OWN_IDLE;
                    slot_owner_q[SLOT3] <= OWN_IDLE;
                    slot_valid_q[SLOT3] <= 1'b1;
                    product_valid_q <= 1'b1;
                    pc_q <= 3'd5;
                    xor_addr_q <= '0;
                    state_q <= ST_XOR_ISSUE;
                end

                ST_XOR_ISSUE: if (xor_issue_ready) begin
                    slot_owner_q[SLOT1] <= OWN_SEQ;
                    slot_owner_q[SLOT3] <= OWN_SEQ;
                    slot_owner_q[SLOT2] <= OWN_SEQ;
                    state_q <= ST_XOR_READ;
                end

                ST_XOR_READ: state_q <= ST_XOR_WRITE;

                ST_XOR_WRITE: if (mem_seq_rvalid && result_ram_rvalid) begin
                    if (xor_addr_q == WORDS-1) begin
                        slot_valid_q[SLOT2] <= 1'b1;
                        slot_owner_q[SLOT1] <= OWN_IDLE;
                        slot_owner_q[SLOT3] <= OWN_IDLE;
                        slot_owner_q[SLOT2] <= OWN_IDLE;
                        pc_q <= 3'd6;
                        state_q <= ST_DONE;
                    end else begin
                        xor_addr_q <= xor_addr_q + 1'b1;
                        state_q <= ST_XOR_WRITE;
                    end
                end

                ST_DONE: state_q <= ST_IDLE;
                default: state_q <= ST_IDLE;
            endcase
        end
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (rst_n) begin
            assert (!mem_owner_conflict) else $error("Fast keygen memory owner collision");
            assert (!(sp_start_q && sponge_outstanding_q && !sp_done))
                else $error("Fast keygen sponge double issue");
            assert (!(samp_start_q && sampler_outstanding_q && !samp_done))
                else $error("Fast keygen sampler double issue");
            assert (!(mul_start_q && mul_outstanding_q && !mul_done))
                else $error("Fast keygen multiplier double issue");
            if (sp_done) assert (sponge_outstanding_q)
                else $error("Sponge completion without an outstanding command");
            if (samp_done) assert (sampler_outstanding_q)
                else $error("Sampler completion without an outstanding command");
            if (samp_done)
                assert (state_q == ST_Y_SAMPLE || state_q == ST_X_SAMPLE)
                    else $error("Sampler completion in an illegal state");
            if (mul_done) assert (mul_outstanding_q &&
                                  state_q == ST_MUL_RUN &&
                                  slot_owner_q[SLOT0] == OWN_MUL &&
                                  slot_owner_q[SLOT3] == OWN_MUL)
                else $error("Multiplier completion without an outstanding command");
            if (mul_start_q)
                assert (state_q == ST_MUL_RUN &&
                        slot_owner_q[SLOT0] == OWN_MUL &&
                        slot_owner_q[SLOT3] == OWN_MUL &&
                        slot_valid_q[SLOT0] && slot_valid_q[SLOT1] &&
                        mem_mul_ready && !product_valid_q)
                    else $error("Multiplier launched without legal dependencies");
            if (state_q == ST_MUL_ISSUE && !mul_issue_ready)
                assert (!mul_start_q)
                    else $error("Multiplier launch bypassed issue predicate");
            if (state_q == ST_MUL_RUN && !mul_start_q && !mul_done)
                assert (mul_outstanding_q)
                    else $error("Multiplier run lost its outstanding command");
            if (state_q == ST_X_SAMPLE && samp_start_q && y_byte_offset_q != 0)
                assert (previous_raw_q !== 64'bx)
                    else $error("x started without the y replay carry");
            if (state_q == ST_XOR_ISSUE && !xor_issue_ready)
                assert (!xor_result_re && !mem_seq_re)
                    else $error("XOR read bypassed issue predicate");
            if (state_q == ST_XOR_READ || state_q == ST_XOR_WRITE)
                assert (product_valid_q && slot_valid_q[SLOT3] &&
                        slot_valid_q[SLOT1] &&
                        slot_owner_q[SLOT1] == OWN_SEQ &&
                        slot_owner_q[SLOT3] == OWN_SEQ &&
                        slot_owner_q[SLOT2] == OWN_SEQ)
                    else $error("XOR ran without legal dependencies or ownership");
        end
    end
`endif
endmodule
