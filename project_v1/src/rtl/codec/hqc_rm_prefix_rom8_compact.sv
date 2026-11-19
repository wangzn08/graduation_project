// Exact four-point centered transform of four population counts in 0..3.
// Two lanes share the two read ports of each 256x16 constant ROM.
module hqc_rm_prefix_rom8 #(
    parameter int LANES=8
) (
    input wire clk,enable,
    input wire [7:0] counts[0:LANES-1],
    output wire [15:0] coefficients[0:LANES-1]
);
    for(genvar pair_id=0;pair_id<LANES/2;pair_id++) begin : g_pair
        (* rom_style="distributed" *) logic [15:0] table_q[0:255];
        logic [15:0] first_q,second_q;
        initial for(int address=0;address<256;address++) begin
            int a,b,c,d;
            a=address%4; b=(address/4)%4; c=(address/16)%4; d=address/64;
            table_q[address]={4'(a-b-c+d),4'(a+b-c-d),4'(a+c-b-d),4'(a+b+c+d-6)};
        end
        always_ff @(posedge clk) if(enable) begin
            first_q<=table_q[counts[2*pair_id]];
            second_q<=table_q[counts[2*pair_id+1]];
        end
        assign coefficients[2*pair_id]=first_q;
        assign coefficients[2*pair_id+1]=second_q;
    end
endmodule
