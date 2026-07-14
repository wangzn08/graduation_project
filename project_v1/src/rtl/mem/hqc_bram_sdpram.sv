// Parameterized common-clock simple-dual-port RAM. Vivado receives an XPM so
// deep memories use BRAM cascade resources instead of wide LUT address muxes.
module hqc_bram_sdpram #(
    parameter int DEPTH = 2048,
    parameter int AW    = $clog2(DEPTH),
    parameter int W     = 64
) (
    input  logic          clk,
    input  logic          we,
    input  logic [AW-1:0] waddr,
    input  logic [W-1:0]  wdata,
    input  logic [AW-1:0] raddr,
    output logic [W-1:0]  rdata
);
`ifdef HQC_VIVADO
    xpm_memory_sdpram #(
        .ADDR_WIDTH_A(AW), .ADDR_WIDTH_B(AW), .AUTO_SLEEP_TIME(0),
        .BYTE_WRITE_WIDTH_A(W), .CLOCKING_MODE("common_clock"),
        .ECC_MODE("no_ecc"), .MEMORY_INIT_FILE("none"),
        .MEMORY_INIT_PARAM("0"), .MEMORY_OPTIMIZATION("true"),
        .MEMORY_PRIMITIVE("block"), .MEMORY_SIZE(DEPTH*W),
        .MESSAGE_CONTROL(0), .READ_DATA_WIDTH_B(W), .READ_LATENCY_B(1),
        .READ_RESET_VALUE_B("0"), .RST_MODE_A("SYNC"), .RST_MODE_B("SYNC"),
        .SIM_ASSERT_CHK(0), .USE_EMBEDDED_CONSTRAINT(0), .USE_MEM_INIT(0),
        .WAKEUP_TIME("disable_sleep"), .WRITE_DATA_WIDTH_A(W),
        .WRITE_MODE_B("read_first")
    ) u_ram (
        .clka(clk), .ena(1'b1), .wea(we), .addra(waddr), .dina(wdata),
        .injectsbiterra(1'b0), .injectdbiterra(1'b0),
        .clkb(clk), .enb(1'b1), .addrb(raddr), .regceb(1'b1), .rstb(1'b0),
        .doutb(rdata), .sbiterrb(), .dbiterrb(), .sleep(1'b0)
    );
`else
    (* ram_style = "block" *) logic [W-1:0] mem [0:DEPTH-1];
    always_ff @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        rdata <= mem[raddr];
    end
`endif
endmodule
