module hqc_hash_msg_stream import hqc_kem_pkg::*; (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  fast_desc_t   desc,
    input  logic [255:0] scalar_data,
    input  logic [7:0]   suffix,
    output logic [63:0]  msg_data,
    output logic [7:0]   msg_keep,
    output logic         msg_valid,
    output logic         msg_last,
    input  logic         msg_ready,
    output logic         busy,
    output logic         done
);
    logic [255:0] scalar_q;
    logic [7:0] suffix_q;
    logic [15:0] remaining_q;
    logic [2:0] beat_q;
    logic active_q;
    wire msg_fire = msg_valid && msg_ready;

    function automatic logic [7:0] keep_mask(input logic [15:0] remaining);
        case (remaining)
            16'd1: keep_mask = 8'h01;
            16'd2: keep_mask = 8'h03;
            16'd3: keep_mask = 8'h07;
            16'd4: keep_mask = 8'h0f;
            16'd5: keep_mask = 8'h1f;
            16'd6: keep_mask = 8'h3f;
            16'd7: keep_mask = 8'h7f;
            default: keep_mask = 8'hff;
        endcase
    endfunction

    always_comb begin
        case (beat_q)
            3'd0: msg_data = scalar_q[63:0];
            3'd1: msg_data = scalar_q[127:64];
            3'd2: msg_data = scalar_q[191:128];
            3'd3: msg_data = scalar_q[255:192];
            default: msg_data = {56'd0, suffix_q};
        endcase
        msg_keep = keep_mask(remaining_q);
        msg_valid = active_q;
        msg_last = active_q && (remaining_q <= 8);
        busy = active_q;
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scalar_q <= '0;
            suffix_q <= '0;
            remaining_q <= '0;
            beat_q <= '0;
            active_q <= 1'b0;
            done <= 1'b0;
        end else begin
            done <= 1'b0;
            if (start) begin
                scalar_q <= scalar_data;
                suffix_q <= suffix;
                remaining_q <= desc.length;
                beat_q <= '0;
                active_q <= (desc.length != 0);
                if (desc.length == 0)
                    done <= 1'b1;
            end else if (msg_fire) begin
                if (remaining_q <= 8) begin
                    remaining_q <= '0;
                    active_q <= 1'b0;
                    done <= 1'b1;
                end else begin
                    remaining_q <= remaining_q - 8;
                    beat_q <= beat_q + 1'b1;
                end
            end
        end
    end

`ifndef SYNTHESIS
    always_ff @(posedge clk) begin
        if (rst_n && start) begin
            assert (!active_q) else $error("Hash message stream double issue");
            assert (desc.length <= 16'd33)
                else $error("Scalar hash message exceeds 33 bytes");
        end
        if (rst_n && msg_fire) begin
            assert (msg_keep == keep_mask(remaining_q));
            assert (msg_last == (remaining_q <= 8));
        end
    end
`endif
endmodule
