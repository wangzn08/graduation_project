`timescale 1ns/1ps
module tb_keccak_lut6_equiv;
    logic [1599:0] state_in;
    logic [4:0] round_index;
    wire [1599:0] reference_out, fused_out, packed_out;
    logic permute;
    logic [63:0] absorb_data;
    logic [5:0] lut_input;
    wire lut_output;
    integer checked = 0;

    hqc_keccak_round #(.FUSED_CHI(0)) reference_dut (
        .state_in, .round_index, .state_out(reference_out), .permute, .absorb_data);
    hqc_keccak_round #(.FUSED_CHI(1)) fused_dut (
        .state_in, .round_index, .state_out(fused_out), .permute, .absorb_data);
    hqc_keccak_round #(.PACKED_UPDATE(1)) packed_dut (
        .state_in, .round_index, .state_out(packed_out), .permute, .absorb_data);
    LUT6 #(.INIT(64'h6666966996696666)) truth_dut (
        .I0(lut_input[0]), .I1(lut_input[1]), .I2(lut_input[2]),
        .I3(lut_input[3]), .I4(lut_input[4]), .I5(lut_input[5]), .O(lut_output));

    initial begin
        state_in = '0;
        round_index = '0;
        permute = 1;
        absorb_data = '0;
        for (int n = 0; n < 64; n++) begin
            lut_input = n;
            #2;
            if (lut_output !== ((lut_input[0]^lut_input[1]) ^
                (~(lut_input[2]^lut_input[3]) & (lut_input[4]^lut_input[5]))))
                $fatal(1, "LUT6 truth mismatch at %0d", n);
        end
        for (int test_id = 0; test_id < 110; test_id++) begin
            if (test_id == 0) state_in = '0;
            else if (test_id == 1) state_in = '1;
            else if (test_id < 10) begin
                state_in = '0;
                state_in[(test_id-2)*227 % 1600] = 1'b1;
            end else begin
                for (int word_id = 0; word_id < 50; word_id++)
                    state_in[word_id*32 +: 32] = $urandom;
            end
            for (int r = 0; r < 24; r++) begin
                permute = 1;
                round_index = r;
                #2;
                if (reference_out !== fused_out)
                    $fatal(1, "Keccak round mismatch test=%0d round=%0d", test_id, r);
                if (reference_out !== packed_out)
                    $fatal(1, "Packed round mismatch test=%0d round=%0d", test_id, r);
                permute = 0;
                absorb_data = {$urandom, $urandom};
                #2;
                for (int lane = 0; lane < 17; lane++)
                    if (packed_out[64*lane +:64] !== (state_in[64*lane +:64] ^ absorb_data))
                        $fatal(1, "Packed absorb mismatch test=%0d lane=%0d", test_id, lane);
                checked++;
            end
        end
        $display("KECCAK LUT6 EQUIVALENCE: PASSED (%0d rounds and absorbs, 64 truth rows)", checked);
        $finish;
    end
endmodule
