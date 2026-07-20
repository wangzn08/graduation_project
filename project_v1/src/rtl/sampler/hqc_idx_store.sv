// Three logical 75x15 sparse-index banks packed into one synchronous RAM.
// Bank bases are compile-time powers of two, so no multiplier or address
// crossbar is inferred. The unused fourth bank and addresses 75..127 provide
// the depth required for a clean block-RAM template.
module hqc_idx_store (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        we,
    input  logic [2:0]  wbank,
    input  logic [6:0]  waddr,
    input  logic [14:0] wdata,
    input  logic        re,
    input  logic [2:0]  rbank,
    input  logic [6:0]  raddr,
    output logic [14:0] rdata,
    output logic        rvalid
);
    logic [8:0] wa, ra;
    assign wa = {wbank[1:0], waddr};
    assign ra = {rbank[1:0], raddr};

    (* ram_style = "block" *) logic [14:0] mem [0:511];
    always_ff @(posedge clk) begin
        if (we) mem[wa] <= wdata;
        if (re) rdata <= mem[ra];
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) rvalid <= 1'b0;
        else        rvalid <= re;
    end
endmodule
