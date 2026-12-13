// Resource-only, identical-interface comparison of inferred and explicit RAM.
module hqc_retire_ram_area #(parameter bit PACKED=0)(
    input wire clk,we,base_valid,retire_valid,
    input wire [3:0] wa,ra,
    input wire [127:0] contribution,
    output wire [127:0] retired
);
    if(PACKED) begin
        hqc_retire_ram16_packed u_ram(.*);
    end else begin
        (* ram_style="distributed" *) logic [127:0] mem[0:15];
        always_ff @(posedge clk) if(we)
            mem[wa]<=contribution^(mem[wa] & {128{base_valid}});
        assign retired=mem[ra] & {128{retire_valid}};
    end
endmodule
