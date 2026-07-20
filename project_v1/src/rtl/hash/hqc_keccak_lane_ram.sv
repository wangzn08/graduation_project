// One-write/one-read common-clock lane RAM. The behavioral template is used in
// both simulation and synthesis because Vivado's XPM TDPRAM wrapper adds a
// large address/output network for this shallow 25x64 memory in the full KEM.
module hqc_keccak_lane_ram (
    input  logic        clk,
    input  logic        we,
    input  logic [4:0]  waddr,
    input  logic [63:0] wdata,
    input  logic [4:0]  raddr,
    output logic [63:0] rdata
);
    (* ram_style = "block" *) logic [63:0] mem [0:31];
    always_ff @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        rdata <= mem[raddr];
    end
endmodule
