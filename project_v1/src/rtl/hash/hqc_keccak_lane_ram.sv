// One-write/one-read common-clock RAM used by the lane-serial Keccak core.
// Vivado uses an explicit block-memory primitive; ModelSim gets matching
// one-cycle, read-first behavior without requiring the XPM simulation library.
module hqc_keccak_lane_ram (
    input  logic        clk,
    input  logic        we,
    input  logic [4:0]  waddr,
    input  logic [63:0] wdata,
    input  logic [4:0]  raddr,
    output logic [63:0] rdata
);
`ifdef HQC_VIVADO
    xpm_memory_tdpram #(
        .ADDR_WIDTH_A(5), .ADDR_WIDTH_B(5), .AUTO_SLEEP_TIME(0),
        .BYTE_WRITE_WIDTH_A(64), .BYTE_WRITE_WIDTH_B(64),
        .CLOCKING_MODE("common_clock"), .ECC_MODE("no_ecc"),
        .MEMORY_INIT_FILE("none"), .MEMORY_INIT_PARAM("0"),
        .MEMORY_OPTIMIZATION("true"), .MEMORY_PRIMITIVE("block"),
        .MEMORY_SIZE(2048), .READ_DATA_WIDTH_A(64), .READ_DATA_WIDTH_B(64),
        .READ_LATENCY_A(1), .READ_LATENCY_B(1), .READ_RESET_VALUE_A("0"),
        .READ_RESET_VALUE_B("0"), .USE_EMBEDDED_CONSTRAINT(0),
        .USE_MEM_INIT(0), .WAKEUP_TIME("disable_sleep"),
        .WRITE_DATA_WIDTH_A(64), .WRITE_DATA_WIDTH_B(64),
        .WRITE_MODE_A("read_first"), .WRITE_MODE_B("read_first")
    ) u_ram (
        .clka(clk), .ena(1'b1), .wea(we), .addra(waddr), .dina(wdata),
        .injectsbiterra(1'b0), .injectdbiterra(1'b0), .regcea(1'b1),
        .rsta(1'b0), .douta(), .sbiterra(), .dbiterra(),
        .clkb(clk), .enb(1'b1), .web(1'b0), .addrb(raddr), .dinb(64'd0),
        .injectsbiterrb(1'b0), .injectdbiterrb(1'b0), .regceb(1'b1),
        .rstb(1'b0), .doutb(rdata), .sbiterrb(), .dbiterrb(), .sleep(1'b0)
    );
`else
    (* ram_style = "block" *) logic [63:0] mem [0:31];
    always_ff @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        rdata <= mem[raddr];
    end
`endif
endmodule
