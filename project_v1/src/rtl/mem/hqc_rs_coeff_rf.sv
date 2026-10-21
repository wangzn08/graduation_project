// Two coefficient-parity banks: synchronous row read and independent byte writes.
module hqc_rs_coeff_rf (
    input logic clk,
    input logic rst_n,
    input logic [1:0] re,
    input wire [2:0] raddr [0:1],
    output wire [127:0] rdata [0:1],
    output logic [1:0] rvalid,
    input wire [15:0] we [0:1],
    input wire [2:0] waddr [0:1],
    input wire [127:0] wdata [0:1]
);
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) rvalid <= '0;
        else rvalid <= re;

    for (genvar bank = 0; bank < 2; bank++) begin : g_bank
`ifdef HQC_VIVADO
        xpm_memory_sdpram #(
            .ADDR_WIDTH_A(3), .ADDR_WIDTH_B(3),
            .BYTE_WRITE_WIDTH_A(8), .WRITE_DATA_WIDTH_A(128),
            .READ_DATA_WIDTH_B(128), .MEMORY_SIZE(1024),
            .CLOCKING_MODE("common_clock"), .MEMORY_PRIMITIVE("block"),
            .READ_LATENCY_B(1), .WRITE_MODE_B("read_first"),
            .ECC_MODE("no_ecc"), .MEMORY_INIT_FILE("none"),
            .MEMORY_INIT_PARAM("0"), .USE_MEM_INIT(0),
            .SIM_ASSERT_CHK(1), .WAKEUP_TIME("disable_sleep")
        ) u_ram (
            .clka(clk), .clkb(clk), .ena(|we[bank]), .enb(re[bank]),
            .addra(waddr[bank]), .addrb(raddr[bank]),
            .dina(wdata[bank]), .wea(we[bank]), .doutb(rdata[bank]),
            .rstb(1'b0), .regceb(1'b1), .sleep(1'b0),
            .injectdbiterra(1'b0), .injectsbiterra(1'b0),
            .dbiterrb(), .sbiterrb()
        );
`else
        (* ram_style = "block" *) logic [127:0] rows [0:7];
        logic [127:0] read_q;
        assign rdata[bank] = read_q;
        always_ff @(posedge clk) begin
            if (re[bank]) read_q <= rows[raddr[bank]];
            for (int byte_id = 0; byte_id < 16; byte_id++)
                if (we[bank][byte_id])
                    rows[waddr[bank]][8*byte_id +: 8] <= wdata[bank][8*byte_id +: 8];
        end
`endif
    end
endmodule
