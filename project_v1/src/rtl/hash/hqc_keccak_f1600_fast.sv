// 24-cycle Keccak-f[1600] controller around one fixed-wiring round datapath.
module hqc_keccak_f1600_fast (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        load_we,
    input  logic [4:0]  load_addr,
    input  logic [63:0] load_data,
    input  logic        start,
    input  logic [4:0]  read_addr,
    output logic [63:0] read_data,
    output logic        busy,
    output logic        done
);
    (* use_dsp = "no" *) logic [1599:0] state_q;
    logic [1599:0] round_state;
    logic [4:0] round_q;

    hqc_keccak_round u_round (
        .state_in(state_q),
        .round_index(round_q),
        .state_out(round_state),
        .permute(1'b1),
        .absorb_data(64'd0)
    );

    always_ff @(posedge clk) begin
        read_data <= state_q[64*read_addr +: 64];
        if (!busy && load_we)
            state_q[64*load_addr +: 64] <= load_data;
        else if (busy)
            state_q <= round_state;
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            busy <= 1'b0;
            done <= 1'b0;
            round_q <= '0;
        end else begin
            done <= 1'b0;
            if (!busy) begin
                if (start) begin
                    busy <= 1'b1;
                    round_q <= '0;
                end
            end else begin
                if (round_q == 5'd23) begin
                    busy <= 1'b0;
                    done <= 1'b1;
                end else begin
                    round_q <= round_q + 1'b1;
                end
            end
        end
    end
endmodule
