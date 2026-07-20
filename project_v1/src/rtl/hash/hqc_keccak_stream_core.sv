// -----------------------------------------------------------------------------
// Low-area Keccak-f[1600] permutation using two 25x64 block memories.
// Every phase issues one lane read per cycle and consumes the registered result
// one cycle later. No complete 1600-bit round datapath is present.
// -----------------------------------------------------------------------------
module hqc_keccak_stream_core (
    input  logic          clk, rst_n,
    input  logic          load_we,
    input  logic [4:0]    load_addr,
    input  logic [63:0]   load_data,
    input  logic          start,
    input  logic [4:0]    read_addr,
    output logic [63:0]   read_data,
    output logic          busy, done
);
    function automatic logic [63:0] rotl64(input logic [63:0] v, input int n);
        rotl64 = (n == 0) ? v : ((v << n) | (v >> (64-n)));
    endfunction

    function automatic logic [5:0] rho_offset(input logic [4:0] lane);
        case (lane)
             0: rho_offset= 0;  1: rho_offset= 1;  2: rho_offset=62;
             3: rho_offset=28;  4: rho_offset=27;  5: rho_offset=36;
             6: rho_offset=44;  7: rho_offset= 6;  8: rho_offset=55;
             9: rho_offset=20; 10: rho_offset= 3; 11: rho_offset=10;
            12: rho_offset=43; 13: rho_offset=25; 14: rho_offset=39;
            15: rho_offset=41; 16: rho_offset=45; 17: rho_offset=15;
            18: rho_offset=21; 19: rho_offset= 8; 20: rho_offset=18;
            21: rho_offset= 2; 22: rho_offset=61; 23: rho_offset=56;
            default: rho_offset=14;
        endcase
    endfunction

    function automatic logic [4:0] pi_dest(input logic [4:0] lane);
        case (lane)
             0: pi_dest= 0;  1: pi_dest=10;  2: pi_dest=20;
             3: pi_dest= 5;  4: pi_dest=15;  5: pi_dest=16;
             6: pi_dest= 1;  7: pi_dest=11;  8: pi_dest=21;
             9: pi_dest= 6; 10: pi_dest= 7; 11: pi_dest=17;
            12: pi_dest= 2; 13: pi_dest=12; 14: pi_dest=22;
            15: pi_dest=23; 16: pi_dest= 8; 17: pi_dest=18;
            18: pi_dest= 3; 19: pi_dest=13; 20: pi_dest=14;
            21: pi_dest=24; 22: pi_dest= 9; 23: pi_dest=19;
            default: pi_dest=4;
        endcase
    endfunction

    function automatic logic [63:0] rc(input logic [4:0] r);
        case (r)
             0: rc=64'h0000000000000001;  1: rc=64'h0000000000008082;
             2: rc=64'h800000000000808a;  3: rc=64'h8000000080008000;
             4: rc=64'h000000000000808b;  5: rc=64'h0000000080000001;
             6: rc=64'h8000000080008081;  7: rc=64'h8000000000008009;
             8: rc=64'h000000000000008a;  9: rc=64'h0000000000000088;
            10: rc=64'h0000000080008009; 11: rc=64'h000000008000000a;
            12: rc=64'h000000008000808b; 13: rc=64'h800000000000008b;
            14: rc=64'h8000000000008089; 15: rc=64'h8000000000008003;
            16: rc=64'h8000000000008002; 17: rc=64'h8000000000000080;
            18: rc=64'h000000000000800a; 19: rc=64'h800000008000000a;
            20: rc=64'h8000000080008081; 21: rc=64'h8000000000008080;
            22: rc=64'h0000000080000001; default: rc=64'h8000000080008008;
        endcase
    endfunction

    typedef enum logic [3:0] {
        S_IDLE, S_THETA_C, S_THETA_D, S_THETA_APPLY,
        S_RHOPI_READ, S_RHOPI_ROTATE, S_RHOPI_WRITE,
        S_CHI_LOAD, S_CHI_WRITE, S_IOTA_READ,
        S_IOTA_WRITE, S_DONE
    } state_t;
    state_t state;

    logic a_we, b_we;
    logic [4:0] a_waddr, b_waddr, a_raddr, b_raddr;
    logic [63:0] a_wdata, b_wdata, a_rdata, b_rdata;
    hqc_keccak_lane_ram u_a (
        .clk, .we(a_we), .waddr(a_waddr), .wdata(a_wdata),
        .raddr(a_raddr), .rdata(a_rdata));
    hqc_keccak_lane_ram u_b (
        .clk, .we(b_we), .waddr(b_waddr), .wdata(b_wdata),
        .raddr(b_raddr), .rdata(b_rdata));

    logic [63:0] c [0:4], d [0:4], row_buf [0:4];
    logic [5:0] issue_lane;
    logic [4:0] lane_q;
    logic       pipe_valid;
    logic [2:0] col, row;
    logic [4:0] round;
    logic [63:0] rho_data;
    logic [5:0]  rho_left;

    assign done = (state == S_DONE);
    assign busy = (state != S_IDLE) && (state != S_DONE);
    assign read_data = a_rdata;

    always_comb begin
        a_we = 1'b0; b_we = 1'b0;
        a_waddr = '0; b_waddr = '0;
        a_wdata = '0; b_wdata = '0;
        a_raddr = '0; b_raddr = '0;

        if ((state == S_IDLE || state == S_DONE) && load_we) begin
            a_we = 1'b1;
            a_waddr = load_addr;
            a_wdata = load_data;
        end
        if (state == S_IDLE || state == S_DONE)
            a_raddr = read_addr;

        case (state)
            S_THETA_C, S_THETA_APPLY, S_RHOPI_READ:
                if (issue_lane < 25) a_raddr = issue_lane[4:0];
            S_CHI_LOAD:
                if (issue_lane < 5) b_raddr = 5'(row*5 + issue_lane);
            S_IOTA_READ: a_raddr = '0;
            default: ;
        endcase

        if (state == S_THETA_APPLY && pipe_valid) begin
            a_we = 1'b1;
            a_waddr = lane_q;
            a_wdata = a_rdata ^ d[lane_q % 5];
        end
        if (state == S_RHOPI_WRITE) begin
            b_we = 1'b1;
            b_waddr = pi_dest(lane_q);
            b_wdata = rho_data;
        end
        if (state == S_CHI_WRITE) begin
            a_we = 1'b1;
            a_waddr = 5'(row*5 + col);
            a_wdata = row_buf[col] ^
                      ((~row_buf[(col+1)%5]) & row_buf[(col+2)%5]);
        end
        if (state == S_IOTA_WRITE) begin
            a_we = 1'b1;
            a_waddr = '0;
            a_wdata = a_rdata ^ rc(round);
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE;
            issue_lane <= '0;
            lane_q <= '0;
            pipe_valid <= 1'b0;
            round <= '0;
            col <= '0;
            row <= '0;
            rho_data <= '0;
            rho_left <= '0;
        end else begin
            unique case (state)
                S_IDLE: if (start) begin
                    issue_lane <= '0;
                    round <= '0;
                    pipe_valid <= 1'b0;
                    for (int x=0; x<5; x++) c[x] <= '0;
                    state <= S_THETA_C;
                end

                S_THETA_C: begin
                    if (pipe_valid) c[lane_q % 5] <= c[lane_q % 5] ^ a_rdata;
                    if (issue_lane < 25) begin
                        lane_q <= issue_lane[4:0];
                        issue_lane <= issue_lane + 1'b1;
                        pipe_valid <= 1'b1;
                    end else pipe_valid <= 1'b0;
                    if (pipe_valid && lane_q == 5'd24) begin
                        issue_lane <= '0;
                        pipe_valid <= 1'b0;
                        state <= S_THETA_D;
                    end
                end

                S_THETA_D: begin
                    d[issue_lane] <= c[(issue_lane+4)%5] ^
                                     rotl64(c[(issue_lane+1)%5], 1);
                    if (issue_lane == 6'd4) begin
                        issue_lane <= '0;
                        pipe_valid <= 1'b0;
                        state <= S_THETA_APPLY;
                    end else issue_lane <= issue_lane + 1'b1;
                end

                S_THETA_APPLY: begin
                    if (issue_lane < 25) begin
                        lane_q <= issue_lane[4:0];
                        issue_lane <= issue_lane + 1'b1;
                        pipe_valid <= 1'b1;
                    end else pipe_valid <= 1'b0;
                    if (pipe_valid && lane_q == 5'd24) begin
                        issue_lane <= '0;
                        pipe_valid <= 1'b0;
                        state <= S_RHOPI_READ;
                    end
                end

                S_RHOPI_READ: begin
                    if (!pipe_valid) begin
                        lane_q <= issue_lane[4:0];
                        pipe_valid <= 1'b1;
                    end else begin
                        rho_data <= a_rdata;
                        rho_left <= rho_offset(lane_q);
                        pipe_valid <= 1'b0;
                        state <= S_RHOPI_ROTATE;
                    end
                end

                S_RHOPI_ROTATE: begin
                    if (rho_left == 0) begin
                        state <= S_RHOPI_WRITE;
                    end else begin
                        rho_data <= {rho_data[62:0], rho_data[63]};
                        rho_left <= rho_left - 1'b1;
                    end
                end

                S_RHOPI_WRITE: begin
                    if (issue_lane == 6'd24) begin
                        issue_lane <= '0;
                        row <= '0;
                        state <= S_CHI_LOAD;
                    end else begin
                        issue_lane <= issue_lane + 1'b1;
                        state <= S_RHOPI_READ;
                    end
                end

                S_CHI_LOAD: begin
                    if (pipe_valid) row_buf[lane_q] <= b_rdata;
                    if (issue_lane < 5) begin
                        lane_q <= issue_lane[4:0];
                        issue_lane <= issue_lane + 1'b1;
                        pipe_valid <= 1'b1;
                    end else pipe_valid <= 1'b0;
                    if (pipe_valid && lane_q == 5'd4) begin
                        col <= '0;
                        issue_lane <= '0;
                        pipe_valid <= 1'b0;
                        state <= S_CHI_WRITE;
                    end
                end

                S_CHI_WRITE: begin
                    if (col == 3'd4) begin
                        col <= '0;
                        if (row == 3'd4) state <= S_IOTA_READ;
                        else begin
                            row <= row + 1'b1;
                            issue_lane <= '0;
                            pipe_valid <= 1'b0;
                            state <= S_CHI_LOAD;
                        end
                    end else col <= col + 1'b1;
                end

                S_IOTA_READ: state <= S_IOTA_WRITE;

                S_IOTA_WRITE: begin
                    if (round == 5'd23) begin
                        state <= S_DONE;
                    end else begin
                        round <= round + 1'b1;
                        issue_lane <= '0;
                        pipe_valid <= 1'b0;
                        for (int x=0; x<5; x++) c[x] <= '0;
                        state <= S_THETA_C;
                    end
                end

                S_DONE: state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
