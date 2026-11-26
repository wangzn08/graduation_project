// Direct reduced bilinear map for positive-edge decoder consumers.
module gf256_mul_rom_pair (
    input wire clk,
    input wire [7:0] a, b,
    output wire [7:0] p
);
    function automatic logic [7:0] coefficient_mask(input int output_bit, a_bit);
        logic [7:0] power, mask;
        power=8'h01;
        mask='0;
        for (int k=0; k<a_bit; k++)
            power={power[6:0],1'b0} ^ (power[7] ? 8'h1d : 8'h00);
        for (int j=0; j<8; j++) begin
            mask[j]=power[output_bit];
            power={power[6:0],1'b0} ^ (power[7] ? 8'h1d : 8'h00);
        end
        return mask;
    endfunction
    for (genvar bit_id=0; bit_id<8; bit_id++) begin : g_bit
        wire [7:0] terms;
        for (genvar i=0; i<8; i++) begin : g_term
            localparam logic [7:0] MASK=coefficient_mask(bit_id,i);
            assign terms[i]=a[i] & ^(b & MASK);
        end
`ifdef HQC_DECODE_GF_FULL_CYCLE
        assign p[bit_id]=^terms;
`else
        logic low_q, high_q;
        always_ff @(negedge clk) begin
            low_q<=^terms[3:0];
            high_q<=^terms[7:4];
        end
        assign p[bit_id]=low_q ^ high_q;
`endif
    end
endmodule
