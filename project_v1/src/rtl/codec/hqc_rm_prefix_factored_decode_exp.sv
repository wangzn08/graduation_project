// Two centered pair transforms followed by a six-input bit map per output.
module hqc_rm_prefix_rom8 (
    input wire clk,enable,
    input wire [7:0] counts[0:7],
    output logic [15:0] coefficients[0:7]
);
    function automatic logic [15:0] pair_map(input bit subtract_mode,input int position);
        logic signed [2:0] value;
        for(int k=0;k<16;k++) begin
            value=3'(subtract_mode ? k%4-k/4 : k%4+k/4-3);
            pair_map[k]=value[position];
        end
    endfunction
    function automatic logic [63:0] output_map(input bit subtract_mode,input int position);
        logic signed [3:0] a,b,value;
        for(int k=0;k<64;k++) begin
            a=4'($signed(3'(k)));
            b=4'($signed(3'(k>>3)));
            value=subtract_mode ? a-b:a+b;
            output_map[k]=value[position];
        end
    endfunction
    for(genvar lane=0;lane<8;lane++) begin : g_lane
        wire [2:0] pair_sum[0:1],pair_diff[0:1];
        for(genvar pair_id=0;pair_id<2;pair_id++) begin : g_pair
            wire [3:0] address=counts[lane][4*pair_id +:4];
            assign pair_diff[pair_id][0]=address[0]^address[2];
            assign pair_sum[pair_id][0]=~pair_diff[pair_id][0];
            for(genvar j=1;j<3;j++) begin : g_bit
                localparam logic [15:0] SUM=pair_map(0,j), DIFF=pair_map(1,j);
                assign pair_sum[pair_id][j]=SUM[address];
                assign pair_diff[pair_id][j]=DIFF[address];
            end
        end
        wire [15:0] next;
        for(genvar k=0;k<4;k++) begin : g_output
            wire [5:0] address=k%2==0 ? {pair_sum[1],pair_sum[0]}:{pair_diff[1],pair_diff[0]};
            // Every transform coefficient has the same parity.
            assign next[4*k]=pair_diff[0][0]^pair_diff[1][0];
            for(genvar j=1;j<4;j++) begin : g_bit
                localparam logic [63:0] MAP=output_map(k>=2,j);
                assign next[4*k+j]=MAP[address];
            end
        end
        always_ff @(posedge clk) if(enable) coefficients[lane]<=next;
    end
endmodule
