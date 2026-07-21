// One fully combinational Keccak-f[1600] round. Lane i occupies
// state[64*i +: 64], matching the little-endian uint64_t layout in FIPS-202.
module hqc_keccak_round (
    input  logic [1599:0] state_in,
    input  logic [4:0]    round_index,
    output logic [1599:0] state_out
);
    logic [63:0] a [0:24];
    logic [63:0] c [0:4];
    logic [63:0] d [0:4];
    logic [63:0] theta [0:24];
    logic [63:0] b [0:24];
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
            assign d[x] = c[(x+4)%5] ^ {c[(x+1)%5][62:0], c[(x+1)%5][63]};
        end

        for (genvar y = 0; y < 5; y++) begin : g_theta_rows
            for (genvar x = 0; x < 5; x++) begin : g_theta_lanes
                localparam int LANE = x + 5*y;
                assign theta[LANE] = a[LANE] ^ d[x];
            end
        end

        for (genvar y = 0; y < 5; y++) begin : g_rhopi_rows
            for (genvar x = 0; x < 5; x++) begin : g_rhopi_lanes
                localparam int SOURCE = x + 5*y;
                localparam int DEST = y + 5*((2*x + 3*y) % 5);
                localparam int ROT = rho_offset(SOURCE);
                if (ROT == 0) begin : g_no_rotate
                    assign b[DEST] = theta[SOURCE];
                end else begin : g_rotate
                    assign b[DEST] = {
                        theta[SOURCE][63-ROT:0],
                        theta[SOURCE][63:64-ROT]
                    };
                end
            end
        end

        for (genvar y = 0; y < 5; y++) begin : g_chi_rows
            for (genvar x = 0; x < 5; x++) begin : g_chi_lanes
                localparam int LANE = x + 5*y;
                assign chi[LANE] = b[LANE] ^
                    ((~b[((x+1)%5) + 5*y]) & b[((x+2)%5) + 5*y]);
                if (LANE == 0) begin : g_iota
                    assign state_out[64*LANE +: 64] =
                        chi[LANE] ^ round_constant(round_index);
                end else begin : g_plain
                    assign state_out[64*LANE +: 64] = chi[LANE];
                end
            end
        end
    endgenerate
endmodule
