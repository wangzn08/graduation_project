// Four-bit low/high contributions are pre-reduced in separate ROMs. Both
// sides of the falling-edge lookup are short: no run-time x^4 basis map.
module gf256_mul_rom_pair #(
`ifdef HQC_GF_SHARED_NIBBLE
    parameter bit SHARED_NIBBLE=1,
`else
    parameter bit SHARED_NIBBLE=0,
`endif
`ifdef HQC_GF_SPLIT_MSB
    parameter bit SPLIT_MSB=1
`else
    parameter bit SPLIT_MSB=0
`endif
)(input wire clk,input wire [7:0] a,b,output wire [7:0] p);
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
    function automatic [7:0] high_mask(input int row);
        logic [7:0] basis;
        for (int col=0; col<8; col++) begin
            basis=times_x(times_x(times_x(times_x(8'b1<<col))));
            high_mask[col]=basis[row];
        end
    endfunction
    function automatic [7:0] correction_mask(input int row);
        logic [7:0] basis;
        basis=8'h80;
        for (int col=0; col<8; col++) begin
            correction_mask[col]=basis[row];
            basis=times_x(basis);
        end
    endfunction
    if (SPLIT_MSB) begin : g_small_tdp
        (* rom_style="block" *) logic [7:0] table7[0:2047];
        logic [7:0] correction_q;
        initial for (int address=0; address<2048; address++) begin
            logic [7:0] value,x;
            value=0; x=8'(address/16);
            for (int col=0; col<4; col++) begin
                if ((address>>col)&1) value^=x;
                x=times_x(x);
            end
            table7[address]=value;
        end
        always_ff @(negedge clk) begin
            low_q<=table7[{a[6:0],b[3:0]}];
            high_q<=table7[{a[6:0],b[7:4]}];
        end
        for (genvar row=0; row<8; row++) begin : g_correction
            localparam logic [7:0] HIGH=high_mask(row);
            localparam logic [7:0] CORRECTION=correction_mask(row);
            always_ff @(negedge clk)
                correction_q[row]<=a[7] && ^(b & CORRECTION);
            assign p[row]=^{low_q[row],high_q & HIGH,correction_q[row]};
        end
    end else if (SHARED_NIBBLE) begin : g_tdp
        always_ff @(negedge clk) low_q<=low_table[{a,b[3:0]}];
        always_ff @(negedge clk) high_q<=low_table[{a,b[7:4]}];
        // Each row is one parity (at most four high bits plus one low bit).
        for (genvar row=0; row<8; row++) begin : g_fuse
            localparam logic [7:0] MASK=high_mask(row);
            assign p[row]=^{low_q[row],high_q & MASK};
        end
    end else begin : g_pair
        always_ff @(negedge clk) begin
            low_q<=low_table[{a,b[3:0]}];
            high_q<=high_table[{a,b[7:4]}];
        end
        assign p=low_q^high_q;
    end
endmodule
