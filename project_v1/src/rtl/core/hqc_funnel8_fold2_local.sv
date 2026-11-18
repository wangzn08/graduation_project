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
        logic [3:0] fine_q;
        logic [143:0] coarse_q;
        logic [1:0] coarse_fine_q;
        logic [131:0] middle_q;
        (* DONT_TOUCH="TRUE" *) logic [2:0] coarse_sel_q[0:7];
        (* DONT_TOUCH="TRUE" *) logic [1:0] phase_rep_q[0:7];
        (* DONT_TOUCH="TRUE" *) logic [3:0] cache_select_q[0:3];
        (* DONT_TOUCH="TRUE" *) logic [1:0] middle_sel_q[0:3],fine_sel_q[0:3];
        logic [127:0] result_q;
        logic [1:0] tag_s_q,tag_c_q,tag_m_q,tag_r_q;
        logic [3:0] pipeline_q;
        logic [143:0] coarse;
        logic [131:0] middle;
        logic [127:0] result;
        always_comb begin
            for(integer part=0;part<8;part=part+1) begin
                case(coarse_sel_q[part])
                    0: coarse[18*part+:18]=joined_q[0+18*part+:18];
                    1: coarse[18*part+:18]=joined_q[16+18*part+:18];
                    2: coarse[18*part+:18]=joined_q[32+18*part+:18];
                    3: coarse[18*part+:18]=joined_q[48+18*part+:18];
                    4: coarse[18*part+:18]=joined_q[64+18*part+:18];
                    5: coarse[18*part+:18]=joined_q[80+18*part+:18];
                    6: coarse[18*part+:18]=joined_q[96+18*part+:18];
                    7: coarse[18*part+:18]=joined_q[112+18*part+:18];
                endcase
            end
            for(integer part=0;part<4;part=part+1) begin
                case(middle_sel_q[part])
                    0: middle[33*part+:33]=coarse_q[0+33*part+:33];
                    1: middle[33*part+:33]=coarse_q[4+33*part+:33];
                    2: middle[33*part+:33]=coarse_q[8+33*part+:33];
                    3: middle[33*part+:33]=coarse_q[12+33*part+:33];
                endcase
                case(fine_sel_q[part])
                    0: result[32*part+:32]=middle_q[0+32*part+:32];
                    1: result[32*part+:32]=middle_q[1+32*part+:32];
                    2: result[32*part+:32]=middle_q[2+32*part+:32];
                    3: result[32*part+:32]=middle_q[3+32*part+:32];
                endcase
            end
        end
        always_ff @(posedge clk_quad) begin
            pipeline_q<=rst_quad ? 4'd0:{pipeline_q[2:0],1'b1};
            for(integer part=0;part<4;part=part+1) begin
                joined_q[32*part+:32]<=low_q[{HALF,phase_rep_q[part]}][32*part+:32];
                joined_q[128+32*part+:32]<=high_q[{HALF,phase_rep_q[part+4]}][32*part+:32];
            end
            for(integer part=0;part<8;part=part+1) begin
                phase_rep_q[part]<=rst_quad ? 2'd2:phase_q+2'd1;
                coarse_sel_q[part]<=shift_q[{HALF,phase_rep_q[part]}][6:4];
            end
            fine_q<=shift_q[selected][3:0]; tag_s_q<=phase_q;
            coarse_q<=coarse; coarse_fine_q<=fine_q[1:0]; tag_c_q<=tag_s_q;
            middle_q<=middle; tag_m_q<=tag_c_q;
            for(integer part=0;part<4;part=part+1) begin
                cache_select_q[part]<=(rst_quad || !pipeline_q[2]) ? 4'd0:(4'b0001<<tag_m_q);
                middle_sel_q[part]<=fine_q[3:2];
                fine_sel_q[part]<=coarse_fine_q;
            end
            result_q<=result; tag_r_q<=tag_m_q;

        end
        for(genvar part=0;part<4;part=part+1) begin : g_cache_slice
            for(genvar slot=0;slot<4;slot=slot+1) begin : g_cache_slot
                always_ff @(posedge clk_quad)
                    if(cache_select_q[part][slot])
                        cache_q[4*f+slot][32*part+:32]<=result_q[32*part+:32];
            end
        end
`ifndef SYNTHESIS
        always @(posedge clk_quad) if(!rst_quad)
            for(integer part=0;part<8;part=part+1)
                assert(phase_rep_q[part]===phase_q)
                    else $fatal(1,"Local funnel phase replicas diverged");
`endif
    end
    // 1.0 ns return phase follows the last cache update at 7.5 ns
    // in the preceding core period, before next cache overwrite by 0.5 ns.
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
