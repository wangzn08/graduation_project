// Streaming SHA3-256/SHA3-512/SHAKE256 sponge. Any HQC-specific domain byte
// is part of the caller's message; domain selects the FIPS-202 rate and suffix.
module hqc_sponge_fast import hqc_kem_pkg::*; #(
    parameter bit WIDE_SQUEEZE=0,
    parameter bit PAIR_ROUNDS=0
) (
    input  logic        clk,
`ifdef HQC51_JOIN_INTEGRATED
    input wire join_start, input wire [255:0] secret_seed,public_seed,
    output wire join_h_we, output wire [7:0] join_h_addr, output wire [127:0] join_h_data,
`endif
    input  logic        rst_n,
    input  logic        start,
    input  hdom_e       domain,
    input  logic [15:0] msg_len_bytes,
    input  logic [15:0] sq_len_bytes,
    input  logic        sq_continuous,
    input  logic        sq_stop,
    input  logic [63:0] msg_data,
    input  logic [7:0]  msg_keep,
    input  logic        msg_valid,
    input  logic        msg_last,
    output logic        msg_ready,
    output logic [63:0] sq_data,
    output logic        sq_valid,
    output wire [63:0]  sq_data_hi,
    output wire         sq_two,
    input  logic        sq_ready,
    output logic        busy,
    output logic        done
);
    typedef enum logic [3:0] {
        SP_IDLE,
        SP_CLEAR,
        SP_ABSORB,
        SP_PAD_SUFFIX,
        SP_PAD_FINAL,
        SP_PERMUTE,
        SP_SQUEEZE
    } sponge_state_e;

    typedef enum logic [1:0] {
        PERM_TO_ABSORB,
        PERM_TO_PAD,
        PERM_TO_SQUEEZE
    } perm_target_e;

    sponge_state_e sponge_state_q;
    perm_target_e perm_target_q;
    (* use_dsp = "no" *) logic [63:0] state_lane_q [0:24];
    logic [1599:0] state_flat;
    logic [1599:0] round_state;
    wire [1599:0] first_round;
    logic [4:0] round_q;
    logic [4:0] rate_lanes_q;
    logic [7:0] suffix_q;
    logic [4:0] absorb_lane_q;
    logic [4:0] pad_lane_q;
    logic [2:0] pad_byte_q;
    logic [4:0] squeeze_lane_q;
    logic [7:0] block_bytes_q;
    logic [15:0] msg_remaining_q;
    logic [15:0] sq_remaining_q;
    logic sq_continuous_q;

    logic lane_we;
    logic [4:0] lane_waddr;
    logic [63:0] lane_xor_data;
    logic [63:0] msg_byte_mask;
    logic [3:0] accepted_bytes;
    logic [8:0] block_bytes_after;

    wire msg_fire = msg_valid && msg_ready;
    wire sq_fire = sq_valid && sq_ready;
`ifdef HQC_VIVADO
    localparam bit PACKED_UPDATE = 1;
`else
    localparam bit PACKED_UPDATE = 0;
`endif

    function automatic logic [4:0] rate_lanes(input hdom_e selected_domain);
        if (selected_domain == H_I || selected_domain == H_G)
            rate_lanes = 5'd9;
        else
            rate_lanes = 5'd17;
    endfunction

    function automatic logic [7:0] fips_suffix(input hdom_e selected_domain);
        if (selected_domain == X_SHAKE)
            fips_suffix = 8'h1f;
        else
            fips_suffix = 8'h06;
    endfunction

    function automatic logic [3:0] transfer_bytes(input logic [15:0] remaining);
        if (remaining >= 8)
            transfer_bytes = 4'd8;
        else
            transfer_bytes = remaining[3:0];
    endfunction

    function automatic logic [63:0] byte_at(
        input logic [7:0] value,
        input logic [2:0] byte_pos
    );
        case (byte_pos)
            3'd0: byte_at = {56'd0, value};
            3'd1: byte_at = {48'd0, value, 8'd0};
            3'd2: byte_at = {40'd0, value, 16'd0};
            3'd3: byte_at = {32'd0, value, 24'd0};
            3'd4: byte_at = {24'd0, value, 32'd0};
            3'd5: byte_at = {16'd0, value, 40'd0};
            3'd6: byte_at = {8'd0, value, 48'd0};
            default: byte_at = {value, 56'd0};
        endcase
    endfunction

`ifdef HQC51_JOIN_INTEGRATED
    logic join_live;
    wire js,jr,jl,jc,jvalid;
    wire [4:0] ji;
    wire [1:0] jlane;
    wire [63:0] jseed,jword;
    wire [1599:0] parked;
    always_ff @(posedge clk or negedge rst_n)
        if(!rst_n) join_live<=0;
        else if(join_start) join_live<=1;
        else if(sq_stop) join_live<=0;
    hqc51_join_core joiner(.clk,.rst_n(rst_n && (join_start || join_live)),.start(join_start),.secret_seed,.public_seed,
        .active_state(state_flat),.round_result(first_round),.join_round(ji),.join_step(js),
        .join_restore(jr),.join_load(jl),.join_clear(jc),.join_lane(jlane),.join_seed(jseed),
        .parked,.take(join_live && sq_ready && !sq_stop),.valid(jvalid),.secret_word(jword),
        .h_we(join_h_we),.h_done(),.h_addr(join_h_addr),.h_data(join_h_data));
`endif
    generate
        for (genvar lane = 0; lane < 25; lane++) begin : g_state_lanes
            assign state_flat[64*lane +: 64] = state_lane_q[lane];
            always_ff @(posedge clk) begin
`ifdef HQC51_JOIN_INTEGRATED
                if(join_live) begin
                    if(jr) state_lane_q[lane]<=parked[lane*64+:64];
                    else if(jl && lane<4 && jlane==lane) state_lane_q[lane]<=jseed;
                    else if(jc) state_lane_q[lane]<=lane==4?64'h1f:lane==16?64'h8000000000000000:0;
                    else if(js) state_lane_q[lane]<=first_round[lane*64+:64];
                end else
`endif
                if (sponge_state_q == SP_CLEAR)
                    state_lane_q[lane] <= '0;
                else if (sponge_state_q == SP_PERMUTE ||
                         (PACKED_UPDATE && lane < 17 && lane_we && lane_waddr == lane))
                    state_lane_q[lane] <= round_state[64*lane +: 64];
                else if (lane < 17 && lane_we && lane_waddr == lane)
                    state_lane_q[lane] <= state_lane_q[lane] ^ lane_xor_data;
            end
        end
    endgenerate

    hqc_keccak_round #(.PACKED_UPDATE(PACKED_UPDATE)) u_round (
        .state_in(state_flat),
`ifdef HQC51_JOIN_INTEGRATED
        .round_index(join_live?ji:round_q),.permute(join_live || sponge_state_q==SP_PERMUTE),
`else
        .round_index(round_q),
        .state_out(first_round),
        .permute(sponge_state_q == SP_PERMUTE),
`endif
`ifdef HQC51_JOIN_INTEGRATED
        .state_out(first_round),
`endif
        .absorb_data(lane_xor_data)
    );
    if (PAIR_ROUNDS) begin : g_pair_rounds
        wire [1599:0] second_round;
        hqc_keccak_round u_second_round (
            .state_in(first_round), .round_index({round_q[4:1], 1'b1}),
            .state_out(second_round), .permute(1'b1), .absorb_data(64'b0)
        );
        assign round_state = sponge_state_q == SP_PERMUTE ? second_round : first_round;
    end else begin : g_single_round
        assign round_state = first_round;
    end

    always_comb begin
        accepted_bytes = transfer_bytes(msg_remaining_q);
        block_bytes_after = block_bytes_q + accepted_bytes;
        msg_byte_mask = '0;
        for (int byte_i = 0; byte_i < 8; byte_i++)
            if (msg_keep[byte_i])
                msg_byte_mask[8*byte_i +: 8] = 8'hff;

        lane_we = 1'b0;
        lane_waddr = '0;
        lane_xor_data = '0;
        unique case (sponge_state_q)
            SP_ABSORB: if (msg_fire) begin
                lane_we = 1'b1;
                lane_waddr = absorb_lane_q;
                lane_xor_data = msg_data & msg_byte_mask;
            end
            SP_PAD_SUFFIX: begin
                lane_we = 1'b1;
                lane_waddr = pad_lane_q;
                lane_xor_data = byte_at(suffix_q, pad_byte_q);
                if (pad_lane_q == rate_lanes_q-1'b1)
                    lane_xor_data = lane_xor_data ^ 64'h8000_0000_0000_0000;
            end
            SP_PAD_FINAL: begin
                lane_we = 1'b1;
                lane_waddr = rate_lanes_q-1'b1;
                lane_xor_data = 64'h8000_0000_0000_0000;
            end
            default: ;
        endcase
    end

    assign msg_ready =
`ifdef HQC51_JOIN_INTEGRATED
                       (join_live && msg_remaining_q != 0) ||
`endif
                       (sponge_state_q == SP_ABSORB) &&
                       (msg_remaining_q != 0);
    assign sq_valid =
`ifdef HQC51_JOIN_INTEGRATED
                      (join_live && jvalid && !sq_stop) ||
`endif
                      (sponge_state_q == SP_SQUEEZE) && !sq_stop &&
                      (sq_continuous_q || (sq_remaining_q != 0));
    wire [4:0] squeeze_next_lane = squeeze_lane_q+1'b1;
    assign sq_two = WIDE_SQUEEZE && sq_valid && !sq_continuous_q &&
                    sq_remaining_q>=16 && squeeze_next_lane<rate_lanes_q;
    if (WIDE_SQUEEZE) begin : g_squeeze_pairs
        wire [63:0] even_lanes[0:8], odd_lanes[0:7];
        wire [3:0] pair_addr = squeeze_lane_q[4:1];
        for (genvar i=0;i<9;i++) begin : g_even
            assign even_lanes[i]=state_lane_q[2*i];
            if (i<8) assign odd_lanes[i]=state_lane_q[2*i+1];
        end
        // Two-lane transfers start on even positions. An odd position
        // can occur on a final short word or a narrow continuous stream.
        assign sq_data_hi = odd_lanes[pair_addr[2:0]];
        assign sq_data = squeeze_lane_q[0] ? sq_data_hi : even_lanes[pair_addr];
`ifndef SYNTHESIS
        always @(posedge clk) if (rst_n && sq_two)
            assert (!squeeze_lane_q[0]) else $fatal(1,"Wide squeeze pair is not lane-aligned");
`endif
    end else begin : g_squeeze_single
        assign sq_data =
`ifdef HQC51_JOIN_INTEGRATED
                         join_live ? jword :
`endif
                         state_lane_q[squeeze_lane_q];
        assign sq_data_hi = '0;
    end
    wire [15:0] squeeze_bytes = sq_two ? 16'd16 : 16'd8;
    assign busy =
`ifdef HQC51_JOIN_INTEGRATED
        join_live ||
`endif
        (sponge_state_q != SP_IDLE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sponge_state_q <= SP_IDLE;
            perm_target_q <= PERM_TO_ABSORB;
            round_q <= '0;
            rate_lanes_q <= 5'd17;
            suffix_q <= 8'h06;
            absorb_lane_q <= '0;
            pad_lane_q <= '0;
            pad_byte_q <= '0;
            squeeze_lane_q <= '0;
            block_bytes_q <= '0;
            msg_remaining_q <= '0;
            sq_remaining_q <= '0;
            sq_continuous_q <= 1'b0;
            done <= 1'b0;
        end else begin
            done <= 1'b0;
`ifdef HQC51_JOIN_INTEGRATED
            if(join_start || join_live) begin
                sponge_state_q<=SP_IDLE;
                done<=join_live && sq_stop;
                if(join_start) sq_continuous_q<=sq_continuous;
                else if(sq_stop) sq_continuous_q<=0;
                if(join_start) msg_remaining_q<=msg_len_bytes;
                else if(msg_fire) msg_remaining_q<=msg_remaining_q-8;
            end else
`endif
            if (sq_stop && sq_continuous_q &&
                ((sponge_state_q == SP_SQUEEZE) ||
                 ((sponge_state_q == SP_PERMUTE) &&
                  (perm_target_q == PERM_TO_SQUEEZE)))) begin
                sq_continuous_q <= 1'b0;
                sponge_state_q <= SP_IDLE;
                done <= 1'b1;
            end else unique case (sponge_state_q)
                SP_IDLE: if (start) begin
                    rate_lanes_q <= rate_lanes(domain);
                    suffix_q <= fips_suffix(domain);
                    absorb_lane_q <= '0;
                    block_bytes_q <= '0;
                    msg_remaining_q <= msg_len_bytes;
                    sq_remaining_q <= sq_len_bytes;
                    sq_continuous_q <= sq_continuous;
                    sponge_state_q <= SP_CLEAR;
                end

                SP_CLEAR: begin
                        pad_lane_q <= '0;
                        pad_byte_q <= '0;
                        if (msg_remaining_q == 0)
                            sponge_state_q <= SP_PAD_SUFFIX;
                        else
                            sponge_state_q <= SP_ABSORB;
                end

                SP_ABSORB: if (msg_fire) begin
                    if ((msg_remaining_q <= 8) != msg_last) begin
                        sponge_state_q <= SP_IDLE;
                    end else if (msg_remaining_q <= 8) begin
                        msg_remaining_q <= '0;
                        if (block_bytes_after == ({4'd0, rate_lanes_q} << 3)) begin
                            absorb_lane_q <= '0;
                            block_bytes_q <= '0;
                            pad_lane_q <= '0;
                            pad_byte_q <= '0;
                            round_q <= '0;
                            perm_target_q <= PERM_TO_PAD;
                            sponge_state_q <= SP_PERMUTE;
                        end else begin
                            pad_lane_q <= block_bytes_after[8:3];
                            pad_byte_q <= block_bytes_after[2:0];
                            sponge_state_q <= SP_PAD_SUFFIX;
                        end
                    end else begin
                        msg_remaining_q <= msg_remaining_q - 8;
                        if (block_bytes_after == ({4'd0, rate_lanes_q} << 3)) begin
                            absorb_lane_q <= '0;
                            block_bytes_q <= '0;
                            round_q <= '0;
                            perm_target_q <= PERM_TO_ABSORB;
                            sponge_state_q <= SP_PERMUTE;
                        end else begin
                            absorb_lane_q <= absorb_lane_q + 1'b1;
                            block_bytes_q <= block_bytes_after[7:0];
                        end
                    end
                end

                SP_PAD_SUFFIX: begin
                    if (pad_lane_q == rate_lanes_q-1'b1) begin
                        round_q <= '0;
                        perm_target_q <= PERM_TO_SQUEEZE;
                        sponge_state_q <= SP_PERMUTE;
                    end else begin
                        sponge_state_q <= SP_PAD_FINAL;
                    end
                end

                SP_PAD_FINAL: begin
                    round_q <= '0;
                    perm_target_q <= PERM_TO_SQUEEZE;
                    sponge_state_q <= SP_PERMUTE;
                end

                SP_PERMUTE: begin
                    if (round_q == (PAIR_ROUNDS ? 5'd22 : 5'd23)) begin
                        round_q <= '0;
                        unique case (perm_target_q)
                            PERM_TO_ABSORB: sponge_state_q <= SP_ABSORB;
                            PERM_TO_PAD: sponge_state_q <= SP_PAD_SUFFIX;
                            default: begin
                                squeeze_lane_q <= '0;
                                if (!sq_continuous_q && sq_remaining_q == 0) begin
                                    sponge_state_q <= SP_IDLE;
                                    done <= 1'b1;
                                end else begin
                                    sponge_state_q <= SP_SQUEEZE;
                                end
                            end
                        endcase
                    end else begin
                        round_q <= round_q + (PAIR_ROUNDS ? 5'd2 : 5'd1);
                    end
                end

                SP_SQUEEZE: if (sq_fire) begin
                    if (!sq_continuous_q && sq_remaining_q <= squeeze_bytes) begin
                        sq_remaining_q <= '0;
                        sponge_state_q <= SP_IDLE;
                        done <= 1'b1;
                    end else begin
                        if (!sq_continuous_q)
                            sq_remaining_q <= sq_remaining_q - squeeze_bytes;
                        if ((sq_two ? squeeze_next_lane : squeeze_lane_q) == rate_lanes_q-1'b1) begin
                            squeeze_lane_q <= '0;
                            round_q <= '0;
                            perm_target_q <= PERM_TO_SQUEEZE;
                            sponge_state_q <= SP_PERMUTE;
                        end else begin
                            squeeze_lane_q <= squeeze_next_lane + {4'b0,sq_two};
                        end
                    end
                end

                default: sponge_state_q <= SP_IDLE;
            endcase
        end
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (rst_n && msg_fire) begin
            if ((msg_remaining_q <= 8) != msg_last)
                $error("Sponge msg_last disagrees with msg_len_bytes");
            if (msg_keep != ((msg_remaining_q >= 8) ? 8'hff :
                ((9'h001 << msg_remaining_q[3:0]) - 1'b1)))
                $error("Sponge msg_keep disagrees with msg_len_bytes");
        end
        if (rst_n && sq_stop)
            assert (sq_continuous_q &&
                    (
`ifdef HQC51_JOIN_INTEGRATED
                     (join_live && msg_remaining_q == 0) ||
`endif
                     (sponge_state_q == SP_SQUEEZE) ||
                     ((sponge_state_q == SP_PERMUTE) &&
                      (perm_target_q == PERM_TO_SQUEEZE))))
                else $error("Sponge stop outside continuous squeeze");
    end
`endif
endmodule
