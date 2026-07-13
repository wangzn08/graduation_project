// -----------------------------------------------------------------------------
// gf256_mul : combinational GF(2^8) multiply, field poly 0x11D (x^8+x^4+x^3+x^2+1)
// = HQC PARAM_GF_POLY. Carryless multiply (8x8 -> 15 bit) then reduce. The field
// product is mathematically unique, so this matches the C gf_mul exactly.
// -----------------------------------------------------------------------------
module gf256_mul (
    input  logic [7:0] a,
    input  logic [7:0] b,
    output logic [7:0] p
);
    logic [14:0] m;
    always_comb begin
        m = '0;
        for (int i = 0; i < 8; i++)
            if (b[i]) m ^= (15'(a) << i);                 // partial products
        for (int i = 14; i >= 8; i--)
            if (m[i]) m ^= (15'h11D << (i - 8));          // reduce mod 0x11D
        p = m[7:0];
    end
endmodule
