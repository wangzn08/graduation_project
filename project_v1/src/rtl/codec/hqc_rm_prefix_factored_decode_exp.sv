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
    function automatic logic [63:0] output_map(input bit subtract_mode,input int position,input bit flip_lsb);
        logic signed [3:0] a,b,value;
        for(int k=0;k<64;k++) begin
            a=4'($signed(3'(k^int'(flip_lsb))));
            b=4'($signed(3'((k>>3)^int'(flip_lsb))));
            value=subtract_mode ? a-b:a+b;
            output_map[k]=value[position];
        end
    endfunction
`ifdef HQC_DECODE_PREFIX_PACKED
    function automatic logic [15:0] short_map(input bit subtract_mode,input bit flip_lsb);
        logic [63:0] wide_map;
        wide_map=output_map(subtract_mode,1,flip_lsb);
        for(int k=0;k<16;k++) short_map[k]=wide_map[((k&12)<<1)|(k&3)];
    endfunction
`endif
    for(genvar lane=0;lane<8;lane++) begin : g_lane
        wire [2:0] pair_sum[0:1],pair_diff[0:1];
        for(genvar pair_id=0;pair_id<2;pair_id++) begin : g_pair
            wire [3:0] address=counts[lane][4*pair_id +:4];
            assign pair_diff[pair_id][0]=address[0]^address[2];
`ifdef HQC_DECODE_PREFIX_PACKED
            // The sum LUT maps absorb the inverted parity on both inputs.
            assign pair_sum[pair_id][0]=pair_diff[pair_id][0];
`else
            assign pair_sum[pair_id][0]=~pair_diff[pair_id][0];
`endif
            for(genvar j=1;j<3;j++) begin : g_bit
                localparam logic [15:0] SUM=pair_map(0,j), DIFF=pair_map(1,j);
`ifdef HQC_DECODE_PREFIX_PACKED
                hqc_rm_decode_dual4 #(.FIRST(SUM),.SECOND(DIFF)) u_pair(
                    .address,.first(pair_sum[pair_id][j]),.second(pair_diff[pair_id][j]));
`else
                assign pair_sum[pair_id][j]=SUM[address];
                assign pair_diff[pair_id][j]=DIFF[address];
`endif
            end
        end
        wire [15:0] next;
`ifdef HQC_DECODE_PREFIX_PACKED
        for(genvar family=0;family<2;family++) begin : g_second
            wire [3:0] address=family==0 ? {pair_sum[1][1:0],pair_sum[0][1:0]} :
                {pair_diff[1][1:0],pair_diff[0][1:0]};
            hqc_rm_decode_dual4 #(
                .FIRST(short_map(0,family==0)),.SECOND(short_map(1,family==0))
            ) u_low(.address,.first(next[4*family+1]),.second(next[4*(family+2)+1]));
        end
`endif
        for(genvar k=0;k<4;k++) begin : g_output
            wire [5:0] address=k%2==0 ? {pair_sum[1],pair_sum[0]}:{pair_diff[1],pair_diff[0]};
            // Every transform coefficient has the same parity.
            assign next[4*k]=pair_diff[0][0]^pair_diff[1][0];
            for(genvar j=
`ifdef HQC_DECODE_PREFIX_PACKED
                2
`else
                1
`endif
                ;j<4;j++) begin : g_bit
`ifdef HQC_DECODE_PREFIX_PACKED
                localparam logic [63:0] MAP=output_map(k>=2,j,k%2==0);
                LUT6 #(.INIT(MAP)) u_bit(.I0(address[0]),.I1(address[1]),.I2(address[2]),
                    .I3(address[3]),.I4(address[4]),.I5(address[5]),.O(next[4*k+j]));
`else
                localparam logic [63:0] MAP=output_map(k>=2,j,0);
                assign next[4*k+j]=MAP[address];
`endif
            end
        end
        always_ff @(posedge clk) if(enable) coefficients[lane]<=next;
    end
endmodule

`ifdef HQC_DECODE_PREFIX_PACKED
module hqc_rm_decode_dual4 #(
    parameter logic [15:0] FIRST='0,SECOND='0
) (
    input wire [3:0] address,
    output wire first,second
);
    LUT6_2 #(.INIT({{2{SECOND}},{2{FIRST}}})) u_dual(
        .I0(address[0]),.I1(address[1]),.I2(address[2]),.I3(address[3]),
        .I4(1'b0),.I5(1'b1),.O5(first),.O6(second)
    );
endmodule
`endif
