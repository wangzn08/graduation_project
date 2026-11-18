// Eight logical funnels, two physical pipelines and four fixed time slots.
// An input sampled on core edge k is consumed on core edge k+3.
module hqc_funnel8_fold2(
    input wire clk,clk_quad,clk_return,rst,rst_quad,
    input wire [7:0] in_valid,
    input wire [127:0] in_low[0:7],in_high[0:7],
    input wire [6:0] in_shift[0:7],
    input wire [7:0] in_addr[0:7],
    output logic [7:0] out_valid,
    output logic [127:0] out_data[0:7],
    output logic [7:0] out_addr[0:7]
);
    logic [127:0] low_q[0:7],high_q[0:7];
    logic [6:0] shift_q[0:7];
    logic [7:0] valid_q[0:2],addr_q[0:2][0:7];
    logic [1:0] phase_q;
    logic [127:0] cache_q[0:7],return_q[0:7];
    always_ff @(posedge clk) begin
        valid_q[0]<=rst ? 8'd0:in_valid;
        valid_q[1]<=rst ? 8'd0:valid_q[0];
        valid_q[2]<=rst ? 8'd0:valid_q[1];
        for(integer b=0;b<8;b=b+1) begin
            low_q[b]<=in_low[b]; high_q[b]<=in_high[b]; shift_q[b]<=in_shift[b];
            addr_q[0][b]<=in_addr[b]; addr_q[1][b]<=addr_q[0][b];
            addr_q[2][b]<=addr_q[1][b];
        end
    end
    always_ff @(posedge clk_quad)
        if(rst_quad) phase_q<=2'd2;
        else phase_q<=phase_q+2'd1;
    for(genvar f=0;f<2;f=f+1) begin : g_funnel
        localparam bit HALF=f!=0;
        wire [2:0] selected={HALF,phase_q};
        logic [255:0] joined_q;
        logic [6:0] fine_q;
        logic [143:0] coarse_q;
        logic [3:0] coarse_fine_q;
        logic [131:0] middle_q;
        logic [1:0] middle_fine_q;
        logic [1:0] tag_s_q,tag_c_q,tag_m_q;
        logic [2:0] pipeline_q;
        logic [143:0] coarse;
        logic [131:0] middle;
        logic [127:0] result;
        always_comb begin
            case(fine_q[6:4])
                0: coarse=joined_q[0+:144];
                1: coarse=joined_q[16+:144];
                2: coarse=joined_q[32+:144];
                3: coarse=joined_q[48+:144];
                4: coarse=joined_q[64+:144];
                5: coarse=joined_q[80+:144];
                6: coarse=joined_q[96+:144];
                7: coarse=joined_q[112+:144];
            endcase
            case(coarse_fine_q[3:2])
                0: middle=coarse_q[0+:132];
                1: middle=coarse_q[4+:132];
                2: middle=coarse_q[8+:132];
                3: middle=coarse_q[12+:132];
            endcase
            case(middle_fine_q)
                0: result=middle_q[0+:128];
                1: result=middle_q[1+:128];
                2: result=middle_q[2+:128];
                3: result=middle_q[3+:128];
            endcase
        end
        always_ff @(posedge clk_quad) begin
            pipeline_q<=rst_quad ? 3'd0:{pipeline_q[1:0],1'b1};
            joined_q<={high_q[selected],low_q[selected]};
            fine_q<=shift_q[selected]; tag_s_q<=phase_q;
            coarse_q<=coarse; coarse_fine_q<=fine_q[3:0]; tag_c_q<=tag_s_q;
            middle_q<=middle; middle_fine_q<=coarse_fine_q[1:0]; tag_m_q<=tag_c_q;
            if(pipeline_q[2]) cache_q[{HALF,tag_m_q}]<=result;
        end
    end
    // 6.75 ns return phase follows the last cache update at 5.25 ns
    // in the next core period, preceding the next first update by 0.5 ns.
    always_ff @(posedge clk_return)
        for(integer b=0;b<8;b=b+1) return_q[b]<=cache_q[b];
    always_ff @(negedge clk) begin
        out_valid<=rst ? 8'd0:valid_q[2];
        for(integer b=0;b<8;b=b+1) begin
            out_data[b]<=return_q[b]; out_addr[b]<=addr_q[2][b];
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(!rst && !rst_quad)
        assert(phase_q==0) else $fatal(1,"Folded funnel phase misalignment");
`endif
endmodule
