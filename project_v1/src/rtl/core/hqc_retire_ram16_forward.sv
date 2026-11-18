// Experimental single read address with a registered two-phase calendar.
// clk_fast is related 2x clock; its falling edges coincide with core edges.
module hqc_retire_ram16 # (parameter int W=128)(
    input wire clk,clk_fast,rst_fast,
    input wire we,base_valid,retire_valid,retire_forward,
    input wire [3:0] wa,ra,
    input wire [W-1:0] contribution,
    output logic [W-1:0] retired
);
    logic retire_phase_q;
    always_ff @(negedge clk_fast or posedge rst_fast)
        if(rst_fast) retire_phase_q<=0;
        else retire_phase_q<=!retire_phase_q;
    wire [3:0] address=retire_phase_q ? ra:wa;
    wire [W-1:0] data;
    wire [W-1:0] wd=contribution^(data & {W{base_valid}});
    for(genvar bitpos=0;bitpos<W;bitpos++) begin : g_bit
        RAM32X1S #(.INIT(32'd0)) u_ram(
            .WCLK(clk),.WE(we),.D(wd[bitpos]),
            .A0(address[0]),.A1(address[1]),.A2(address[2]),.A3(address[3]),.A4(1'b0),
            .O(data[bitpos])
        );
    end
    logic [W-1:0] retired_raw_q;
    logic retired_valid_q;
    always_ff @(negedge clk_fast)
        if(retire_phase_q) begin
            retired_raw_q<=data;
            retired_valid_q<=retire_valid;
        end
    assign retired=(retired_raw_q & {W{retired_valid_q}}) ^
        (contribution & {W{retire_forward}});
endmodule
