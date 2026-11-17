// Four-bit low/high contributions are pre-reduced in separate ROMs. Both
// sides of the falling-edge lookup are short: no run-time x^4 basis map.
module gf256_mul_rom_pair(input wire clk,input wire [7:0] a,b,output wire [7:0] p);
    (* rom_style="block" *) logic [7:0] low_table[0:4095],high_table[0:4095];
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
        low_table[address]=value;
        high_table[address]=times_x(times_x(times_x(times_x(value))));
    end
    always_ff @(negedge clk) begin
        low_q<=low_table[{a,b[3:0]}];
        high_q<=high_table[{a,b[7:4]}];
    end
    assign p=low_q^high_q;
endmodule
