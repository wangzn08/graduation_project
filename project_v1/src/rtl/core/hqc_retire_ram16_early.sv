// One physical read port. The next retirement address is known before the
// core edge; RMW addresses are staged at the opposite half-cycle.
module hqc_retire_ram16_early #(parameter int W=128)(
    input wire clk,clk_fast,rst_fast,
    input wire we,base_valid,retire_valid,
    input wire [3:0] wa,ra_early,
    input wire [W-1:0] contribution,
    output wire [W-1:0] retired
);
    logic retire_phase_q,retired_valid_q;
    logic [3:0] address_q;
    logic [W-1:0] retired_raw_q;
    wire [W-1:0] data;
    wire [W-1:0] wd=contribution^(data & {W{base_valid}});
    // Falling 2x edges align with alternating core rising/falling edges.
    // Reset release must make the first active edge a core rising edge.
    always_ff @(negedge clk_fast or posedge rst_fast)
        if(rst_fast) begin retire_phase_q<=0;retired_valid_q<=0;end
        else begin
            retire_phase_q<=!retire_phase_q;
            if(retire_phase_q) retired_valid_q<=retire_valid;
        end
    always_ff @(negedge clk_fast) if(!rst_fast) begin
        if(retire_phase_q) begin
            address_q<=wa;
            retired_raw_q<=data;
        end else address_q<=ra_early;
    end
    for(genvar k=0;k<W;k++) begin : g_bit
        RAM32X1S #(.INIT(32'd0)) u_ram(
            .WCLK(clk),.WE(we),.D(wd[k]),
            .A0(address_q[0]),.A1(address_q[1]),
            .A2(address_q[2]),.A3(address_q[3]),.A4(1'b0),.O(data[k])
        );
    end
    assign retired=retired_raw_q & {W{retired_valid_q}};
`ifndef SYNTHESIS
    always @(posedge clk) if(!rst_fast && we)
        assert(address_q===wa) else $fatal(1,"early RAM write address was not staged");
`endif
endmodule
