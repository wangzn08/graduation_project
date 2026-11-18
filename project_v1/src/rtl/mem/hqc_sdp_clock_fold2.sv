// Artix-7 clock source for the 125 MHz core / 250 MHz memory experiment.
// Core logic stays on clk. Only the bank service runs on the MMCM output.
module hqc_sdp_clock (
    input  wire clk,
    input  wire rst_n,
    output wire clk_fast,
    output wire rst_fast,
    output wire clk_funnel,clk_funnel_return,rst_funnel,
    output logic ready
);
    wire clk_fb_raw, clk_fb, fast_raw, funnel_raw,return_raw,locked;
    MMCME2_BASE #(
        .CLKIN1_PERIOD(8.0), .DIVCLK_DIVIDE(1), .CLKFBOUT_MULT_F(8.0),
        .CLKOUT0_DIVIDE_F(4.0), .CLKOUT0_PHASE(180.0),
        .CLKOUT0_DUTY_CYCLE(0.5), .CLKOUT1_DIVIDE(2),.CLKOUT1_PHASE(270.0),
        .CLKOUT2_DIVIDE(8),.CLKOUT2_PHASE(45.0), .STARTUP_WAIT("FALSE")
    ) u_mmcm (
        .CLKIN1(clk), .CLKFBIN(clk_fb), .CLKFBOUT(clk_fb_raw),
        .CLKOUT0(fast_raw),.CLKOUT1(funnel_raw),.CLKOUT2(return_raw), .LOCKED(locked), .PWRDWN(1'b0), .RST(!rst_n)
    );
    BUFG u_fb (.I(clk_fb_raw), .O(clk_fb));
    BUFG u_fast (.I(fast_raw), .O(clk_fast));

    BUFG u_funnel(.I(funnel_raw),.O(clk_funnel));
    BUFG u_funnel_return(.I(return_raw),.O(clk_funnel_return));
    wire release_n = rst_n && locked;
    (* ASYNC_REG = "TRUE" *) logic [1:0] core_reset_q;
    logic [1:0] fast_reset_q;

    always_ff @(posedge clk or negedge release_n)
        if (!release_n) core_reset_q <= '1;
        else core_reset_q <= {core_reset_q[0], 1'b0};

    // Timed related-clock transfer. A core release is sampled at +2 ns
    // and then +6 ns, so the first active fast edge is phase 0 at +2 ns.
    always_ff @(posedge clk_fast or negedge release_n)
        if (!release_n) fast_reset_q <= '1;
        else fast_reset_q <= {fast_reset_q[0], core_reset_q[1]};

    logic [1:0] funnel_reset_q;
    always_ff @(posedge clk_funnel or negedge release_n)
        if(!release_n) funnel_reset_q<='1;
        else funnel_reset_q<={funnel_reset_q[0],core_reset_q[1]};
    assign rst_funnel=funnel_reset_q[1];
    assign rst_fast = fast_reset_q[1];
    always_ff @(posedge clk or negedge release_n)
        if (!release_n) ready <= 1'b0;
        else ready <= !rst_fast;
endmodule
