// Related clocks: 4x first edge +1.25 ns, 1x return phase +6.75 ns.
module hqc_funnel_clock(input wire clk,rst_n,output wire clk_quad,clk_return,rst_quad,output logic ready);
    wire feedback_raw,feedback,quad_raw,return_raw,locked;
    MMCME2_BASE #(
        .CLKIN1_PERIOD(8.0),.DIVCLK_DIVIDE(1),.CLKFBOUT_MULT_F(8.0),
        .CLKOUT0_DIVIDE_F(2.0),.CLKOUT0_PHASE(225.0),
        .CLKOUT1_DIVIDE(8),.CLKOUT1_PHASE(303.75)
    ) u_mmcm(.CLKIN1(clk),.CLKFBIN(feedback),.CLKFBOUT(feedback_raw),
        .CLKOUT0(quad_raw),.CLKOUT1(return_raw),.LOCKED(locked),.RST(!rst_n),.PWRDWN(1'b0));
    BUFG u_fb(.I(feedback_raw),.O(feedback));
    BUFG u_quad(.I(quad_raw),.O(clk_quad));
    BUFG u_return(.I(return_raw),.O(clk_return));
    wire release_n=rst_n && locked;
    (* ASYNC_REG="TRUE" *) logic [1:0] core_reset_q;
    logic [1:0] quad_reset_q,settled_q;
    always_ff @(posedge clk or negedge release_n)
        if(!release_n) core_reset_q<='1;
        else core_reset_q<={core_reset_q[0],1'b0};
    always_ff @(posedge clk_quad or negedge release_n)
        if(!release_n) quad_reset_q<='1;
        else quad_reset_q<={quad_reset_q[0],core_reset_q[1]};
    assign rst_quad=quad_reset_q[1];
    always_ff @(posedge clk or negedge release_n)
        if(!release_n) begin settled_q<=0; ready<=0; end
        else if(core_reset_q[1]) begin settled_q<=0; ready<=0; end
        else begin settled_q<={settled_q[0],1'b1}; ready<=settled_q[1]; end
endmodule
