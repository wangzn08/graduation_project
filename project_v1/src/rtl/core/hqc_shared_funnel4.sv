// Four pipelined physical funnels service eight bank streams per core cycle.
// Related fast-clock phases select only fixed adjacent bank pairs.
module hqc_shared_funnel4(
    input wire clk_fast,rst_fast,
    input wire [127:0] low_word[0:7],high_word[0:7],
    input wire [6:0] fine[0:7],
    output wire [127:0] result[0:7]
);
    logic retire_phase_q;
    always_ff @(negedge clk_fast or posedge rst_fast)
        if(rst_fast) retire_phase_q<=0;
        else retire_phase_q<=!retire_phase_q;
    for(genvar pair_id=0;pair_id<4;pair_id++) begin : g_pair
        wire odd=!retire_phase_q;
        wire [255:0] joined=odd ? {high_word[2*pair_id+1],low_word[2*pair_id+1]}:
                                               {high_word[2*pair_id],low_word[2*pair_id]};
        wire [6:0] shift=odd ? fine[2*pair_id+1]:fine[2*pair_id];
        logic [159:0] coarse_q;
        logic [135:0] middle_q;
        logic [4:0] fine1_q;
        logic [2:0] fine2_q;
        logic odd1_q,odd2_q;
        logic [127:0] even_q,odd_q;
        wire [127:0] final_value=middle_q >> fine2_q;
        always_ff @(posedge clk_fast) begin
            case(shift[6:5])
                0: coarse_q<=joined[0 +:160];
                1: coarse_q<=joined[32 +:160];
                2: coarse_q<=joined[64 +:160];
                3: coarse_q<=joined[96 +:160];
            endcase
            fine1_q<=shift[4:0]; odd1_q<=odd;
            case(fine1_q[4:3])
                0: middle_q<=coarse_q[0 +:136];
                1: middle_q<=coarse_q[8 +:136];
                2: middle_q<=coarse_q[16 +:136];
                3: middle_q<=coarse_q[24 +:136];
            endcase
            fine2_q<=fine1_q[2:0]; odd2_q<=odd1_q;
            if(odd2_q) odd_q<=final_value; else even_q<=final_value;
        end
        assign result[2*pair_id]=even_q;
        assign result[2*pair_id+1]=odd_q;
    end
endmodule
