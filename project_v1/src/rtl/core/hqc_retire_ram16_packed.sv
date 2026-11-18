// Explicit 2-bit RAM32M slices: two copies of each 4-bit group provide the
// RMW (write-address) and retirement reads, without another clock domain.
module hqc_retire_ram16_packed #(parameter int W=128)(
    input wire clk,we,base_valid,retire_valid,
    input wire [3:0] wa,ra,
    input wire [W-1:0] contribution,
    output wire [W-1:0] retired
);
    wire [W-1:0] old_data,retire_data;
    wire [W-1:0] wd=contribution^(old_data & {W{base_valid}});
    for(genvar k=0;k<W/4;k++) begin : g_group
        RAM32M u_ram(
            .WCLK(clk),.WE(we),
            .ADDRA({1'b0,ra}),.ADDRB({1'b0,wa}),
            .ADDRC({1'b0,ra}),.ADDRD({1'b0,wa}),
            .DIA(wd[4*k+:2]),.DIB(wd[4*k+:2]),
            .DIC(wd[4*k+2+:2]),.DID(wd[4*k+2+:2]),
            .DOA(retire_data[4*k+:2]),.DOB(old_data[4*k+:2]),
            .DOC(retire_data[4*k+2+:2]),.DOD(old_data[4*k+2+:2])
        );
    end
    assign retired=retire_data & {W{retire_valid}};
    initial if(W%4) $error("Packed retirement width must be a multiple of four");
endmodule
