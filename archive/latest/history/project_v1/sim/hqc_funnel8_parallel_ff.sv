// Matched three-core-cycle interface, eight independent physical funnels.
module hqc_funnel8_parallel(
    input wire clk,rst,
    input wire [7:0] in_valid,
    input wire [127:0] in_low[0:7],in_high[0:7],
    input wire [6:0] in_shift[0:7],
    input wire [7:0] in_addr[0:7],
    output logic [7:0] out_valid,
    output logic [127:0] out_data[0:7],
    output logic [7:0] out_addr[0:7]
);
    (* shreg_extract="no" *) logic [127:0] low_q[0:7],high_q[0:7],product_q[0:7],delayed_q[0:7];
    logic [6:0] shift_q[0:7];
    logic [7:0] valid_q[0:2],addr_q[0:2][0:7];
    function automatic [127:0] funnel(input [127:0] lo,hi,input [6:0] amount);
        logic [255:0] joined;
        joined={hi,lo};
        return 128'(joined>>amount);
    endfunction
    always_ff @(posedge clk) begin
        valid_q[0]<=rst ? 8'd0:in_valid;
        valid_q[1]<=rst ? 8'd0:valid_q[0];
        valid_q[2]<=rst ? 8'd0:valid_q[1];
        for(integer b=0;b<8;b=b+1) begin
            low_q[b]<=in_low[b]; high_q[b]<=in_high[b]; shift_q[b]<=in_shift[b];
            product_q[b]<=funnel(low_q[b],high_q[b],shift_q[b]);
            delayed_q[b]<=product_q[b];
            addr_q[0][b]<=in_addr[b]; addr_q[1][b]<=addr_q[0][b]; addr_q[2][b]<=addr_q[1][b];
        end
    end
    always_ff @(negedge clk) begin
        out_valid<=rst ? 8'd0:valid_q[2];
        for(integer b=0;b<8;b=b+1) begin out_data[b]<=delayed_q[b]; out_addr[b]<=addr_q[2][b]; end
    end
endmodule
