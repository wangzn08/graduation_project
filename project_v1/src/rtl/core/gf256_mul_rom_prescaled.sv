// Two 8x4 field lookups share one TDP ROM. The falling-edge access preserves
// positive-edge producer/consumer latency; both physical half-cycle paths
// must pass STA. This is not an unconstrained multi-cycle arithmetic unit.
module gf256_mul_rom_prescaled(input wire clk,input wire [7:0] a,b,output wire [7:0] p);
    (* rom_style="block" *) logic [7:0] table_q[0:4095];
    logic [7:0] low_q,high_q;
    function automatic [7:0] times_x(input logic [7:0] value);
        return {value[6:0],1'b0}^(8'h1d & {8{value[7]}});
    endfunction
    initial for(int address=0;address<4096;address++) begin
        logic [7:0] value,x;
        value=0; x=8'(address/16);
        for(int bitpos=0;bitpos<4;bitpos++) begin
            if((address>>bitpos)&1) value^=x;
            x=times_x(x);
        end
        table_q[address]=value;
    end
    always_ff @(negedge clk) begin
        low_q<=table_q[{a,b[3:0]}];
        high_q<=table_q[{times_x(times_x(times_x(times_x(a)))),b[7:4]}];
    end
    assign p=low_q^high_q;
endmodule
