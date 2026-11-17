// Eight-sample/clock exact RM pipeline. Four SDF stages have fixed delays
// 8/4/2/1 beats; the last three stages operate within each eight-point beat.
module hqc_rm_sdf8_small #(parameter int WIDTH=3, LOG_DELAY=3)(
    input wire clk,rst_n,enable,
    input wire signed [WIDTH-1:0] in_data[0:7],
    output logic signed [WIDTH:0] out_data[0:7],
    output logic out_enable
);
    localparam int DEPTH=1<<LOG_DELAY;
    logic [LOG_DELAY:0] phase_q;
    logic warm_q;
    wire upper=phase_q[LOG_DELAY];
    wire [LOG_DELAY:0] address=phase_q & (DEPTH-1);
    for(genvar lane=0;lane<8;lane++) begin : g_lane
        (* ram_style="distributed" *) logic signed [WIDTH:0] delay_line[0:DEPTH-1];
        wire signed [WIDTH:0] old=delay_line[address];
        wire signed [WIDTH:0] incoming=in_data[lane];
        always_ff @(posedge clk) if(enable) begin
            delay_line[address]<=upper ? old-incoming:incoming;
            out_data[lane]<=upper ? old+incoming:old;
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin phase_q<=0; warm_q<=0; out_enable<=0; end
        else begin
            out_enable<=0;
            if(enable) begin
                phase_q<=phase_q+1'b1;
                if(upper) warm_q<=1;
                out_enable<=warm_q || upper;
            end
        end
    end
endmodule
