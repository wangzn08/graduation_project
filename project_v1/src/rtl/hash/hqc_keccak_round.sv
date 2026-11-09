// One fully combinational Keccak-f[1600] round. Lane i occupies
// state[64*i +: 64], matching the little-endian uint64_t layout in FIPS-202.
module hqc_keccak_round #(
`ifdef HQC_VIVADO
    parameter bit FUSED_CHI = 1,
`else
    parameter bit FUSED_CHI = 0,
`endif
    parameter bit PACKED_UPDATE = 0
) (
    input  logic [1599:0] state_in,
    input  logic [4:0]    round_index,
    output logic [1599:0] state_out,
    input  logic          permute,
    input  logic [63:0]   absorb_data
);
    logic [63:0] a [0:24];
    logic [63:0] c [0:4];
    logic [63:0] d [0:4];
    logic [63:0] theta [0:24];
    logic [63:0] b [0:24];
    wire [63:0] b_state [0:24];
    wire [63:0] b_delta [0:24];
    logic [63:0] chi [0:24];

    function automatic int rho_offset(input int lane);
        case (lane)
             0: rho_offset =  0;  1: rho_offset =  1;
             2: rho_offset = 62;  3: rho_offset = 28;
             4: rho_offset = 27;  5: rho_offset = 36;
             6: rho_offset = 44;  7: rho_offset =  6;
             8: rho_offset = 55;  9: rho_offset = 20;
            10: rho_offset =  3; 11: rho_offset = 10;
            12: rho_offset = 43; 13: rho_offset = 25;
            14: rho_offset = 39; 15: rho_offset = 41;
            16: rho_offset = 45; 17: rho_offset = 15;
            18: rho_offset = 21; 19: rho_offset =  8;
            20: rho_offset = 18; 21: rho_offset =  2;
            22: rho_offset = 61; 23: rho_offset = 56;
            default: rho_offset = 14;
        endcase
    endfunction

    function automatic logic [63:0] round_constant(input logic [4:0] round_i);
        case (round_i)
             0: round_constant = 64'h0000000000000001;
             1: round_constant = 64'h0000000000008082;
             2: round_constant = 64'h800000000000808a;
             3: round_constant = 64'h8000000080008000;
             4: round_constant = 64'h000000000000808b;
             5: round_constant = 64'h0000000080000001;
             6: round_constant = 64'h8000000080008081;
             7: round_constant = 64'h8000000000008009;
             8: round_constant = 64'h000000000000008a;
             9: round_constant = 64'h0000000000000088;
            10: round_constant = 64'h0000000080008009;
            11: round_constant = 64'h000000008000000a;
            12: round_constant = 64'h000000008000808b;
            13: round_constant = 64'h800000000000008b;
            14: round_constant = 64'h8000000000008089;
            15: round_constant = 64'h8000000000008003;
            16: round_constant = 64'h8000000000008002;
            17: round_constant = 64'h8000000000000080;
            18: round_constant = 64'h000000000000800a;
            19: round_constant = 64'h800000008000000a;
            20: round_constant = 64'h8000000080008081;
            21: round_constant = 64'h8000000000008080;
            22: round_constant = 64'h0000000080000001;
            23: round_constant = 64'h8000000080008008;
            default: round_constant = '0;
        endcase
    endfunction

    generate
        for (genvar lane = 0; lane < 25; lane++) begin : g_unpack
            assign a[lane] = state_in[64*lane +: 64];
        end

        for (genvar x = 0; x < 5; x++) begin : g_theta_columns
            assign c[x] = a[x] ^ a[x+5] ^ a[x+10] ^ a[x+15] ^ a[x+20];
            if (PACKED_UPDATE) begin : g_packed
                for (genvar z = 0; z < 64; z += 2) begin : g_pair
                    LUT6_2 #(.INIT(64'h0ff00ff066666666)) u_delta (
                        .I0(c[(x+4)%5][z]), .I1(c[(x+1)%5][(z+63)%64]),
                        .I2(c[(x+4)%5][z+1]), .I3(c[(x+1)%5][z]),
                        .I4(1'b0), .I5(1'b1), .O5(d[x][z]), .O6(d[x][z+1])
                    );
                end
            end else begin : g_plain
                assign d[x] = c[(x+4)%5] ^ {c[(x+1)%5][62:0], c[(x+1)%5][63]};
            end
        end

        for (genvar y = 0; y < 5; y++) begin : g_theta_rows
            for (genvar x = 0; x < 5; x++) begin : g_theta_lanes
                localparam int LANE = x + 5*y;
                if (PACKED_UPDATE) begin : g_packed
                    for (genvar z = 0; z < 64; z += 2) begin : g_pair
                        LUT6_2 #(.INIT(64'h0ff00ff066666666)) u_theta (
                            .I0(a[LANE][z]), .I1(d[x][z]),
                            .I2(a[LANE][z+1]), .I3(d[x][z+1]),
                            .I4(1'b0), .I5(1'b1), .O5(theta[LANE][z]), .O6(theta[LANE][z+1])
                        );
                    end
                end else begin : g_plain
                    assign theta[LANE] = a[LANE] ^ d[x];
                end
            end
        end

        for (genvar y = 0; y < 5; y++) begin : g_rhopi_rows
            for (genvar x = 0; x < 5; x++) begin : g_rhopi_lanes
                localparam int SOURCE = x + 5*y;
                localparam int DEST = y + 5*((2*x + 3*y) % 5);
                localparam int ROT = rho_offset(SOURCE);
                if (ROT == 0) begin : g_no_rotate
                    assign b[DEST] = theta[SOURCE];
                    assign b_state[DEST] = a[SOURCE];
                    assign b_delta[DEST] = d[x];
                end else begin : g_rotate
                    assign b[DEST] = {
                        theta[SOURCE][63-ROT:0],
                        theta[SOURCE][63:64-ROT]
                    };
                    assign b_state[DEST] = {a[SOURCE][63-ROT:0], a[SOURCE][63:64-ROT]};
                    assign b_delta[DEST] = {d[x][63-ROT:0], d[x][63:64-ROT]};
                end
            end
        end

        for (genvar y = 0; y < 5; y++) begin : g_chi_rows
            for (genvar x = 0; x < 5; x++) begin : g_chi_lanes
                localparam int LANE = x + 5*y;
                if (PACKED_UPDATE) begin : g_update
                    localparam int N1 = (x+1)%5 + 5*y;
                    localparam int N2 = (x+2)%5 + 5*y;
                    localparam int N3 = (x+3)%5 + 5*y;
                    wire [63:0] rc = round_constant(round_index);
                    for (genvar z = 0; z < 64; z++) begin : g_bit
                        if (LANE < 17) begin : g_rate
                            wire chi_a;
                            if (LANE == 0 && ((64'h800000008000808b >> z) & 1))
                                assign chi_a = b[LANE][z] ^ rc[z];
                            else
                                assign chi_a = b[LANE][z];
                            // Select round Chi/Iota or absorb XOR in the same LUT.
                            LUT6 #(.INIT(64'h9a9a9a9a00ffff00)) u_update (
                                .I0(chi_a), .I1(b[N1][z]), .I2(b[N2][z]),
                                .I3(a[LANE][z]), .I4(absorb_data[z]), .I5(permute),
                                .O(state_out[64*LANE+z])
                            );
                        end else if (LANE == 17 || LANE == 20 || LANE == 22) begin : g_pair
                            LUT6_2 #(.INIT(64'hc3ccc3cc9a9a9a9a)) u_chi_pair (
                                .I0(b[LANE][z]), .I1(b[N1][z]), .I2(b[N2][z]), .I3(b[N3][z]),
                                .I4(1'b0), .I5(1'b1),
                                .O5(state_out[64*LANE+z]), .O6(state_out[64*N1+z])
                            );
                        end else if (LANE == 19 || LANE == 24) begin : g_single
                            assign state_out[64*LANE+z] = b[LANE][z] ^ (~b[N1][z] & b[N2][z]);
                        end
                    end
                end else if (FUSED_CHI) begin : g_fused
                    // (a0^d0) ^ (~(a1^d1) & (a2^d2)) fits one LUT6.
                    // Explicit mapping avoids retaining three shared theta XORs.
                    for (genvar z = 0; z < 64; z++) begin : g_bit
                        (* dont_touch = "yes" *) LUT6 #(.INIT(64'h6666966996696666)) u_chi (
                            .I0(b_state[LANE][z]), .I1(b_delta[LANE][z]),
                            .I2(b_state[((x+1)%5)+5*y][z]), .I3(b_delta[((x+1)%5)+5*y][z]),
                            .I4(b_state[((x+2)%5)+5*y][z]), .I5(b_delta[((x+2)%5)+5*y][z]),
                            .O(chi[LANE][z])
                        );
                    end
                end else begin : g_reference
                    assign chi[LANE] = b[LANE] ^
                        ((~b[((x+1)%5) + 5*y]) & b[((x+2)%5) + 5*y]);
                end
                if (!PACKED_UPDATE && LANE == 0) begin : g_iota
                    assign state_out[64*LANE +: 64] =
                        chi[LANE] ^ round_constant(round_index);
                end else if (!PACKED_UPDATE) begin : g_plain
                    assign state_out[64*LANE +: 64] = chi[LANE];
                end
            end
        end
    endgenerate
endmodule
