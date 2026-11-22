// HQC-1 v5.1 seed derivation client. The caller grants an exclusive,
// idle sponge from start through done; no Keccak instance is owned here.
module hqc51_seed_expand import hqc_kem_pkg::*; (
    input  logic clk, rst_n, start,
    input  logic [255:0] seed_kem,
    output logic busy, done,
    output logic [255:0] seed_pke, seed_dk, seed_ek,
    output logic [127:0] sigma,
    output logic sp_start,
    output hdom_e sp_domain,
    output logic [15:0] sp_msg_len, sp_sq_len,
    output logic [63:0] sp_msg_data,
    output logic [7:0] sp_msg_keep,
    output logic sp_msg_valid, sp_msg_last,
    input  logic sp_msg_ready,
    input  logic [63:0] sp_sq_data,
    input  logic sp_sq_valid,
    output logic sp_sq_ready
);
    localparam logic [7:0] KEM_SEP = 8'h10, HASH_I_SEP = 8'h02;
    typedef enum logic [1:0] {IDLE, LAUNCH, ABSORB, SQUEEZE} state_e;
    state_e state_q;
    logic hash_i_q;
    logic [2:0] lane_q;
    logic [255:0] seed_kem_q;
    wire [255:0] message_seed = hash_i_q ? seed_pke : seed_kem_q;

    assign busy = state_q != IDLE;
    assign sp_start = state_q == LAUNCH;
    assign sp_domain = hash_i_q ? H_I : X_SHAKE;
    assign sp_msg_len = 16'd33;
    assign sp_sq_len = hash_i_q ? 16'd64 : 16'd48;
    assign sp_msg_valid = state_q == ABSORB;
    assign sp_msg_last = sp_msg_valid && lane_q == 4;
    assign sp_msg_keep = sp_msg_last ? 8'h01 : 8'hff;
    assign sp_msg_data = sp_msg_last ? {56'b0, hash_i_q ? HASH_I_SEP : KEM_SEP} :
                                     message_seed[64*lane_q[1:0] +: 64];
    assign sp_sq_ready = state_q == SQUEEZE;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_q <= IDLE;
            lane_q <= '0;
            hash_i_q <= 1'b0;
            done <= 1'b0;
            seed_kem_q <= '0;
            seed_pke <= '0;
            sigma <= '0;
            seed_dk <= '0;
            seed_ek <= '0;
        end else begin
            done <= 1'b0;
            case (state_q)
                IDLE: if (start) begin
                    seed_kem_q <= seed_kem;
                    hash_i_q <= 1'b0;
                    state_q <= LAUNCH;
                end
                LAUNCH: begin
                    lane_q <= '0;
                    state_q <= ABSORB;
                end
                ABSORB: if (sp_msg_ready) begin
                    if (sp_msg_last) begin
                        lane_q <= '0;
                        state_q <= SQUEEZE;
                    end else lane_q <= lane_q + 1'b1;
                end
                SQUEEZE: if (sp_sq_valid) begin
                    lane_q <= lane_q + 1'b1;
                    if (!hash_i_q) begin
                        if (lane_q < 4) seed_pke[64*lane_q[1:0] +: 64] <= sp_sq_data;
                        else sigma[64*lane_q[0] +: 64] <= sp_sq_data;
                        if (lane_q == 5) begin
                            hash_i_q <= 1'b1;
                            state_q <= LAUNCH;
                        end
                    end else begin
                        if (lane_q < 4) seed_dk[64*lane_q[1:0] +: 64] <= sp_sq_data;
                        else seed_ek[64*lane_q[1:0] +: 64] <= sp_sq_data;
                        if (lane_q == 7) begin
                            state_q <= IDLE;
                            done <= 1'b1;
                        end
                    end
                end
                default: state_q <= IDLE;
            endcase
        end
    end
endmodule
