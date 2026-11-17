// A sixteen-entry ring implements the public 1/2-beat feedback delay.
// Read at the falling edge, transform and write at the rising edge. Using
// every ring address prevents the short delay from degenerating into FFs.
module hqc_rm_sdf8_registered #(parameter int WIDTH=4,LOG_DELAY=1)(
    input wire clk,rst_n,enable,
    input wire signed [WIDTH-1:0] in_data[0:7],
    output logic signed [WIDTH:0] out_data[0:7],
    output logic out_enable
);
    localparam int DEPTH=1<<LOG_DELAY;
    localparam int WORD_W=8*(WIDTH+1);
    (* ram_style="block" *) logic [WORD_W-1:0] memory[0:15];
    logic [WORD_W-1:0] read_q,registered_q;
    wire [WORD_W-1:0] write_data;
    logic [LOG_DELAY:0] phase_q;
    logic [3:0] pointer_q;
    logic warm_q;
    wire upper=phase_q[LOG_DELAY];
    wire [3:0] read_address=pointer_q-4'(DEPTH-1);
    always_ff @(negedge clk) begin read_q<=memory[read_address]; registered_q<=read_q; end
    always_ff @(posedge clk) if(enable) memory[pointer_q]<=write_data;
    for(genvar lane=0;lane<8;lane++) begin : g_lane
        wire signed [WIDTH:0] old=registered_q[(WIDTH+1)*lane +:WIDTH+1];
        wire signed [WIDTH:0] incoming=in_data[lane];
        assign write_data[(WIDTH+1)*lane +:WIDTH+1]=upper ? old-incoming:incoming;
        always_ff @(posedge clk) if(enable) out_data[lane]<=upper ? old+incoming:old;
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin phase_q<=0; pointer_q<=0; warm_q<=0; out_enable<=0; end
        else begin
            out_enable<=0;
            if(enable) begin
                phase_q<=phase_q+1'b1; pointer_q<=pointer_q+1'b1;
                if(upper) warm_q<=1;
                out_enable<=warm_q || upper;
            end
        end
    end
endmodule
