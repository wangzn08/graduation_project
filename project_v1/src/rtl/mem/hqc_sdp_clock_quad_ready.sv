// Four-bank related clocks; core-local readiness after reset pipes settle.
module hqc_sdp_clock (
    input wire clk,rst_n,
    output wire clk_fast,clk_quad,clk_snapshot,clk_return_lo,
    output wire rst_quad,rst_fast,
    output logic ready
);
    wire clk_fb_raw,clk_fb,fast_raw,quad_raw,snapshot_raw,return_lo_raw,locked;
    MMCME2_BASE #(
        .CLKIN1_PERIOD(8.0),.DIVCLK_DIVIDE(1),.CLKFBOUT_MULT_F(8.0),
        .CLKOUT0_DIVIDE_F(4.0),.CLKOUT0_PHASE(180.0),
        .CLKOUT0_DUTY_CYCLE(0.5),.CLKOUT1_DIVIDE(2),.CLKOUT1_PHASE(180.0),
        .CLKOUT2_DIVIDE(8),.CLKOUT2_PHASE(225.0),
        .CLKOUT3_DIVIDE(8),.CLKOUT3_PHASE(135.0),.STARTUP_WAIT("FALSE")
    ) u_mmcm (
        .CLKIN1(clk),.CLKFBIN(clk_fb),.CLKFBOUT(clk_fb_raw),
        .CLKOUT0(fast_raw),.CLKOUT1(quad_raw),.CLKOUT2(snapshot_raw),.CLKOUT3(return_lo_raw),
        .LOCKED(locked),.PWRDWN(1'b0),.RST(!rst_n)
    );
    BUFG u_fb(.I(clk_fb_raw),.O(clk_fb));
    BUFG u_fast(.I(fast_raw),.O(clk_fast));
    BUFG u_quad(.I(quad_raw),.O(clk_quad));
    BUFG u_snapshot(.I(snapshot_raw),.O(clk_snapshot));
    BUFG u_return_lo(.I(return_lo_raw),.O(clk_return_lo));
    wire release_n=rst_n && locked;
    (* ASYNC_REG="TRUE" *) logic [1:0] core_reset_q;
    logic [1:0] quad_reset_q,fast_reset_q;
    always_ff @(posedge clk or negedge release_n)
        if(!release_n) core_reset_q<='1;
        else core_reset_q<={core_reset_q[0],1'b0};
    always_ff @(posedge clk_quad or negedge release_n)
        if(!release_n) quad_reset_q<='1;
        else quad_reset_q<={quad_reset_q[0],core_reset_q[1]};
    always_ff @(posedge clk_fast or negedge release_n)
        if(!release_n) fast_reset_q<='1;
        else fast_reset_q<={fast_reset_q[0],core_reset_q[1]};
    assign rst_quad=quad_reset_q[1];
    assign rst_fast=fast_reset_q[1];
    // Both faster reset pipes drain within one core period. Two additional
    // core cycles avoid returning fast-domain status on a 1/8-period path.
    logic [1:0] settled_q;
    always_ff @(posedge clk or negedge release_n)
        if(!release_n) begin settled_q<='0; ready<=1'b0; end
        else if(core_reset_q[1]) begin settled_q<='0; ready<=1'b0; end
        else begin settled_q<={settled_q[0],1'b1}; ready<=settled_q[1]; end
`ifndef SYNTHESIS
    always @(posedge clk) if(ready && release_n)
        assert(!rst_fast && !rst_quad)
            else $fatal(1,"Core ready before related reset pipes drained");
`endif
endmodule
